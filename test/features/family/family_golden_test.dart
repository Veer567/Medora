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
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/application/today_view_model.dart';

class _GoldenFamilyGateway implements FamilyGateway {
  _GoldenFamilyGateway({this.session, this.links = const <CareLink>[]});

  final AccountSession? session;
  final List<CareLink> links;

  @override
  Stream<AccountSession?> authStateChanges() =>
      Stream<AccountSession?>.value(session);

  @override
  AccountSession? get currentSession => session;

  @override
  Future<AccountSession?> signInWithGoogle() async => session;

  @override
  Future<void> signOut() async {}

  @override
  Future<DeleteAccountResult> deleteAccountAndCloudData() async =>
      const DeleteAccountResult(deleted: true);

  @override
  Stream<List<CareLink>> watchLinksForUser(String uid) =>
      Stream<List<CareLink>>.value(links);

  @override
  Future<FamilyInvite> createInvite({
    required String creatorName,
    required bool shareMedicineNames,
    String creatorPhone = '',
  }) async {
    return FamilyInvite(
      code: 'AB4X7K',
      creatorUid: 'uid-veer',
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
  }) async => links.first;

  @override
  Future<void> revokeLink(String linkId) async {}

  @override
  Future<void> setShareMedicineNames(String linkId, bool share) async {}

  @override
  Future<void> setLateThreshold(String linkId, int minutes) async {}

  @override
  Future<void> sendNudge(String linkId) async {}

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
  const CareLink linkedSample = CareLink(
    id: 'uid-asha_uid-veer',
    patientUid: 'uid-asha',
    caregiverUid: 'uid-veer',
    patientName: 'Asha',
    caregiverName: 'Veer',
    patientPhone: '+919820012345',
    shareMedicineNames: false,
    lateThresholdMinutes: 15,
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

  Future<void> pumpFamily(
    WidgetTester tester, {
    required bool dark,
    required bool linked,
  }) async {
    tester.view.physicalSize = const Size(400, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppDatabase db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final _GoldenFamilyGateway gateway = linked
        ? _GoldenFamilyGateway(
            session: const AccountSession(
              uid: 'uid-veer',
              displayName: 'Veer',
              email: 'veer@example.com',
            ),
            links: const <CareLink>[linkedSample],
          )
        : _GoldenFamilyGateway();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          familyGatewayProvider.overrideWithValue(gateway),
          reducedMotionProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: const FamilyScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('family guest light', (WidgetTester tester) async {
    await pumpFamily(tester, dark: false, linked: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/family_guest_light.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('family guest dark', (WidgetTester tester) async {
    await pumpFamily(tester, dark: true, linked: false);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/family_guest_dark.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('family linked light', (WidgetTester tester) async {
    await pumpFamily(tester, dark: false, linked: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/family_linked_light.png'),
    );
    await disposeTree(tester);
  });

  testWidgets('family linked dark', (WidgetTester tester) async {
    await pumpFamily(tester, dark: true, linked: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/family_linked_dark.png'),
    );
    await disposeTree(tester);
  });
}
