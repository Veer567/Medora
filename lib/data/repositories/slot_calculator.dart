import '../database/app_database.dart';

/// Slot and logical-day calculations per MEDIREM_SPEC.md §3.21 & §8.14:
/// - Logical day starts at [dayStartMinutes] (default 240 = 04:00, range
///   120..360 in 30-min steps).
/// - Morning:   dayStart .. 11:59
/// - Afternoon: 12:00    .. 16:59
/// - Evening:   17:00    .. 20:59
/// - Night:     21:00    .. (dayStart - 1 min), spanning midnight
class SlotCalculator {
  SlotCalculator._();

  static const int defaultDayStartMinutes = 240; // 04:00
  static const int minDayStartMinutes = 120; // 02:00
  static const int maxDayStartMinutes = 360; // 06:00

  static const int afternoonStartMinutes = 12 * 60; // 720
  static const int eveningStartMinutes = 17 * 60; // 1020
  static const int nightStartMinutes = 21 * 60; // 1260

  static const List<String> slotNames = <String>[
    'Morning',
    'Afternoon',
    'Evening',
    'Night',
  ];

  /// Returns slot index `0..3` (Morning..Night) for [time].
  ///
  /// Post-midnight times strictly before [dayStartMinutes] belong to Night (3).
  static int slotOf(
    DateTime time, {
    UserSetting? settings,
    int? dayStartMinutes,
  }) {
    final int dayStart = clampDayStartMinutes(
      dayStartMinutes ?? settings?.dayStartMinutes ?? defaultDayStartMinutes,
    );
    return slotOfMinutes(
      time.hour * 60 + time.minute,
      dayStartMinutes: dayStart,
    );
  }

  /// Returns slot index `0..3` for [minutesFromMidnight] (`0..1439`).
  static int slotOfMinutes(
    int minutesFromMidnight, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int m = ((minutesFromMidnight % 1440) + 1440) % 1440;
    final int dayStart = clampDayStartMinutes(dayStartMinutes);

    if (m < dayStart) {
      return 3; // Post-midnight Night
    }
    if (m < afternoonStartMinutes) {
      return 0; // Morning
    }
    if (m < eveningStartMinutes) {
      return 1; // Afternoon
    }
    if (m < nightStartMinutes) {
      return 2; // Evening
    }
    return 3; // Night
  }

  /// Parses `"HH:mm"` and returns its slot index `0..3`.
  static int slotOfHm(
    String hhMm, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int mins = parseHmToMinutes(hhMm) ?? 8 * 60;
    return slotOfMinutes(mins, dayStartMinutes: dayStartMinutes);
  }

  /// Logical minute offset from `00:00` of the logical day's starting calendar
  /// date. Post-midnight times `< dayStartMinutes` map to `1440 + rawMinutes`,
  /// so `00:30` (1470) and `03:59` (1679) sort strictly after `23:59` (1439).
  static int logicalMinutesOf(
    DateTime time, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int raw = time.hour * 60 + time.minute;
    final int dayStart = clampDayStartMinutes(dayStartMinutes);
    return raw < dayStart ? raw + 1440 : raw;
  }

  /// Returns the normalized calendar date (00:00 local) representing the
  /// logical day that [instant] belongs to.
  static DateTime logicalDateOf(
    DateTime instant, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int raw = instant.hour * 60 + instant.minute;
    final int dayStart = clampDayStartMinutes(dayStartMinutes);
    if (raw < dayStart) {
      return DateTime(instant.year, instant.month, instant.day - 1);
    }
    return DateTime(instant.year, instant.month, instant.day);
  }

  /// Returns the canonical `'YYYY-MM-DD'` logical-day key for [instant].
  static String logicalDateKey(
    DateTime instant, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    return formatDateKey(
      logicalDateOf(instant, dayStartMinutes: dayStartMinutes),
    );
  }

