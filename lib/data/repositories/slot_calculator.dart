import '../database/app_database.dart';

/// Calculates which of the four pill organizer compartments a dose belongs to.
/// Follows MEDIREM_SPEC.md Section 3.1 & 8:
/// - Morning: < 12:00 (default start 06:00)
/// - Afternoon: 12:00 to 17:00
/// - Evening: 17:00 to 21:00
/// - Night: >= 21:00
class SlotCalculator {
  SlotCalculator._();

  static const List<String> slotNames = <String>[
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
  ];

  /// Returns slot index 0..3 based on the dose plannedAt time.
  static int slotOf(DateTime time, {UserSetting? settings}) {
    final int hour = time.hour;

    // Boundaries configurable via settings
    final int afternoonThreshold = settings != null
        ? _parseHour(settings.afternoonSlotStart, 12)
        : 12;
    final int eveningThreshold = settings != null
        ? _parseHour(settings.eveningSlotStart, 17)
        : 17;
    final int nightThreshold = settings != null
        ? _parseHour(settings.nightSlotStart, 21)
        : 21;

    if (hour < afternoonThreshold) {
      return 0; // Morning
    } else if (hour < eveningThreshold) {
      return 1; // Afternoon
    } else if (hour < nightThreshold) {
      return 2; // Evening
    } else {
      return 3; // Night
    }
  }

  static int _parseHour(String timeString, int fallback) {
    try {
      final parts = timeString.split(':');
      return int.parse(parts[0]);
    } catch (_) {
      return fallback;
    }
  }

  /// Returns the current active slot index based on local wall-clock time.
  static int currentSlot({UserSetting? settings}) {
    return slotOf(DateTime.now(), settings: settings);
  }
}
