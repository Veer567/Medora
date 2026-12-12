import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/formatting/time_formatter.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/features/easy_mode/data/tts_service.dart';
import 'package:medirem/features/today/application/today_view_model.dart';
import 'package:medirem/l10n/app_localizations_en.dart';
import 'package:medirem/l10n/app_localizations_gu.dart';
import 'package:medirem/l10n/app_localizations_hi.dart';

void main() {
  group('buildEasyPillsSpeechText (Spec §3.27 TTS)', () {
    final DateTime planned = DateTime(2026, 11, 23, 14, 0);
    final Medicine med = Medicine(
      id: 1,
      personId: 1,
      name: 'Amlodipine',
      strength: '5 mg',
      genericName: 'Amlodipine',
      colorHex: '#4F7CAC',
      shape: 'capsule',
      doseAmount: 1.0,
      unit: 'capsule',
      isAsNeeded: false,
      instructions: '',
      stockCount: 20,
      status: 'active',
      keepHomeTime: false,
      zeroStockAlertSent: false,
      createdAt: planned,
    );
    final DoseVm dose = DoseVm(
      dose: DoseEvent(
        id: 1,
        personId: 1,
        medicineId: 1,
        plannedAt: planned,
        logicalDate: SlotCalculator.logicalDateKey(planned),
        timeZoneId: 'UTC',
        amount: 1.0,
        status: 'pending',
        isEdited: false,
      ),
      medicine: med,
      status: DoseDisplayStatus.pending,
      isDue: false,
    );

    test('formats English, Hindi, and Gujarati next pills speech clearly', () {
      final String en = buildEasyPillsSpeechText(
        nextGroup: <DoseVm>[dose],
        allDone: false,
        l10n: AppLocalizationsEn(),
        timePreference: TimeFormatPreference.h12,
        systemUses24Hour: false,
      );
      expect(en, contains('2:00 PM'));
      expect(en, contains('1 capsule Amlodipine'));

      final String hi = buildEasyPillsSpeechText(
        nextGroup: <DoseVm>[dose],
        allDone: false,
        l10n: AppLocalizationsHi(),
        timePreference: TimeFormatPreference.h12,
        systemUses24Hour: false,
      );
      expect(hi, contains('2:00 PM'));
      expect(hi, contains('Amlodipine'));

      final String gu = buildEasyPillsSpeechText(
        nextGroup: <DoseVm>[dose],
        allDone: false,
        l10n: AppLocalizationsGu(),
        timePreference: TimeFormatPreference.h12,
        systemUses24Hour: false,
      );
      expect(gu, contains('2:00 PM'));
      expect(gu, contains('Amlodipine'));
    });

    test('formats all-done message when no pills remain', () {
      expect(
        buildEasyPillsSpeechText(
          nextGroup: const <DoseVm>[],
          allDone: true,
          l10n: AppLocalizationsEn(),
          timePreference: TimeFormatPreference.h12,
          systemUses24Hour: false,
        ),
        'You have nothing left to take today.',
      );
    });
  });
}
