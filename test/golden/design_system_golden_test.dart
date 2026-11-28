import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_colors.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/core/widgets/app_button.dart';
import 'package:medirem/core/widgets/medirem_logo.dart';
import 'package:medirem/core/widgets/pill_view.dart';
import 'package:medirem/core/widgets/scan_capsule_button.dart';
import 'package:medirem/core/widgets/status_tag.dart';

Widget createTestHarness(Widget child, {bool dark = false}) {
  return ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: Scaffold(
        backgroundColor: dark
            ? const Color(0xFF161512)
            : const Color(0xFFF2EFE7),
        body: Center(child: child),
      ),
    ),
  );
}

void main() {
  group('Design System Golden Tests', () {
    testWidgets('Golden: MediRemLogo light and dark', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // Light
      await tester.pumpWidget(
        createTestHarness(const MediRemLogo(), dark: false),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MediRemLogo),
        matchesGoldenFile('goldens/medirem_logo_light.png'),
      );

      // Dark
      await tester.pumpWidget(
        createTestHarness(const MediRemLogo(), dark: true),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MediRemLogo),
        matchesGoldenFile('goldens/medirem_logo_dark.png'),
      );
    });

    testWidgets('Golden: AppButtons light and dark', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 300);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final Widget buttonGroup = Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppButton(text: 'Taken', isFullWidth: true, onPressed: () {}),
            const SizedBox(height: 12.0),
            AppButton(
              text: 'Snooze 10m',
              variant: AppButtonVariant.soft,
              isFullWidth: true,
              onPressed: () {},
            ),
            const SizedBox(height: 12.0),
            AppButton(
              text: 'Delete',
              variant: AppButtonVariant.danger,
              isFullWidth: true,
              onPressed: () {},
            ),
          ],
        ),
      );

      await tester.pumpWidget(createTestHarness(buttonGroup, dark: false));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Column),
        matchesGoldenFile('goldens/buttons_light.png'),
      );

      await tester.pumpWidget(createTestHarness(buttonGroup, dark: true));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Column),
        matchesGoldenFile('goldens/buttons_dark.png'),
      );
    });

    testWidgets('Golden: PillView shapes and colors', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const Widget pillRow = Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PillView(color: AppColors.pillAmber, shape: PillShape.capsule),
          SizedBox(width: 12.0),
          PillView(color: AppColors.pillBlue, shape: PillShape.tablet),
          SizedBox(width: 12.0),
          PillView(color: AppColors.pillRose, shape: PillShape.oval),
          SizedBox(width: 12.0),
          PillView.mini(color: AppColors.pillGreen),
        ],
      );

      await tester.pumpWidget(createTestHarness(pillRow, dark: false));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Row),
        matchesGoldenFile('goldens/pills_light.png'),
      );
    });

    testWidgets('Golden: ScanCapsuleButton', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(200, 200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final Widget button = ScanCapsuleButton(onTap: () {});

      await tester.pumpWidget(createTestHarness(button, dark: false));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(ScanCapsuleButton),
        matchesGoldenFile('goldens/scan_capsule_button.png'),
      );
    });

    testWidgets('Golden: StatusTags light and dark', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      const Widget tags = Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        children: <Widget>[
          StatusTag.ok('OK'),
          StatusTag.warn('Low'),
          StatusTag.alert('Missed'),
          StatusTag('Paused'),
        ],
      );

      await tester.pumpWidget(createTestHarness(tags, dark: false));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Wrap),
        matchesGoldenFile('goldens/status_tags_light.png'),
      );

      await tester.pumpWidget(createTestHarness(tags, dark: true));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Wrap),
        matchesGoldenFile('goldens/status_tags_dark.png'),
      );
    });
  });
}
