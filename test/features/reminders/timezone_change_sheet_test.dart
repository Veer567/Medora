import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/formatting/time_formatter.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/features/reminders/presentation/widgets/timezone_change_sheet.dart';

void main() {
  testWidgets('TimeZoneChangeSheet renders options and returns user choice', (
    WidgetTester tester,
  ) async {
    TimeZoneChangeChoice? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () async {
                result = await showTimeZoneChangeSheet(
                  context,
                  homeZoneId: 'Asia/Kolkata',
                  newZoneId: 'Europe/London',
                  timePreference: TimeFormatPreference.h24,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Your time zone changed'), findsOneWidget);
    expect(find.textContaining('08:00'), findsWidgets);

    await tester.tap(find.text('Same clock times'));
    await tester.pumpAndSettle();

    expect(result, TimeZoneChangeChoice.followPhone);
  });
}
