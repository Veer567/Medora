import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('application id is com.vir.medirem', () {
      expect(AppConstants.applicationId, 'com.vir.medirem');
    });

    test('display name is MediRem', () {
      expect(AppConstants.appDisplayName, 'MediRem');
    });
  });
}
