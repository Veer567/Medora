import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';

void main() {
  group('SlotCalculator', () {
    test('Default slot boundaries map correctly', () {
      // Morning < 12:00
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

      // Night >= 21:00
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 21, 0)), 3);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 21, 30)), 3);
      expect(SlotCalculator.slotOf(DateTime(2026, 11, 28, 23, 59)), 3);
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
