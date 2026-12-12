import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../data/security/app_lock_service.dart';

/// Abstraction over secure key-value storage so Helper PIN tests run cleanly
/// in-memory without platform channels.
abstract class HelperPinStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

class SecureHelperPinStorage implements HelperPinStorage {
  const SecureHelperPinStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

enum PinVerifyStatus { success, invalidFormat, notSet, wrongPin, lockedOut }

class PinVerifyResult {
  const PinVerifyResult({
    required this.status,
    this.attemptsRemaining = 0,
    this.retryAfter = Duration.zero,
  });

  final PinVerifyStatus status;
  final int attemptsRemaining;
  final Duration retryAfter;

  bool get isSuccess => status == PinVerifyStatus.success;
  bool get isLockedOut => status == PinVerifyStatus.lockedOut;
}

class HelperPinLockStatus {
  const HelperPinLockStatus({
    required this.isLockedOut,
    required this.retryAfter,
    required this.failedAttempts,
  });

  final bool isLockedOut;
  final Duration retryAfter;
  final int failedAttempts;
}

final helperPinStorageProvider = Provider<HelperPinStorage>((Ref ref) {
  return const SecureHelperPinStorage();
});

final helperPinServiceProvider = Provider<HelperPinService>((Ref ref) {
  return HelperPinService(storage: ref.watch(helperPinStorageProvider));
});

/// Helper PIN verification, salted slow hash storage, and exponential lockout
/// (MEDIREM_SPEC.md §3.27).
///
/// - Strictly 4 digits (`^\d{4}$`).
/// - Salted Argon2id slow hash stored only in platform secure storage (never DB).
/// - 5 consecutive wrong tries trigger a 30-second lockout, doubling each
///   subsequent lockout cycle up to 5 minutes.
/// - Forgot-PIN reset requires device lock screen (`LocalAuthGateway`), never
///   email.
class HelperPinService {
  HelperPinService({
    required HelperPinStorage storage,
    DateTime Function()? clock,
    Random? random,
    int kdfMemoryKiB = _defaultMemoryKiB,
    int kdfIterations = _defaultIterations,
  }) : _storage = storage,
       _clock = clock ?? DateTime.now,
       _random = random ?? Random.secure(),
       _kdf = Argon2id(
         parallelism: 1,
         memory: kdfMemoryKiB,
         iterations: kdfIterations,
         hashLength: _hashLength,
       );

  static const String _hashKey = 'medora_easy_helper_pin_hash_v1';
  static const String _metaKey = 'medora_easy_helper_pin_meta_v1';

  static const int maxFailedAttempts = 5;
  static const int baseLockoutSeconds = 30;
  static const int maxLockoutSeconds = 300;

  static const int _saltLength = 16;
  static const int _hashLength = 32;
  static const int _defaultMemoryKiB = 19456; // OWASP 19 MiB profile
  static const int _defaultIterations = 2;

  static final RegExp _pinRegex = RegExp(r'^\d{4}$');

  final HelperPinStorage _storage;
  final DateTime Function() _clock;
  final Random _random;
  final Argon2id _kdf;

  static bool isValidPinFormat(String pin) => _pinRegex.hasMatch(pin);

  Future<bool> hasPin() async {
    final String? raw = await _storage.read(_hashKey);
    return raw != null && raw.isNotEmpty;
  }

  /// Stores a salted slow hash of [pin] in secure storage and clears any
  /// existing lockout state.
  Future<void> setPin(String pin) async {
    if (!isValidPinFormat(pin)) {
      throw const FormatException('Helper PIN must be 4 digits.');
    }
    final Uint8List salt = Uint8List(_saltLength);
    for (int i = 0; i < _saltLength; i++) {
      salt[i] = _random.nextInt(256);
    }
    final SecretKey derived = await _kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: salt,
    );
    final List<int> hashBytes = await derived.extractBytes();
    final String record = jsonEncode(<String, dynamic>{
      'v': 1,
      'salt': base64Encode(salt),
      'hash': base64Encode(hashBytes),
    });
    await _storage.write(_hashKey, record);
    await _storage.delete(_metaKey);
  }

  Future<HelperPinLockStatus> getLockStatus() async {
    final _PinLockMeta meta = await _readMeta();
    final int nowMs = _clock().millisecondsSinceEpoch;
    if (meta.lockedUntilMs > nowMs) {
      return HelperPinLockStatus(
        isLockedOut: true,
        retryAfter: Duration(milliseconds: meta.lockedUntilMs - nowMs),
        failedAttempts: meta.failedAttempts,
      );
    }
    return HelperPinLockStatus(
      isLockedOut: false,
      retryAfter: Duration.zero,
      failedAttempts: meta.failedAttempts,
    );
  }

