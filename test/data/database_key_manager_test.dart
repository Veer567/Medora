import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/security/database_key_manager.dart';

void main() {
  group('DatabaseKeyManager', () {
    test('generateSecureKey generates unique 256-bit (64 hex char) keys', () {
      final key1 = DatabaseKeyManager.generateSecureKey();
      final key2 = DatabaseKeyManager.generateSecureKey();

      expect(key1.length, 64);
      expect(key2.length, 64);
      expect(key1, isNot(equals(key2)));
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(key1), isTrue);
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(key2), isTrue);
    });
  });
}