  /// Formats any calendar [date] as `'YYYY-MM-DD'`.
  static String formatDateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `'YYYY-MM-DD'` logical-day key into a date-only [DateTime].
  static DateTime parseDateKey(String key) {
    final List<String> parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  /// Start instant of [logicalDate] (inclusive).
  static DateTime logicalDayStart(
    DateTime logicalDate, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int dayStart = clampDayStartMinutes(dayStartMinutes);
    return DateTime(
      logicalDate.year,
      logicalDate.month,
      logicalDate.day,
      dayStart ~/ 60,
      dayStart % 60,
    );
  }

  /// End instant of [logicalDate] (exclusive; equals start of next logical day).
  static DateTime logicalDayEnd(
    DateTime logicalDate, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int dayStart = clampDayStartMinutes(dayStartMinutes);
    return DateTime(
      logicalDate.year,
      logicalDate.month,
      logicalDate.day + 1,
      dayStart ~/ 60,
      dayStart % 60,
    );
  }

  /// Maps a [logicalDate] and wall-clock [hour]:[minute] to the real calendar
  /// date-time (advancing 1 calendar day when `hour:minute < dayStartMinutes`).
  static DateTime resolvePlannedDateTime(
    DateTime logicalDate,
    int hour,
    int minute, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int dayStart = clampDayStartMinutes(dayStartMinutes);
    final int raw = hour * 60 + minute;
    final int dayOffset = raw < dayStart ? 1 : 0;
    return DateTime(
      logicalDate.year,
      logicalDate.month,
      logicalDate.day + dayOffset,
      hour,
      minute,
    );
  }

  /// Whole calendar-day difference (`b - a`) ignoring time-of-day and DST
  /// 23-hour/25-hour transitions.
  static int calendarDayDiff(DateTime a, DateTime b) {
    final DateTime utcA = DateTime.utc(a.year, a.month, a.day);
    final DateTime utcB = DateTime.utc(b.year, b.month, b.day);
    return utcB.difference(utcA).inDays;
  }

  /// Clamps [dayStartMinutes] to Spec 3.21 bounds (`02:00..06:00`).
  static int clampDayStartMinutes(int minutes) {
    return minutes.clamp(minDayStartMinutes, maxDayStartMinutes);
  }

  /// Clamps a quick-start default time (in logical minutes) to stay inside
  /// [slotIndex]'s clock range per Spec 8 item 14.
  static String clampSlotDefaultHm(
    int slotIndex,
    int targetMinutesFromMidnight, {
    int dayStartMinutes = defaultDayStartMinutes,
  }) {
    final int ds = clampDayStartMinutes(dayStartMinutes);
    late final int minLogical;
    late final int maxLogical;
    switch (slotIndex) {
      case 0: // Morning: dayStart .. 11:30
        minLogical = ds;
        maxLogical = afternoonStartMinutes - 30;
        break;
      case 1: // Afternoon: 12:00 .. 16:30
        minLogical = afternoonStartMinutes;
        maxLogical = eveningStartMinutes - 30;
        break;
      case 2: // Evening: 17:00 .. 20:30
        minLogical = eveningStartMinutes;
        maxLogical = nightStartMinutes - 30;
        break;
      case 3: // Night: 21:00 .. (dayStart - 30)
      default:
        minLogical = nightStartMinutes;
        maxLogical = 1440 + ds - 30;
        break;
    }
    int logical = targetMinutesFromMidnight;
    if (slotIndex == 3 && logical < afternoonStartMinutes) {
      logical += 1440;
    }
    final int clamped = logical.clamp(minLogical, maxLogical) % 1440;
    return minutesToHm(clamped);
  }

  static int? parseHmToMinutes(String hhMm) {
    final List<String> parts = hhMm.split(':');
    if (parts.length != 2) {
      return null;
    }
    final int? h = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  static String minutesToHm(int minutesFromMidnight) {
    final int m = ((minutesFromMidnight % 1440) + 1440) % 1440;
    final String hh = (m ~/ 60).toString().padLeft(2, '0');
    final String mm = (m % 60).toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Returns the current active slot index based on local wall-clock time.
  static int currentSlot({UserSetting? settings, int? dayStartMinutes}) {
    return slotOf(
      DateTime.now(),
      settings: settings,
      dayStartMinutes: dayStartMinutes,
    );
  }
}