  Future<PinVerifyResult> verifyPin(String candidatePin) async {
    final _PinLockMeta meta = await _readMeta();
    final int nowMs = _clock().millisecondsSinceEpoch;
    if (meta.lockedUntilMs > nowMs) {
      return PinVerifyResult(
        status: PinVerifyStatus.lockedOut,
        retryAfter: Duration(milliseconds: meta.lockedUntilMs - nowMs),
      );
    }

    final String? rawRecord = await _storage.read(_hashKey);
    if (rawRecord == null || rawRecord.isEmpty) {
      return const PinVerifyResult(status: PinVerifyStatus.notSet);
    }
    if (!isValidPinFormat(candidatePin)) {
      return _recordFailure(meta, nowMs);
    }

    try {
      final Map<String, dynamic> decoded =
          jsonDecode(rawRecord) as Map<String, dynamic>;
      final Uint8List salt = base64Decode(decoded['salt'] as String);
      final Uint8List expectedHash = base64Decode(decoded['hash'] as String);
      final SecretKey derived = await _kdf.deriveKey(
        secretKey: SecretKey(utf8.encode(candidatePin)),
        nonce: salt,
      );
      final List<int> actualHash = await derived.extractBytes();
      if (_constantTimeEquals(actualHash, expectedHash)) {
        await _storage.delete(_metaKey);
        return const PinVerifyResult(status: PinVerifyStatus.success);
      }
    } catch (_) {
      return const PinVerifyResult(status: PinVerifyStatus.notSet);
    }

    return _recordFailure(meta, nowMs);
  }

  /// Resets the Helper PIN only after verifying the phone's own lock screen
  /// via [auth] (biometric or device credential), per Spec §3.27.
  Future<bool> resetPinWithDeviceAuth({
    required LocalAuthGateway auth,
    required String newPin,
    required String localizedReason,
  }) async {
    if (!isValidPinFormat(newPin)) {
      return false;
    }
    final bool canAuth = await auth.canCheckDeviceAuth();
    if (!canAuth) {
      return false;
    }
    final bool authenticated = await auth.authenticate(
      localizedReason: localizedReason,
    );
    if (!authenticated) {
      return false;
    }
    await setPin(newPin);
    return true;
  }

  Future<void> clearAll() async {
    await _storage.delete(_hashKey);
    await _storage.delete(_metaKey);
  }

  Future<PinVerifyResult> _recordFailure(_PinLockMeta meta, int nowMs) async {
    final int nextFails = meta.failedAttempts + 1;
    final bool triggersLockout =
        meta.lockoutLevel > 0 || nextFails >= maxFailedAttempts;

    if (triggersLockout) {
      final int lockoutSeconds = min(
        maxLockoutSeconds,
        baseLockoutSeconds * (1 << min(meta.lockoutLevel, 6)),
      );
      final int lockedUntilMs = nowMs + lockoutSeconds * 1000;
      await _writeMeta(
        _PinLockMeta(
          failedAttempts: nextFails,
          lockoutLevel: meta.lockoutLevel + 1,
          lockedUntilMs: lockedUntilMs,
        ),
      );
      return PinVerifyResult(
        status: PinVerifyStatus.lockedOut,
        attemptsRemaining: 0,
        retryAfter: Duration(seconds: lockoutSeconds),
      );
    }

    await _writeMeta(
      _PinLockMeta(
        failedAttempts: nextFails,
        lockoutLevel: meta.lockoutLevel,
        lockedUntilMs: 0,
      ),
    );
    return PinVerifyResult(
      status: PinVerifyStatus.wrongPin,
      attemptsRemaining: max(0, maxFailedAttempts - nextFails),
    );
  }

  Future<_PinLockMeta> _readMeta() async {
    final String? raw = await _storage.read(_metaKey);
    if (raw == null || raw.isEmpty) {
      return const _PinLockMeta();
    }
    try {
      final Map<String, dynamic> decoded =
          jsonDecode(raw) as Map<String, dynamic>;
      return _PinLockMeta(
        failedAttempts: (decoded['fails'] as num?)?.toInt() ?? 0,
        lockoutLevel: (decoded['level'] as num?)?.toInt() ?? 0,
        lockedUntilMs: (decoded['until'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return const _PinLockMeta();
    }
  }

  Future<void> _writeMeta(_PinLockMeta meta) {
    return _storage.write(
      _metaKey,
      jsonEncode(<String, dynamic>{
        'fails': meta.failedAttempts,
        'level': meta.lockoutLevel,
        'until': meta.lockedUntilMs,
      }),
    );
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

class _PinLockMeta {
  const _PinLockMeta({
    this.failedAttempts = 0,
    this.lockoutLevel = 0,
    this.lockedUntilMs = 0,
  });

  final int failedAttempts;
  final int lockoutLevel;
  final int lockedUntilMs;
}
