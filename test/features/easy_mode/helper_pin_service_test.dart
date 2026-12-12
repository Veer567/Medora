import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/security/app_lock_service.dart';
import 'package:medirem/features/easy_mode/data/helper_pin_service.dart';

class _InMemoryPinStorage implements HelperPinStorage {
  final Map<String, String> data = <String, String>{};

  @override
  Future<void> delete(String key) async => data.remove(key);

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async => data[key] = value;
}

class _FakeLocalAuth implements LocalAuthGateway {
  _FakeLocalAuth({this.shouldAuth = true});

  final bool shouldAuth;
  int calls = 0;

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    calls++;
    return shouldAuth;
  }

  @override
  Future<bool> canCheckDeviceAuth() async => true;
}

void main() {
  group('HelperPinService (Spec §3.27)', () {
    late _InMemoryPinStorage storage;
    late DateTime now;
    late HelperPinService service;

    setUp(() {
      storage = _InMemoryPinStorage();
      now = DateTime(2026, 11, 23, 12, 0);
      service = HelperPinService(
        storage: storage,
        clock: () => now,
        // Fast parameters for deterministic unit testing of hashing & lockout.
        kdfMemoryKiB: 256,
        kdfIterations: 1,
      );
    });

    test('validates 4-digit format strictly', () async {
      expect(HelperPinService.isValidPinFormat('1234'), true);
      expect(HelperPinService.isValidPinFormat('123'), false);
      expect(HelperPinService.isValidPinFormat('12345'), false);
      expect(HelperPinService.isValidPinFormat('ab12'), false);
      await expectLater(service.setPin('12'), throwsFormatException);
    });

    test('stores salted slow hash only (never plaintext PIN)', () async {
      await service.setPin('4829');
      expect(await service.hasPin(), true);
      final String stored = storage.data.values.join(' ');
      expect(stored.contains('4829'), false);
      expect(stored.contains('"salt"'), true);
      expect(stored.contains('"hash"'), true);

      final PinVerifyResult ok = await service.verifyPin('4829');
      expect(ok.isSuccess, true);
    });

    test('5 wrong tries trigger 30s lockout, then longer backoff', () async {
      await service.setPin('2468');

      for (int i = 1; i <= 4; i++) {
        final PinVerifyResult res = await service.verifyPin('0000');
        expect(res.status, PinVerifyStatus.wrongPin);
        expect(res.attemptsRemaining, 5 - i);
      }

      final PinVerifyResult fifth = await service.verifyPin('0000');
      expect(fifth.status, PinVerifyStatus.lockedOut);
      expect(fifth.retryAfter.inSeconds, 30);

      // Even the right PIN is rejected while locked out.
      final PinVerifyResult duringLock = await service.verifyPin('2468');
      expect(duringLock.status, PinVerifyStatus.lockedOut);

      // After 31 seconds, a wrong try escalates lockout to 60 seconds.
      now = now.add(const Duration(seconds: 31));
      final PinVerifyResult escalated = await service.verifyPin('1111');
      expect(escalated.status, PinVerifyStatus.lockedOut);
      expect(escalated.retryAfter.inSeconds, 60);

      // After cooldown, the right PIN succeeds and clears lockout metadata.
      now = now.add(const Duration(seconds: 61));
      final PinVerifyResult unlocked = await service.verifyPin('2468');
      expect(unlocked.isSuccess, true);
      final HelperPinLockStatus postStatus = await service.getLockStatus();
      expect(postStatus.isLockedOut, false);
      expect(postStatus.failedAttempts, 0);
    });

    test('forgot PIN resets only via phone device auth', () async {
      await service.setPin('1111');
      for (int i = 0; i < 5; i++) {
        await service.verifyPin('9999');
      }
      expect((await service.getLockStatus()).isLockedOut, true);

      final _FakeLocalAuth deniedAuth = _FakeLocalAuth(shouldAuth: false);
      expect(
        await service.resetPinWithDeviceAuth(
          auth: deniedAuth,
          newPin: '5555',
          localizedReason: 'Reset PIN',
        ),
        false,
      );
      expect(deniedAuth.calls, 1);

      final _FakeLocalAuth okAuth = _FakeLocalAuth(shouldAuth: true);
      expect(
        await service.resetPinWithDeviceAuth(
          auth: okAuth,
          newPin: '5555',
          localizedReason: 'Reset PIN',
        ),
        true,
      );
      expect((await service.verifyPin('5555')).isSuccess, true);
      expect((await service.getLockStatus()).isLockedOut, false);
    });

    test('clearAll removes hash and lockout metadata', () async {
      await service.setPin('1357');
      await service.clearAll();
      expect(await service.hasPin(), false);
      expect(storage.data, isEmpty);
    });
  });
}
