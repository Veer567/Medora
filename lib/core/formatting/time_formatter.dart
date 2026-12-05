import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// User preference for displaying clock times (MEDIREM_SPEC.md §3.24).
enum TimeFormatPreference {
  system('system'),
  h12('12h'),
  h24('24h');

  const TimeFormatPreference(this.storageValue);

  final String storageValue;

  static TimeFormatPreference fromStorage(String? value) {
    switch (value) {
      case '12h':
      case '12':
        return TimeFormatPreference.h12;
      case '24h':
      case '24':
        return TimeFormatPreference.h24;
      case 'system':
      default:
        return TimeFormatPreference.system;
    }
  }
}

/// The single shared time-and-date formatting utility for the entire app
/// (MEDIREM_SPEC.md §3.24). Every displayed time—tray lids, dose cards, group
/// headers, missed/snooze labels, notifications, settings steppers, and
/// history—must pass through [formatTime] (or its convenience wrappers).
class TimeFormatter {
  TimeFormatter._();

  /// Resolves whether 24-hour formatting applies given the user preference and
  /// platform setting.
  static bool use24Hour({
    TimeFormatPreference preference = TimeFormatPreference.system,
    bool systemUses24Hour = false,
  }) {
    switch (preference) {
      case TimeFormatPreference.h24:
        return true;
      case TimeFormatPreference.h12:
        return false;
      case TimeFormatPreference.system:
        return systemUses24Hour;
    }
  }

  /// Formats [dt] as 12-hour (`8:00 AM`, `1:30 PM`) or 24-hour (`08:00`, `13:30`).
  static String formatTime(
    DateTime dt, {
    TimeFormatPreference preference = TimeFormatPreference.system,
    bool systemUses24Hour = false,
  }) {
    final String minute = dt.minute.toString().padLeft(2, '0');
    if (use24Hour(preference: preference, systemUses24Hour: systemUses24Hour)) {
      final String hour = dt.hour.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    final String period = dt.hour < 12 ? 'AM' : 'PM';
    int hour = dt.hour % 12;
    if (hour == 0) {
      hour = 12;
    }
    return '$hour:$minute $period';
  }

  /// Formats a wall-clock `"HH:mm"` string using the chosen preference.
  static String formatHm(
    String hhMm, {
    TimeFormatPreference preference = TimeFormatPreference.system,
    bool systemUses24Hour = false,
  }) {
    final List<String> parts = hhMm.split(':');
    if (parts.length != 2) {
      return hhMm;
    }
    final int? h = int.tryParse(parts[0]);
    final int? m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return hhMm;
    }
    return formatTime(
      DateTime(2000, 1, 1, h, m),
      preference: preference,
      systemUses24Hour: systemUses24Hour,
    );
  }

  /// Formats minutes-from-midnight (`0..1439`) using the chosen preference.
  static String formatMinutes(
    int minutesFromMidnight, {
    TimeFormatPreference preference = TimeFormatPreference.system,
    bool systemUses24Hour = false,
  }) {
    final int normalized = ((minutesFromMidnight % 1440) + 1440) % 1440;
    return formatTime(
      DateTime(2000, 1, 1, normalized ~/ 60, normalized % 60),
      preference: preference,
      systemUses24Hour: systemUses24Hour,
    );
  }

  /// Initializes intl date symbols for [locale] when needed.
  static Future<void> initializeLocale([String? locale]) async {
    await initializeDateFormatting(locale);
  }

  static DateFormat _safeDateFormat(String pattern, String? locale) {
    if (locale == null) {
      return DateFormat(pattern);
    }
    try {
      return DateFormat(pattern, locale);
    } catch (_) {
      return DateFormat(pattern);
    }
  }

  /// Formats a calendar date in the active locale (e.g. `"Monday, 23 November"`).
  static String formatLongDate(DateTime dt, {String? locale}) {
    return _safeDateFormat('EEEE, d MMMM', locale).format(dt);
  }

  /// Formats day + full month in the active locale (e.g. `"23 November"`).
  static String formatMonthDay(DateTime dt, {String? locale}) {
    return _safeDateFormat('d MMMM', locale).format(dt);
  }

  /// Formats short 3-letter weekday in the active locale (e.g. `"Mon"`).
  static String formatWeekdayShort(DateTime dt, {String? locale}) {
    return _safeDateFormat('EEE', locale).format(dt);
  }

  /// Formats a short date in the active locale (e.g. `"23 Nov"`).
  static String formatShortDate(DateTime dt, {String? locale}) {
    return _safeDateFormat('d MMM', locale).format(dt);
  }

  /// Formats a weekday-abbreviated date (e.g. `"Mon, 23 Nov"`).
  static String formatShortWeekdayDate(DateTime dt, {String? locale}) {
    return _safeDateFormat('EEE, d MMM', locale).format(dt);
  }
}
