import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final databaseKeyManagerProvider = Provider<DatabaseKeyManager>((Ref ref) {
  return const DatabaseKeyManager();
});

/// DatabaseKeyManager satisfies Master Security Rule 2:
/// - Cryptographically generates 256-bit AES encryption key on first run.
/// - Persists key strictly in platform secure store (Android Keystore / iOS Keychain).
/// - Never writes keys to SharedPreferences, logs, or plain files.
class DatabaseKeyManager {
  const DatabaseKeyManager({
    FlutterSecureStorage storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: true),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    ),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  static const String _dbKeyStorageKey = 'medirem_db_encryption_key';

  /// Retrieves the existing database encryption key, or creates a new 256-bit key on first launch.
  Future<String> getOrCreateKey() async {
    final String? existingKey = await _storage.read(key: _dbKeyStorageKey);
    if (existingKey != null && existingKey.isNotEmpty) {
      return existingKey;
    }

    final String newKey = generateSecureKey();
    await _storage.write(key: _dbKeyStorageKey, value: newKey);
    return newKey;
  }

  /// Generates 32 cryptographically secure random bytes (256-bit key) encoded as a 64-char hex string.
  static String generateSecureKey() {
    final Random random = Random.secure();
    final List<int> values = List<int>.generate(32, (_) => random.nextInt(256));
    return values.map((int b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Deletes the encryption key (invoked during complete data wipe).
  Future<void> deleteKey() async {
    await _storage.delete(key: _dbKeyStorageKey);
  }
}
