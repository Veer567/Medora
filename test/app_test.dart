import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/app.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/security/app_lock_service.dart';
import 'package:medirem/features/today/application/today_providers.dart';

class _FakeAuthGateway implements LocalAuthGateway {
  _FakeAuthGateway();

  @override
  Future<bool> canCheckDeviceAuth() async => true;

  @override
  Future<bool> authenticate({required String localizedReason}) async => true;
}

void main() {
  testWidgets('MediRemApp mounts with the 5-slot bottom nav when onboarded', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await SettingsRepository(db).setOnboardingCompleted(true);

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

  testWidgets('MediRemApp shows Onboarding on first launch', (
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
    await tester.pumpAndSettle();

    expect(find.text('Your pill box,\nin your pocket.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('App lock covers content on cold start and unlocks cleanly', (
    WidgetTester tester,
  ) async {
    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final SettingsRepository settings = SettingsRepository(db);
    await settings.setOnboardingCompleted(true);
    await settings.setAppLockEnabled(true);
    await (db.update(db.medicines)).write(const MedicinesCompanion());

    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          localAuthGatewayProvider.overrideWithValue(_FakeAuthGateway()),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 13, 30)),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: const MediRemApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('MediRem is locked'), findsOneWidget);
    expect(find.text('Today'), findsNothing);

    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('MediRem is locked'), findsNothing);
    expect(find.text('Today'), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
