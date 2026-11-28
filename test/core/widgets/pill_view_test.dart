import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_colors.dart';
import 'package:medirem/core/widgets/pill_view.dart';

void main() {
  group('PillView Component Tests', () {
    testWidgets('renders capsule shape without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PillView(
              color: AppColors.pillAmber,
              shape: PillShape.capsule,
            ),
          ),
        ),
      );
      expect(find.byType(PillView), findsOneWidget);
    });

    testWidgets('renders tablet shape without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PillView(color: AppColors.pillBlue, shape: PillShape.tablet),
          ),
        ),
      );
      expect(find.byType(PillView), findsOneWidget);
    });

    testWidgets('renders oval shape without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PillView(color: AppColors.pillRose, shape: PillShape.oval),
          ),
        ),
      );
      expect(find.byType(PillView), findsOneWidget);
    });

    testWidgets('renders mini variant unrotated without errors', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: PillView.mini(color: AppColors.pillGreen)),
        ),
      );
      expect(find.byType(PillView), findsOneWidget);
    });

    test('PillShape.fromString parses demo values correctly', () {
      expect(PillShape.fromString('cap'), PillShape.capsule);
      expect(PillShape.fromString('capsule'), PillShape.capsule);
      expect(PillShape.fromString('tab'), PillShape.tablet);
      expect(PillShape.fromString('tablet'), PillShape.tablet);
      expect(PillShape.fromString('oval'), PillShape.oval);
      expect(PillShape.fromString(null), PillShape.capsule);
    });
  });
}
