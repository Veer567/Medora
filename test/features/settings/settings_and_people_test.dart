import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/audio/sound_service.dart';
import 'package:medirem/core/platform/external_links.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/settings/presentation/widgets/report_problem_sheet.dart';
import 'package:medirem/features/shell/presentation/app_shell.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

class _SpySoundService extends SoundService {
  int clackCalls = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> playClack() async {
    clackCalls++;
  }

  @override
  Future<void> dispose() async {}
}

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

Future<void> _openSubPage(WidgetTester tester, String rowTitle) async {
  final Finder row = find.text(rowTitle);
  await tester.scrollUntilVisible(
    row,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _goBack(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Back'));
  await tester.pumpAndSettle();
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
    'Settings home shows guest card and 7 summary rows, navigates to all sub-pages and back (Spec §3.11)',
    (WidgetTester tester) async {
      await PersonRepository(db).addPerson('Mom');

      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            reminderHealthCheckerProvider.overrideWithValue(
              () async => const ReminderHealthStatus(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Home list
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text("You're using Medora as a guest"), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('Sign out'), findsNothing);
      expect(find.text('Delete account'), findsNothing);
      // Permission healthy -> no Fix card and no wall of inline controls
      expect(find.text('Reminders may be late'), findsNothing);
      expect(find.text('Count as missed after'), findsNothing);

      for (final (String row, String expectedChild) in const <(String, String)>[
        ('People', '+ Add a person'),
        ('Reminders', 'Morning'),
        ('Refills and pharmacy', 'Refill alerts'),
        ('Privacy and security', 'Hide names on the lock screen'),
        ('Backup and data', 'Back up now'),
        ('Appearance', 'Larger text'),
        ('Help and about', 'Report a problem'),
      ]) {
        await _openSubPage(tester, row);
        expect(find.text(row), findsOneWidget);
        expect(find.text(expectedChild), findsOneWidget);
        await _goBack(tester);
        expect(find.text('Settings'), findsOneWidget);
      }

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Fix card appears only when a reminder permission or battery setting is missing (Spec §3.11)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      ReminderHealthStatus status = const ReminderHealthStatus(
        notificationsAllowed: true,
        exactAlarmsAllowed: false,
        batteryUnrestricted: true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            reminderHealthCheckerProvider.overrideWithValue(() async => status),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reminders may be late'), findsOneWidget);
      expect(
        find.text('"Alarms & reminders" is turned off for Medora.'),
        findsOneWidget,
      );
      expect(find.text('Fix'), findsOneWidget);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Reminders sub-page collapses Advanced by default and expands/collapses cleanly',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            reminderHealthCheckerProvider.overrideWithValue(
              () async => const ReminderHealthStatus(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openSubPage(tester, 'Reminders');

      expect(find.text('Morning'), findsOneWidget);
      expect(find.text('Night'), findsOneWidget);
      expect(find.text('Advanced'), findsOneWidget);
      // Collapsed by default and no permanent status rows
      expect(find.text('Count as missed after'), findsNothing);
      expect(find.text('Notifications'), findsNothing);
      expect(find.text('Alarms & reminders'), findsNothing);

      // Expand Advanced
      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();

      expect(find.text('Count as missed after'), findsOneWidget);
      expect(find.text('Your day starts at'), findsOneWidget);
      expect(find.text('Remind me again'), findsOneWidget);
      expect(find.text('Hide advanced'), findsOneWidget);

      // Collapse again
      await tester.scrollUntilVisible(
        find.text('Hide advanced'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Hide advanced'));
      await tester.tap(find.text('Hide advanced'));
      await tester.pumpAndSettle();

      expect(find.text('Count as missed after'), findsNothing);
      expect(find.text('Advanced'), findsOneWidget);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Developer options stay hidden until version is tapped 7 times, and remain hidden when includeDeveloperInDebug is false',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1200);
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

      await _openSubPage(tester, 'Help and about');

      expect(find.text('Load sample data'), findsNothing);
      expect(find.text('DEVELOPER (DEBUG BUILDS ONLY)'), findsNothing);

      final Finder versionBtn = find.text('Medora 2.0.0 (1)');
      await tester.scrollUntilVisible(
        versionBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(versionBtn);
      await tester.pumpAndSettle();

      for (int i = 0; i < 6; i++) {
        await tester.tap(versionBtn);
        await tester.pump();
      }
      expect(find.text('Load sample data'), findsNothing);

      await tester.tap(versionBtn);
      await tester.pumpAndSettle();

      expect(find.text('DEVELOPER (DEBUG BUILDS ONLY)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Load sample data'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Load sample data'), findsOneWidget);
      expect(find.text('Preview a reminder'), findsOneWidget);

      // Re-test with includeDeveloperInDebug: false
      await tester.pumpWidget(const SizedBox());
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
      await _openSubPage(tester, 'Help and about');

      final Finder versionBtnRelease = find.text('Medora 2.0.0 (1)');
      await tester.ensureVisible(versionBtnRelease);
      for (int i = 0; i < 8; i++) {
        await tester.tap(versionBtnRelease);
        await tester.pump();
      }
      expect(find.text('Load sample data'), findsNothing);
      expect(find.text('DEVELOPER (DEBUG BUILDS ONLY)'), findsNothing);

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

      tester.view.physicalSize = const Size(500, 1200);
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

      await _openSubPage(tester, 'People');

      // Owner cannot be removed: only Mom has Remove.
      expect(find.text('Remove'), findsOneWidget);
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

      tester.view.physicalSize = const Size(500, 1200);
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

      await _openSubPage(tester, 'Help and about');

      await tester.tap(find.text('Report a problem'));
      await tester.pumpAndSettle();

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

    tester.view.physicalSize = const Size(500, 1200);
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

    await _openSubPage(tester, 'Backup and data');

    await tester.tap(find.text('Delete all data on this phone'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();

    expect(await db.select(db.medicines).get(), isEmpty);
    expect(await db.select(db.persons).get(), isEmpty);

    await _disposeTree(tester);
  });

  testWidgets('Settings renders cleanly at 200% text scale on 360dp phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 13, 30)),
          reminderHealthCheckerProvider.overrideWithValue(
            () async => const ReminderHealthStatus(exactAlarmsAllowed: false),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          builder: (BuildContext ctx, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              ctx,
            ).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Reminders may be late'), findsOneWidget);

    await _disposeTree(tester);
  });

  testWidgets(
    'Battery optimization alert card dismisses cleanly and lifecycle resume refreshes exact alarm warning',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      ReminderHealthStatus status = const ReminderHealthStatus(
        notificationsAllowed: true,
        exactAlarmsAllowed: false,
        batteryUnrestricted: false,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            reminderHealthCheckerProvider.overrideWithValue(() async => status),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Exact alarm missing first -> Dismiss not shown yet.
      expect(find.text('Reminders may be late'), findsOneWidget);
      expect(find.text('Dismiss'), findsNothing);

      // User grants exact alarms in system settings -> app resumes -> card updates to battery warning with Dismiss.
      status = const ReminderHealthStatus(
        notificationsAllowed: true,
        exactAlarmsAllowed: true,
        batteryUnrestricted: false,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Reminders may be late'), findsOneWidget);
      expect(find.text('Dismiss'), findsOneWidget);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text('Reminders may be late'), findsNothing);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Larger text scales Settings globally via SimpleModeTextScope and Lid sound previews on toggle ON',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(500, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final _SpySoundService spySound = _SpySoundService();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            soundServiceProvider.overrideWithValue(spySound),
            reminderHealthCheckerProvider.overrideWithValue(
              () async => const ReminderHealthStatus(),
            ),
          ],
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? _) {
              final bool simple = ref.watch(simpleModeProvider);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                builder: (BuildContext innerCtx, Widget? child) =>
                    SimpleModeTextScope.apply(
                      innerCtx,
                      simple: simple,
                      child: child!,
                    ),
                home: const SettingsScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openSubPage(tester, 'Appearance');

      // Initial scale = 1.0
      expect(
        MediaQuery.textScalerOf(
          tester.element(find.text('Larger text')),
        ).scale(1.0),
        1.0,
      );

      // Turn Larger text ON -> Settings immediately scales >= 1.25x.
      await tester.tap(find.text('Larger text'));
      await tester.pumpAndSettle();
      expect(
        MediaQuery.textScalerOf(
          tester.element(find.text('Larger text')),
        ).scale(1.0),
        greaterThanOrEqualTo(1.25),
      );

      // Turn Lid sound OFF then ON -> plays clack preview when turned ON.
      await tester.tap(find.text('Lid sound'));
      await tester.pumpAndSettle();
      expect(spySound.clackCalls, 0);

      await tester.tap(find.text('Lid sound'));
      await tester.pumpAndSettle();
      expect(spySound.clackCalls, 1);

      await _disposeTree(tester);
    },
  );

  testWidgets('Settings renders full Hindi and Gujarati translations cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final (Locale locale, String appearanceTitle, String largerText)
        in const <(Locale, String, String)>[
          (Locale('hi'), 'दिखावट', 'बड़ा टेक्स्ट'),
          (Locale('gu'), 'દેખાવ', 'મોટા અક્ષરો'),
        ]) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey<Locale>(locale),
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(
              () => DateTime(2026, 11, 23, 13, 30),
            ),
            reminderHealthCheckerProvider.overrideWithValue(
              () async => const ReminderHealthStatus(),
            ),
          ],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: SettingsScreen(key: ValueKey<Locale>(locale)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await _openSubPage(tester, appearanceTitle);
      expect(find.text(largerText), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await _disposeTree(tester);
  });
}
