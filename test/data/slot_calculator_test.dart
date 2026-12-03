import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';

void main() {
  group('SlotCalculator (Spec 3.21 logical day & slots)', () {
    test('Default day start (04:00) maps 04:00-03:59 accurately', () {
      // Post-midnight before 04:00 is Night (3)
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 0, 0)), 3);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 0, 30)), 3);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 3, 59)), 3);

      // Morning 04:00 - 11:59
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 4, 0)), 0);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 8, 0)), 0);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 11, 59)), 0);

      // Afternoon 12:00 - 16:59
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 12, 0)), 1);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 13, 30)), 1);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 16, 59)), 1);

      // Evening 17:00 - 20:59
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 17, 0)), 2);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 20, 0)), 2);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 20, 59)), 2);

      // Night 21:00 - 23:59
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 21, 0)), 3);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 21, 30)), 3);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 23, 59)), 3);
    });

    test('00:30 and 03:59 sort strictly after 23:59 in logicalMinutesOf', () {
      final int m2359 = SlotCalculator.logicalMinutesOf(
        DateTime(2026, 11, 28, 23, 59),
      );
      final int m0030 = SlotCalculator.logicalMinutesOf(
        DateTime(2026, 11, 29, 0, 30),
      );
      final int m0359 = SlotCalculator.logicalMinutesOf(
        DateTime(2026, 11, 29, 3, 59),
      );
      final int m0400 = SlotCalculator.logicalMinutesOf(
        DateTime(2026, 11, 29, 4, 0),
      );

      expect(m0030, greaterThan(m2359));
      expect(m0359, greaterThan(m0030));
      expect(m0400, lessThan(m2359));
    });

    test(
      'Changing dayStartMinutes shifts Night/Morning boundary and logicalDate',
      () {
        // Day starts at 05:30 (330 min)
        expect(
          SlotCalculator.slotOf(
            DateTime(2026, 11, 28, 5, 29),
            dayStartMinutes: 330,
          ),
          3, // Night
        );
        expect(
          SlotCalculator.slotOf(
            DateTime(2026, 11, 28, 5, 30),
            dayStartMinutes: 330,
          ),
          0, // Morning
        );
        expect(
          SlotCalculator.logicalDateKey(
            DateTime(2026, 11, 28, 5, 29),
            dayStartMinutes: 330,
          ),
          '2026-11-27',
        );
        expect(
          SlotCalculator.logicalDateKey(
            DateTime(2026, 11, 28, 5, 30),
            dayStartMinutes: 330,
          ),
          '2026-11-28',
        );
      },
    );

    test(
      'resolvePlannedDateTime places post-midnight Night on next calendar day',
      () {
        final DateTime logicalDay = DateTime(2026, 11, 28);
        final DateTime at2300 = SlotCalculator.resolvePlannedDateTime(
          logicalDay,
          23,
          0,
        );
        final DateTime at0130 = SlotCalculator.resolvePlannedDateTime(
          logicalDay,
          1,
          30,
        );

        expect(at2300, DateTime(2026, 11, 28, 23, 0));
        expect(at0130, DateTime(2026, 11, 29, 1, 30));
        expect(at0130.isAfter(at2300), isTrue);
        expect(SlotCalculator.logicalDateKey(at0130), '2026-11-28');
      },
    );

    test('clampSlotDefaultHm enforces per-slot boundaries (Spec 8.14)', () {
      // Morning stays in 04:00..11:30
      expect(SlotCalculator.clampSlotDefaultHm(0, 12 * 60), '11:30');
      expect(SlotCalculator.clampSlotDefaultHm(0, 2 * 60), '04:00');
      // Afternoon stays in 12:00..16:30
      expect(SlotCalculator.clampSlotDefaultHm(1, 11 * 60), '12:00');
      expect(SlotCalculator.clampSlotDefaultHm(1, 17 * 60), '16:30');
      // Night allows post-midnight up to dayStart - 30 (03:30) and starts at 21:00
      expect(SlotCalculator.clampSlotDefaultHm(3, 20 * 60 + 30), '21:00');
      expect(SlotCalculator.clampSlotDefaultHm(3, 1 * 60), '01:00');
      expect(SlotCalculator.clampSlotDefaultHm(3, 4 * 60), '03:30');
    });

    test('Slot names are Morning, Afternoon, Evening, Night', () {
      expect(SlotCalculator.slotNames, <String>[
        'Morning',
        'Afternoon',
        'Evening',
        'Night',
      ]);
    });
  });
}
