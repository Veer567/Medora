import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/formatting/time_formatter.dart';

void main() {
  group('TimeFormatter.formatTime', () {
    test('honours 12-hour format', () {
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 0, 5),
          preference: TimeFormatPreference.h12,
        ),
        '12:05 AM',
      );
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 8, 0),
          preference: TimeFormatPreference.h12,
        ),
        '8:00 AM',
      );
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 12, 0),
          preference: TimeFormatPreference.h12,
        ),
        '12:00 PM',
      );
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 13, 30),
          preference: TimeFormatPreference.h12,
        ),
        '1:30 PM',
      );
    });

    test('honours 24-hour format', () {
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 0, 5),
          preference: TimeFormatPreference.h24,
        ),
        '00:05',
      );
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 8, 0),
          preference: TimeFormatPreference.h24,
        ),
        '08:00',
      );
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 13, 30),
          preference: TimeFormatPreference.h24,
        ),
        '13:30',
      );
      expect(
        TimeFormatter.formatTime(
          DateTime(2026, 11, 23, 23, 59),
          preference: TimeFormatPreference.h24,
        ),
        '23:59',
      );
    });

    test('system preference follows systemUses24Hour flag', () {
      final dt = DateTime(2026, 11, 23, 20, 15);
      expect(
        TimeFormatter.formatTime(
          dt,
          preference: TimeFormatPreference.system,
          systemUses24Hour: false,
        ),
        '8:15 PM',
      );
      expect(
        TimeFormatter.formatTime(
          dt,
          preference: TimeFormatPreference.system,
          systemUses24Hour: true,
        ),
        '20:15',
      );
    });

    test('formatHm and formatMinutes delegate cleanly', () {
      expect(
        TimeFormatter.formatHm('21:30', preference: TimeFormatPreference.h12),
        '9:30 PM',
      );
      expect(
        TimeFormatter.formatHm('09:00', preference: TimeFormatPreference.h24),
        '09:00',
      );
      expect(
        TimeFormatter.formatMinutes(240, preference: TimeFormatPreference.h12),
        '4:00 AM',
      );
      expect(
        TimeFormatter.formatMinutes(240, preference: TimeFormatPreference.h24),
        '04:00',
      );
    });

    test(
      'formatLongDate and formatShortDate format in English locale',
      () async {
        await TimeFormatter.initializeLocale('en_GB');
        final d = DateTime(2026, 11, 23);
        expect(
          TimeFormatter.formatLongDate(d, locale: 'en_GB'),
          'Monday, 23 November',
        );
        expect(TimeFormatter.formatShortDate(d, locale: 'en_GB'), '23 Nov');
      },
    );
  });
}
