import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_colors.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/core/widgets/pill_view.dart';
import 'package:medirem/features/reminders/presentation/widgets/exact_alarm_banner.dart';
import 'package:medirem/features/reminders/presentation/widgets/preview_reminder_banner.dart';

Widget _harness(Widget child, {bool dark = false}) {
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: Scaffold(
        backgroundColor: dark
            ? const Color(0xFF161512)
            : const Color(0xFFF2EFE7),
        body: Padding(
          padding: const EdgeInsets.all(16),
          // Bound the width so Expanded action buttons have a definite slot
          // (in the app the banner is width-bounded by a Positioned left/right).
          child: Center(child: SizedBox(width: 408, child: child)),
        ),
      ),
    ),
  );
}

void main() {
  group('Reminder widget goldens', () {
    testWidgets('PreviewReminderBanner light and dark', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(440, 260);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      Widget banner() => PreviewReminderBanner(
        pillColor: AppColors.pillBlue,
        pillShape: PillShape.capsule,
        title: 'Amlodipine 5 mg',
        subtitle: 'MediRem · now · Your 1:30 PM pill',
        onTaken: () {},
        onSnooze: () {},
        onSkip: () {},
      );

      await tester.pumpWidget(_harness(banner(), dark: false));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PreviewReminderBanner),
        matchesGoldenFile('goldens/preview_reminder_banner_light.png'),
      );

      await tester.pumpWidget(_harness(banner(), dark: true));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(PreviewReminderBanner),
        matchesGoldenFile('goldens/preview_reminder_banner_dark.png'),
      );
    });

    testWidgets('ExactAlarmBanner light and dark', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(440, 320);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _harness(ExactAlarmBanner(onAllow: () {}), dark: false),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ExactAlarmBanner),
        matchesGoldenFile('goldens/exact_alarm_banner_light.png'),
      );

      await tester.pumpWidget(
        _harness(ExactAlarmBanner(onAllow: () {}), dark: true),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ExactAlarmBanner),
        matchesGoldenFile('goldens/exact_alarm_banner_dark.png'),
      );
    });
  });
}
