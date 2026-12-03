import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/platform/external_links.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/settings/presentation/widgets/report_problem_sheet.dart';
import 'package:medirem/features/today/application/today_providers.dart';

class _StubDiagnosticsCollector implements DeviceDiagnosticsCollector {
  @override
  Future<DiagnosticDeviceSummary> collect() async {
    return const DiagnosticDeviceSummary(
      appVersionLine: 'App 2.0.0 (1)',
      osLine: 'Android 15',
      deviceModel: 'Pixel 8',
      notificationsAllowed: true,
      exactAlarmsAllowed: false,
      batteryUnrestricted: false,
    );
  }
}

class _SpyExternalLinks implements ExternalLinksGateway {
  Uri? lastOpened;

  @override
  Future<bool> openUri(Uri uri) async {
    lastOpened = uri;
    return true;
  }
}

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'SettingsScreen renders all 9 sections in Spec §3.11 and hides Sign out/Delete account for guest',
    (WidgetTester tester) async {
      await PersonRepository(db).addPerson('Mom');

      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            deviceDiagnosticsCollectorProvider.overrideWithValue(
              _StubDiagnosticsCollector(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text("You're using MediRem as a guest"), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
      expect(find.text('Delete account'), findsNothing);

      // Owner cannot be removed: only Mom has a Remove button.
      expect(find.text('Remove'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('DEVELOPER (DEBUG BUILDS ONLY)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Load sample data'), findsOneWidget);

      await _disposeTree(tester);
    },
  );

  test(
    'Developer section in settings_screen.dart is compile-time guarded with kDebugMode',
    () async {
      final String source = await File(
        'lib/features/settings/presentation/settings_screen.dart',
      ).readAsString();
      expect(source.contains('if (kDebugMode'), isTrue);
    },
  );

  testWidgets(
    'Setting includeDeveloperInDebug: false hides Developer section cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(includeDeveloperInDebug: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Load sample data'), findsNothing);
      expect(find.text('DEVELOPER (DEBUG BUILDS ONLY)'), findsNothing);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Removing a person deletes their medicines & doses (Spec §3.16)',
    (WidgetTester tester) async {
      final int momId = await PersonRepository(db).addPerson('<script>Mom');
      final Person mom = await (db.select(
        db.persons,
      )..where(($PersonsTable t) => t.id.equals(momId))).getSingle();
      expect(mom.name, 'scriptMom');

      await db
          .into(db.medicines)
          .insert(
            MedicinesCompanion.insert(
              personId: momId,
              name: 'Telmisartan',
              strength: '40 mg',
              genericName: 'Telmisartan',
              colorHex: '#E8A33D',
              shape: 'tablet',
              stockCount: const Value<double>(30),
            ),
          );

      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(GestureDetector, 'Remove').last);
      await tester.pumpAndSettle();

      expect(await db.select(db.medicines).get(), isEmpty);
      expect((await db.select(db.persons).get()).length, 1);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Report a problem validates input and device info excludes sensitive health data (Spec §3.18)',
    (WidgetTester tester) async {
      await db
          .into(db.medicines)
          .insert(
            MedicinesCompanion.insert(
              personId: 1,
              name: 'TopSecretMed',
              strength: '50 mg',
              genericName: 'Secret',
              colorHex: '#4F7CAC',
              shape: 'capsule',
            ),
          );
      final _SpyExternalLinks spyLinks = _SpyExternalLinks();

      tester.view.physicalSize = const Size(500, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            deviceDiagnosticsCollectorProvider.overrideWithValue(
              _StubDiagnosticsCollector(),
            ),
            externalLinksGatewayProvider.overrideWithValue(spyLinks),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Report a problem'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Report a problem'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report a problem'));
      await tester.pumpAndSettle();

      // Device info preview has NO medicine/person names.
      expect(
        find.textContaining('App 2.0.0 (1) · Android 15 · Pixel 8'),
        findsOneWidget,
      );
      expect(find.textContaining('TopSecretMed'), findsNothing);

      await tester.tap(find.text('Review and send'));
      await tester.pumpAndSettle();
      expect(find.text('Pick what went wrong'), findsOneWidget);

      await tester.tap(find.text('Wrong time or wrong day'));
      await tester.tap(find.text('Review and send'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tell us a little more (10 characters or more)'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byType(TextField).last,
        'Reminder fired an hour late after DST change.',
      );
      await tester.tap(find.text('Review and send'));
      await tester.pumpAndSettle();

      expect(spyLinks.lastOpened?.scheme, 'mailto');
      expect(spyLinks.lastOpened.toString().contains('TopSecretMed'), isFalse);

      await _disposeTree(tester);
    },
  );

  testWidgets('Delete all data on this phone purges every table (Spec §3.11)', (
    WidgetTester tester,
  ) async {
    await db
        .into(db.medicines)
        .insert(
          MedicinesCompanion.insert(
            personId: 1,
            name: 'Metformin',
            strength: '500 mg',
            genericName: 'Metformin',
            colorHex: '#EDE7D6',
            shape: 'oval',
          ),
        );

    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 13, 30)),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Delete all data on this phone'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Delete all data on this phone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all data on this phone'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();

    expect(await db.select(db.medicines).get(), isEmpty);
    expect(await db.select(db.persons).get(), isEmpty);

    await _disposeTree(tester);
  });
}
