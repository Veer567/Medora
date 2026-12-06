import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/family/data/family_models.dart';
import 'package:medirem/features/family/data/family_repository.dart';
import 'package:medirem/features/family/presentation/family_screen.dart';
import 'package:medirem/features/settings/presentation/settings_screen.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/application/today_view_model.dart';

class _FakeFamilyGateway implements FamilyGateway {
  _FakeFamilyGateway({
    AccountSession? initialSession,
    List<CareLink> initialLinks = const <CareLink>[],
  }) : _session = initialSession,
       _links = List<CareLink>.from(initialLinks);

  AccountSession? _session;
  final List<CareLink> _links;
  final StreamController<AccountSession?> _authCtrl =
      StreamController<AccountSession?>.broadcast();
  final StreamController<List<CareLink>> _linksCtrl =
      StreamController<List<CareLink>>.broadcast();

  bool signedOutCalled = false;
  bool deleteAccountCalled = false;
  bool nudgeSent = false;
  int? updatedThreshold;
  bool? updatedShareNames;

  @override
  Stream<AccountSession?> authStateChanges() =>
      Stream<AccountSession?>.multi((MultiStreamController<AccountSession?> c) {
        c.add(_session);
        final sub = _authCtrl.stream.listen(c.add);
        c.onCancel = sub.cancel;
      });

  @override
  AccountSession? get currentSession => _session;

  @override
  Future<AccountSession?> signInWithGoogle() async {
    _session = const AccountSession(
      uid: 'uid-veer',
      displayName: 'Veer',
      email: 'veer@example.com',
    );
    _authCtrl.add(_session);
    return _session;
  }

  @override
  Future<void> signOut() async {
    signedOutCalled = true;
    _session = null;
    _authCtrl.add(null);
  }

  @override
  Future<DeleteAccountResult> deleteAccountAndCloudData() async {
    deleteAccountCalled = true;
    _links.clear();
    _session = null;
    _linksCtrl.add(const <CareLink>[]);
    _authCtrl.add(null);
    return const DeleteAccountResult(deleted: true);
  }

  @override
  Stream<List<CareLink>> watchLinksForUser(String uid) =>
      Stream<List<CareLink>>.multi((MultiStreamController<List<CareLink>> c) {
        c.add(List<CareLink>.from(_links));
        final sub = _linksCtrl.stream.listen(c.add);
        c.onCancel = sub.cancel;
      });

  @override
  Future<FamilyInvite> createInvite({
    required String creatorName,
    required bool shareMedicineNames,
    String creatorPhone = '',
  }) async {
    return FamilyInvite(
      code: 'AB4X7K',
      creatorUid: _session?.uid ?? 'uid-veer',
      creatorName: creatorName,
      shareMedicineNames: shareMedicineNames,
      expiresAt: DateTime(2026, 12, 7, 13, 30),
    );
  }

  @override
  Future<CareLink> acceptInvite({
    required String code,
    required String caregiverName,
    String caregiverPhone = '',
  }) async {
    final CareLink link = CareLink(
      id: 'uid-asha_uid-veer',
      patientUid: 'uid-asha',
      caregiverUid: _session?.uid ?? 'uid-veer',
      patientName: 'Asha',
      caregiverName: caregiverName,
    );
    _links.add(link);
    _linksCtrl.add(List<CareLink>.from(_links));
    return link;
  }

  @override
  Future<void> revokeLink(String linkId) async {
    _links.removeWhere((CareLink l) => l.id == linkId);
    _linksCtrl.add(List<CareLink>.from(_links));
  }

  @override
  Future<void> setShareMedicineNames(String linkId, bool share) async {
    updatedShareNames = share;
    for (int i = 0; i < _links.length; i++) {
      if (_links[i].id == linkId) {
        _links[i] = _links[i].copyWith(shareMedicineNames: share);
      }
    }
    _linksCtrl.add(List<CareLink>.from(_links));
  }

  @override
  Future<void> setLateThreshold(String linkId, int minutes) async {
    updatedThreshold = minutes;
    for (int i = 0; i < _links.length; i++) {
      if (_links[i].id == linkId) {
        _links[i] = _links[i].copyWith(lateThresholdMinutes: minutes);
      }
    }
    _linksCtrl.add(List<CareLink>.from(_links));
  }

  @override
  Future<void> sendNudge(String linkId) async {
    nudgeSent = true;
  }

