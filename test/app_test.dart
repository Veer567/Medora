import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/app.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/today/application/today_providers.dart';

void main() {
  testWidgets('MediRemApp mounts with the 5-slot bottom nav', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 13, 30)),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: const MediRemApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // The bottom-nav shell is present.
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Medicines'), findsWidgets);
    expect(find.text('Insights'), findsWidgets);
    expect(find.text('Family'), findsWidgets);

    // Dispose and flush drift stream-close timers.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
