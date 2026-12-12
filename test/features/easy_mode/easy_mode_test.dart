import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Person;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/app.dart';
import 'package:medirem/core/audio/sound_service.dart';
import 'package:medirem/core/platform/external_links.dart';
import 'package:medirem/core/routing/app_router.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/repositories/dose_repository.dart';
import 'package:medirem/data/repositories/medicine_repository.dart';
import 'package:medirem/data/repositories/person_repository.dart';
import 'package:medirem/data/repositories/settings_repository.dart';
import 'package:medirem/data/repositories/slot_calculator.dart';
import 'package:medirem/data/security/app_lock_service.dart';
import 'package:medirem/features/easy_mode/data/helper_pin_service.dart';
import 'package:medirem/features/easy_mode/data/tts_service.dart';
import 'package:medirem/features/easy_mode/presentation/easy_help_screen.dart';
import 'package:medirem/features/easy_mode/presentation/easy_home_screen.dart';
import 'package:medirem/features/easy_mode/presentation/easy_reminder_screen.dart';
import 'package:medirem/features/easy_mode/presentation/easy_setup_wizard_screen.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/l10n/app_localizations.dart';

class _InMemoryPinStorage implements HelperPinStorage {
  final Map<String, String> _map = <String, String>{};

  @override
  Future<void> delete(String key) async => _map.remove(key);

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async => _map[key] = value;
}

class _FakeTtsGateway implements TtsGateway {
  final List<String> spoken = <String>[];
  int stopCalls = 0;

  @override
  Future<void> dispose() async {}

  @override
  Future<TtsLanguageReport> probeAvailability(String appLanguageCode) async {
    return TtsLanguageReport(
      appLanguageCode: appLanguageCode,
      selectedLanguageTag: 'en-IN',
      supportedAppLanguageTags: const <String, String?>{
        'en': 'en-IN',
        'hi': 'hi-IN',
        'gu': 'gu-IN',
      },
      totalDeviceLanguages: 3,
      totalDeviceVoices: 3,
      canSpeak: true,
    );
  }