  @override
  Future<void> syncPatientStatus({
    required String patientUid,
    required TodayView view,
    required List<DoseEvent> doses,
    required List<Medicine> medicines,
    required DateTime now,
    int dayStartMinutes = 240,
  }) async {}
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  const CareLink sampleCaregiverLink = CareLink(
    id: 'uid-asha_uid-veer',
    patientUid: 'uid-asha',
    caregiverUid: 'uid-veer',
    patientName: 'Asha',
    caregiverName: 'Veer',
    patientPhone: '+919820012345',
    shareMedicineNames: false,
    lateThresholdMinutes: 10,
    status: 'active',
    lastDoseLoggedLabel: 'Last dose logged 8:05 AM',
    overdueSlotLabel: 'Aft',
    overdueTimeLabel: '1:30 PM',
    overdueMinutes: 10,
    slots: <FamilyTraySlotStatus>[
      FamilyTraySlotStatus(
        slotKey: 'morn',
        label: 'Morn',
        state: FamilySlotState.done,
      ),
      FamilyTraySlotStatus(
        slotKey: 'aft',
        label: 'Aft',
        state: FamilySlotState.missed,
      ),
      FamilyTraySlotStatus(
        slotKey: 'eve',
        label: 'Eve',
        state: FamilySlotState.pending,
        timeLabel: '8 PM',
      ),
      FamilyTraySlotStatus(
        slotKey: 'night',
        label: 'Night',
        state: FamilySlotState.pending,
        timeLabel: '9:30',
      ),
    ],
  );

  testWidgets('guest FamilyScreen hides account actions and works offline', (
    WidgetTester tester,
  ) async {
    final _FakeFamilyGateway gateway = _FakeFamilyGateway();
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          familyGatewayProvider.overrideWithValue(gateway),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const FamilyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Family'), findsOneWidget);
    expect(find.text('On this phone, or on their own phone?'), findsOneWidget);
    expect(find.text('Sign in with Google'), findsOneWidget);
    expect(find.text('Who can see what'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
    expect(find.text('Delete account'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets(
    'signed-in caregiver sees live tray, overdue card, threshold, and sends nudge',
    (WidgetTester tester) async {
      final _FakeFamilyGateway gateway = _FakeFamilyGateway(
        initialSession: const AccountSession(
          uid: 'uid-veer',
          displayName: 'Veer',
          email: 'veer@example.com',
        ),
        initialLinks: <CareLink>[sampleCaregiverLink],
      );
      tester.view.physicalSize = const Size(400, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            familyGatewayProvider.overrideWithValue(gateway),
            reducedMotionProvider.overrideWithValue(true),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FamilyScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text("Asha's tray"), 200);
      await tester.pumpAndSettle();
      expect(find.text("Asha's tray"), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('Last dose logged 8:05 AM'), findsOneWidget);
      expect(find.text("An afternoon dose isn't logged"), findsOneWidget);
      expect(
        find.text('Due at 1:30 PM, now 10 minutes overdue.'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Send a nudge'));
      await tester.tap(find.text('Send a nudge'));
      await tester.pumpAndSettle();
      expect(gateway.nudgeSent, isTrue);

      await tester.ensureVisible(find.text('30 min'));
      await tester.tap(find.text('30 min'));
      await tester.pumpAndSettle();
      expect(gateway.updatedThreshold, 30);

      await disposeTree(tester);
    },
  );

  testWidgets('Settings Delete account requires typed DELETE confirmation', (
    WidgetTester tester,
  ) async {
    final _FakeFamilyGateway gateway = _FakeFamilyGateway(
      initialSession: const AccountSession(
        uid: 'uid-veer',
        displayName: 'Veer',
        email: 'veer@example.com',
      ),
    );
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          familyGatewayProvider.overrideWithValue(gateway),
          reducedMotionProvider.overrideWithValue(true),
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

    expect(find.text('veer@example.com'), findsOneWidget);
    expect(find.text('Signed in'), findsOneWidget);

    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();

    expect(find.text('Delete account forever'), findsOneWidget);

    // Not confirmed until exact DELETE is typed.
    await tester.enterText(find.byType(TextField).last, 'DEL');
    await tester.pump();
    await tester.tap(find.text('Delete account').last);
    await tester.pumpAndSettle();
    expect(gateway.deleteAccountCalled, isFalse);

    await tester.enterText(find.byType(TextField).last, 'DELETE');
    await tester.pump();
    await tester.tap(find.text('Delete account').last);
    await tester.pumpAndSettle();
    expect(gateway.deleteAccountCalled, isTrue);

    await disposeTree(tester);
  });

  testWidgets(
    'FamilyScreen renders cleanly at 200% text scale on 360dp phone',
    (WidgetTester tester) async {
      final _FakeFamilyGateway gateway = _FakeFamilyGateway(
        initialSession: const AccountSession(
          uid: 'uid-veer',
          displayName: 'Veer',
          email: 'veer@example.com',
        ),
        initialLinks: <CareLink>[sampleCaregiverLink],
      );
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
          child: ProviderScope(
            overrides: [
              databaseProvider.overrideWithValue(db),
              familyGatewayProvider.overrideWithValue(gateway),
              reducedMotionProvider.overrideWithValue(true),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const FamilyScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text("Asha's tray"), 200);
      await tester.pumpAndSettle();
      expect(find.text("Asha's tray"), findsOneWidget);
      expect(tester.takeException(), isNull);
      await disposeTree(tester);
    },
  );
}
