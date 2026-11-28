import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/core/widgets/app_button.dart';
import 'package:medirem/core/widgets/app_card.dart';
import 'package:medirem/core/widgets/app_icons.dart';
import 'package:medirem/core/widgets/medirem_logo.dart';
import 'package:medirem/core/widgets/scan_capsule_button.dart';
import 'package:medirem/core/widgets/status_tag.dart';

void main() {
  Widget wrapWidget(Widget child, {bool dark = false}) {
    return MaterialApp(
      theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('Spec Widgets Tests', () {
    testWidgets('AppButton renders and handles tap callback', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWidget(AppButton(text: 'Taken', onPressed: () => tapped = true)),
      );

      expect(find.text('Taken'), findsOneWidget);
      await tester.tap(find.byType(AppButton));
      expect(tapped, isTrue);
    });

    testWidgets('AppCard renders child with border and padding', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(const AppCard(child: Text('Card Content'))),
      );

      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('StatusTag renders variants', (WidgetTester tester) async {
      await tester.pumpWidget(
        wrapWidget(
          const Column(
            children: <Widget>[
              StatusTag.ok('OK'),
              StatusTag.warn('Low'),
              StatusTag.alert('Missed'),
            ],
          ),
        ),
      );

      expect(find.text('OK'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('Missed'), findsOneWidget);
    });

    testWidgets('MediRemLogo renders icon and wordmark', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(wrapWidget(const MediRemLogo()));

      expect(find.text('MediRem'), findsOneWidget);
    });

    testWidgets('ScanCapsuleButton renders and responds to tap', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrapWidget(ScanCapsuleButton(onTap: () => tapped = true)),
      );

      expect(find.byType(ScanCapsuleButton), findsOneWidget);
      await tester.tap(find.byType(ScanCapsuleButton));
      expect(tapped, isTrue);
    });

    testWidgets('AppIcon renders all 14 icon types without errors', (
      WidgetTester tester,
    ) async {
      for (final icon in AppIconType.values) {
        await tester.pumpWidget(wrapWidget(AppIcon(icon, size: 24.0)));
        expect(find.byType(AppIcon), findsOneWidget);
      }
    });
  });
}
