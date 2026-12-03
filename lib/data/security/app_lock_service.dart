import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Abstraction over platform authentication so tests can deterministically
/// verify lock-on-start, background delay, and unlock transitions.
abstract class LocalAuthGateway {
  Future<bool> canCheckDeviceAuth();
  Future<bool> authenticate({required String localizedReason});
}

class PlatformLocalAuthGateway implements LocalAuthGateway {
  PlatformLocalAuthGateway([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> canCheckDeviceAuth() async {
    try {
      final bool supported = await _auth.isDeviceSupported();
      final bool biometrics = await _auth.canCheckBiometrics;
      return supported || biometrics;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    } catch (_) {
      return false;
    }
  }
}

final localAuthGatewayProvider = Provider<LocalAuthGateway>((Ref ref) {
  return PlatformLocalAuthGateway();
});

/// Coordinates app-lock state across cold starts and background resumes
/// (MEDIREM_SPEC.md §3.11 & §3.16; Master Rule 7).
class AppLockController extends ChangeNotifier {
  AppLockController({required LocalAuthGateway gateway}) : _gateway = gateway;

  final LocalAuthGateway _gateway;

  bool _enabled = false;
  int _delaySeconds = 0;
  bool _locked = false;
  bool _initialized = false;
  bool _authenticating = false;
  DateTime? _backgroundedAt;

  bool get isEnabled => _enabled;
  int get delaySeconds => _delaySeconds;
  bool get isLocked => _locked;
  bool get isInitialized => _initialized;
  bool get isAuthenticating => _authenticating;

  Future<bool> canProtectDevice() => _gateway.canCheckDeviceAuth();

  /// Applies persisted settings on startup or settings change.
  void syncSettings({required bool enabled, required int delaySeconds}) {
    final bool wasEnabled = _enabled;
    _enabled = enabled;
    _delaySeconds = delaySeconds.clamp(0, 3600);

    if (!_initialized) {
      _initialized = true;
      _locked = enabled;
      notifyListeners();
      return;
    }

    if (!enabled && _locked) {
      _locked = false;
      _backgroundedAt = null;
      notifyListeners();
    } else if (!wasEnabled && enabled) {
      // Enabling from inside Settings leaves the current active session unlocked;
      // the lock engages on next cold start or background resume.
      _backgroundedAt = null;
      notifyListeners();
    }
  }

  void onBackgrounded(DateTime now) {
    if (!_enabled) {
      return;
    }
    _backgroundedAt ??= now;
  }

  void onResumed(DateTime now) {
    if (!_enabled) {
      _backgroundedAt = null;
      if (_locked) {
        _locked = false;
        notifyListeners();
      }
      return;
    }
    final DateTime? leftAt = _backgroundedAt;
    _backgroundedAt = null;
    if (leftAt == null) {
      return;
    }
    if (_delaySeconds == 0 ||
        now.difference(leftAt).inSeconds >= _delaySeconds) {
      if (!_locked) {
        _locked = true;
        notifyListeners();
      }
    }
  }

  /// Prompts the user to authenticate before enabling app lock in Settings.
  Future<bool> authenticateToEnable() async {
    return _gateway.authenticate(
      localizedReason: 'Confirm your identity to turn on App lock',
    );
  }

  Future<bool> unlock() async {
    if (!_locked) {
      return true;
    }
    if (_authenticating) {
      return false;
    }
    _authenticating = true;
    notifyListeners();
    try {
      final bool ok = await _gateway.authenticate(
        localizedReason: 'Unlock MediRem',
      );
      if (ok) {
        _locked = false;
        _backgroundedAt = null;
      }
      return ok;
    } finally {
      _authenticating = false;
      notifyListeners();
    }
  }
}

final appLockControllerProvider = Provider<AppLockController>((Ref ref) {
  final AppLockController controller = AppLockController(
    gateway: ref.watch(localAuthGatewayProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});