  @override
  Future<bool> speak(String text, {required String appLanguageCode}) async {
    spoken.add(text);
    return true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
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

class _NoopSoundService extends SoundService {
  @override
  Future<void> init() async {}

  @override
  Future<void> playClack() async {}

  @override
  Future<void> dispose() async {}
}

class _NoopLocalAuth implements LocalAuthGateway {
  @override
  Future<bool> authenticate({required String localizedReason}) async => false;

  @override
  Future<bool> canCheckDeviceAuth() async => false;
}

class _StubNotificationService extends NotificationService {
  _StubNotificationService(AppDatabase db)
    : super(
        db: db,
        doseRepo: DoseRepository(db),
        medRepo: MedicineRepository(db),
        settingsRepo: SettingsRepository(db),
      );

  @override
  Future<void> init({bool backgroundMode = false}) async {}

  @override
  Future<ReminderReconcileResult> reconcileAll({DateTime? now}) async {
    return const ReminderReconcileResult(
      scheduledCount: 0,
      horizonEnd: null,
      runsOutSoon: false,
    );
  }
}

Future<void> _disposeTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

Future<int> _insertMed(
  AppDatabase db, {
  required int personId,
  required String name,
  String shape = 'tablet',
  String colorHex = '#7DB36B',
  bool isAsNeeded = false,
  double stockCount = 20,
}) {
  return db
      .into(db.medicines)
      .insert(
        MedicinesCompanion.insert(
          personId: personId,
          name: name,
          strength: '500 mg',
          genericName: name.toLowerCase(),
          colorHex: colorHex,
          shape: shape,
          isAsNeeded: Value<bool>(isAsNeeded),
          stockCount: Value<double>(stockCount),
        ),
      );
}

Future<int> _insertDose(
  AppDatabase db, {
  required int personId,
  required int medicineId,
  required DateTime plannedAt,
  String status = 'pending',
}) {
  return db
      .into(db.doseEvents)
      .insert(
        DoseEventsCompanion.insert(
          personId: personId,
          medicineId: medicineId,
          plannedAt: plannedAt,
          logicalDate: SlotCalculator.logicalDateKey(plannedAt),
          amount: const Value<double>(1),
          status: Value<String>(status),
        ),
      );
}

void main() {
  late AppDatabase db;
  late _InMemoryPinStorage pinStorage;
  late _FakeTtsGateway fakeTts;
  late _SpyExternalLinks fakeLinks;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await SettingsRepository(db).setOnboardingCompleted(true);
    pinStorage = _InMemoryPinStorage();
    fakeTts = _FakeTtsGateway();
    fakeLinks = _SpyExternalLinks();
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'Wizard validates name/phone/PIN, sanitizes helper name, and enables Easy mode',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            helperPinServiceProvider.overrideWithValue(
              HelperPinService(
                storage: pinStorage,
                kdfMemoryKiB: 256,
                kdfIterations: 1,
              ),
            ),
            reminderHealthCheckerProvider.overrideWithValue(
              () async => const ReminderHealthStatus(),
            ),
            soundServiceProvider.overrideWithValue(_NoopSoundService()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const EasyModeSetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Someone who needs it simple -> Continue
      expect(find.text('Who will use this phone?'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Validation errors on empty name & bad phone, and HTML sanitization
      expect(find.text('Who should they call for help?'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text("Type the helper's name"), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Priya<b>');
      await tester.enterText(find.byType(TextField).at(1), '123');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Type a valid phone number'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(1), '9876543210');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: PIN validation (reject short PIN, accept 4 digits)
      expect(find.text('Set a helper PIN'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '12');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('The PIN needs 4 digits'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '2468');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 4: Check reminders work & Turn on Easy mode
      expect(find.text('Check reminders work'), findsOneWidget);
      expect(find.text('Allowed'), findsNWidgets(2));
      expect(find.text('Unrestricted'), findsOneWidget);

      // Note: without GoRouter in standalone MaterialApp home, turn-on writes DB;
      // catch navigator absence if any, or use router harness. Let's inspect DB!
      await tester.tap(find.text('Turn on Easy mode'));
      await tester.pumpAndSettle();

      final UserSetting s = await SettingsRepository(db).getSettings();
      expect(s.easyModeEnabled, true);
      expect(s.easyHelperName, 'Priyab');
      expect(s.easyHelperPhone, '9876543210');
      expect(s.repeatCount, 3);
      expect(s.repeatIntervalMinutes, 10);
      expect(s.vibrateEnabled, true);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Easy mode hides complex tabs/routes, gates Helper settings behind PIN, and turns off cleanly',
    (WidgetTester tester) async {
      final DateTime now = DateTime(2026, 11, 23, 13, 30);
      final HelperPinService pinService = HelperPinService(
        storage: pinStorage,
        kdfMemoryKiB: 256,
        kdfIterations: 1,
      );
      await pinService.setPin('1234');
      await SettingsRepository(db).setEasyModeConfig(
        enabled: true,
        helperName: 'Priya',
        helperPhone: '+919876543210',
      );

      tester.view.physicalSize = const Size(420, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final ProviderContainer container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
          reducedMotionProvider.overrideWithValue(true),
          notificationServiceProvider.overrideWithValue(
            _StubNotificationService(db),
          ),
          helperPinServiceProvider.overrideWithValue(pinService),
          ttsGatewayProvider.overrideWithValue(fakeTts),
          externalLinksGatewayProvider.overrideWithValue(fakeLinks),
          soundServiceProvider.overrideWithValue(_NoopSoundService()),
          localAuthGatewayProvider.overrideWithValue(_NoopLocalAuth()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MediRemApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Only 2 tabs (Today, Help); hidden tabs and Scan never rendered.
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Help'), findsOneWidget);
      expect(find.text('Medicines'), findsNothing);
      expect(find.text('Insights'), findsNothing);
      expect(find.text('Family'), findsNothing);
      expect(find.bySemanticsLabel('Scan prescription'), findsNothing);

      // Navigating directly to hidden routes or locked helper settings redirects to /today.
      final router = container.read(appRouterProvider);
      router.go('/medicines');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/today');

      router.go('/settings');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/today');

      router.go('/easy-helper');
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, '/today');

      // Switch to Help tab -> For helpers -> wrong PIN rejected -> right PIN opens Helper Settings -> Turn off Easy mode
      await tester.tap(find.text('Help'));
      await tester.pumpAndSettle();
      expect(find.text('Need help?'), findsOneWidget);

      await tester.tap(find.text('For helpers'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '9999');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('That PIN is not right (4 tries left)'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '1234');
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Easy mode is on'), findsOneWidget);
      await tester.tap(find.text('Turn off Easy mode'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn off'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      // All 4 standard tabs restored!
      expect(find.text('Medicines'), findsOneWidget);
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Group of 3 pills Take it + persistent Well done Undo + Missed card Yes/No',
    (WidgetTester tester) async {
      final DateTime now = DateTime(2026, 11, 23, 13, 30);
      await SettingsRepository(db).setEasyModeConfig(
        enabled: true,
        helperName: 'Priya',
        helperPhone: '+919876543210',
      );
      // Non-owner person (must NOT appear on Easy Home)
      final int momId = await PersonRepository(db).addPerson('Mom');
      final int momMed = await _insertMed(
        db,
        personId: momId,
        name: 'MomSecretMed',
      );
      await _insertDose(
        db,
        personId: momId,
        medicineId: momMed,
        plannedAt: now,
      );

      // As-needed owner medicine (must NOT appear on Easy Home)
      final int prnMed = await _insertMed(
        db,
        personId: 1,
        name: 'ParacetamolPRN',
        isAsNeeded: true,
      );
      await _insertDose(db, personId: 1, medicineId: prnMed, plannedAt: now);

      // Missed morning medicine (08:00, >60m grace window)
      final DateTime morning8 = DateTime(2026, 11, 23, 8, 0);
      final int morningMed = await _insertMed(
        db,
        personId: 1,
        name: 'Thyronorm',
        stockCount: 10,
      );
      final int morningDoseId = await _insertDose(
        db,
        personId: 1,
        medicineId: morningMed,
        plannedAt: morning8,
      );

      // Due group of 3 afternoon pills (13:30)
      final int m1 = await _insertMed(
        db,
        personId: 1,
        name: 'Metformin',
        stockCount: 10,
      );
      final int m2 = await _insertMed(
        db,
        personId: 1,
        name: 'Dolo',
        stockCount: 10,
      );
      final int m3 = await _insertMed(
        db,
        personId: 1,
        name: 'Shelcal',
        stockCount: 10,
      );
      await _insertDose(db, personId: 1, medicineId: m1, plannedAt: now);
      await _insertDose(db, personId: 1, medicineId: m2, plannedAt: now);
      await _insertDose(db, personId: 1, medicineId: m3, plannedAt: now);

      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
            soundServiceProvider.overrideWithValue(_NoopSoundService()),
            externalLinksGatewayProvider.overrideWithValue(fakeLinks),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const EasyHomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Non-owner & PRN hidden
      expect(find.textContaining('MomSecretMed'), findsNothing);
      expect(find.textContaining('ParacetamolPRN'), findsNothing);

      // Missed card visible with helper prompt
      expect(
        find.text('You may have missed your 8:00 AM pills'),
        findsOneWidget,
      );
      expect(find.text('Not sure? Call Priya.'), findsOneWidget);

      // Take now button >= 72 dp tall
      await tester.scrollUntilVisible(
        find.text('I took it'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final Finder takeNowBtn = find.widgetWithText(InkWell, 'I took it');
      final Size takeNowSize = tester.getSize(takeNowBtn);
      expect(takeNowSize.height, greaterThanOrEqualTo(72.0));

      // Tap I took it for the group of 3
      await tester.tap(find.text('I took it'));
      await tester.pumpAndSettle();

      // Persistent green card + Oops, undo; all 3 stocks decremented
      expect(find.text('Taken. Well done!'), findsOneWidget);
      expect(find.text('Oops, undo'), findsOneWidget);
      final Medicine afterM1 = await (db.select(
        db.medicines,
      )..where((t) => t.id.equals(m1))).getSingle();
      final Medicine afterM2 = await (db.select(
        db.medicines,
      )..where((t) => t.id.equals(m2))).getSingle();
      final Medicine afterM3 = await (db.select(
        db.medicines,
      )..where((t) => t.id.equals(m3))).getSingle();
      expect(afterM1.stockCount, 9.0);
      expect(afterM2.stockCount, 9.0);
      expect(afterM3.stockCount, 9.0);

      // Undo restores all 3!
      await tester.tap(find.text('Oops, undo'));
      await tester.pumpAndSettle();
      expect(find.text('Taken. Well done!'), findsNothing);
      final Medicine restoredM1 = await (db.select(
        db.medicines,
      )..where((t) => t.id.equals(m1))).getSingle();
      expect(restoredM1.stockCount, 10.0);

      // Missed card: Yes, I took them logs takenAt = plannedAt (08:00)
      await tester.ensureVisible(find.text('Yes, I took them'));
      await tester.tap(find.text('Yes, I took them'));
      await tester.pumpAndSettle();
      final DoseEvent confirmedMorning = await (db.select(
        db.doseEvents,
      )..where((t) => t.id.equals(morningDoseId))).getSingle();
      expect(confirmedMorning.status, 'taken');
      expect(confirmedMorning.takenAt, morning8);

      // Add another missed group and test No, skip them
      final DateTime morning9 = DateTime(2026, 11, 23, 9, 0);
      final int morningMed2 = await _insertMed(
        db,
        personId: 1,
        name: 'Atorva',
        stockCount: 10,
      );
      final int skipId = await _insertDose(
        db,
        personId: 1,
        medicineId: morningMed2,
        plannedAt: morning9,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('No, skip them'));
      await tester.tap(find.text('No, skip them'));
      await tester.pumpAndSettle();
      final DoseEvent skippedRow = await (db.select(
        db.doseEvents,
      )..where((t) => t.id.equals(skipId))).getSingle();
      expect(skippedRow.status, 'skipped');

      await _disposeTree(tester);
    },
  );

  testWidgets(
    'Heads-up notification tap opens full-screen EasyReminderScreen & TTS speaks pills',
    (WidgetTester tester) async {
      final DateTime now = DateTime(2026, 11, 23, 13, 30);
      await SettingsRepository(db).setEasyModeConfig(
        enabled: true,
        helperName: 'Priya',
        helperPhone: '+919876543210',
      );
      final int medId = await _insertMed(
        db,
        personId: 1,
        name: 'Amlodipine',
        shape: 'capsule',
      );
      await _insertDose(db, personId: 1, medicineId: medId, plannedAt: now);

      final NotificationService notifService = _StubNotificationService(db);
      // Intercept tappedPayloads without calling platform plugin.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            clockProvider.overrideWithValue(() => now),
            reducedMotionProvider.overrideWithValue(true),
            notificationServiceProvider.overrideWithValue(notifService),
            ttsGatewayProvider.overrideWithValue(fakeTts),
            externalLinksGatewayProvider.overrideWithValue(fakeLinks),
            soundServiceProvider.overrideWithValue(_NoopSoundService()),
          ],
          child: const MediRemApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      final int epoch = now.millisecondsSinceEpoch ~/ 1000;
      await notifService.handleForegroundResponse(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: 'g:1:$epoch',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Time for your afternoon pills'), findsOneWidget);
      expect(find.text('Remind me in 10 minutes'), findsOneWidget);
      await tester.tap(find.text('Read aloud'));
      await tester.pumpAndSettle();
      expect(fakeTts.spoken.length, 1);
      expect(fakeTts.spoken.first, contains('Amlodipine'));

      await tester.tap(find.text('Call Priya'));
      await tester.pumpAndSettle();
      expect(fakeLinks.lastOpened?.scheme, 'tel');
      expect(fakeLinks.lastOpened?.path, '+919876543210');

      await _disposeTree(tester);
    },
  );

  testWidgets(
    '200% text scaling on 360 dp wide phone renders Easy Home, Help, and Reminder without clipping',
    (WidgetTester tester) async {
      final DateTime now = DateTime(2026, 11, 23, 13, 30);
      await SettingsRepository(db).setEasyModeConfig(
        enabled: true,
        helperName: 'Priya',
        helperPhone: '+919876543210',
      );
      final int m1 = await _insertMed(db, personId: 1, name: 'Metformin');
      await _insertDose(db, personId: 1, medicineId: m1, plannedAt: now);

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final Widget screen in const <Widget>[
        EasyHomeScreen(),
        EasyHelpScreen(),
        EasyReminderScreen(),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              clockProvider.overrideWithValue(() => now),
              ttsGatewayProvider.overrideWithValue(fakeTts),
              externalLinksGatewayProvider.overrideWithValue(fakeLinks),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (BuildContext ctx, Widget? child) => MediaQuery(
                data: MediaQuery.of(
                  ctx,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child!,
              ),
              home: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await _disposeTree(tester);
    },
  );
}
