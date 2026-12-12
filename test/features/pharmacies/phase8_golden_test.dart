import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/core/theme/medirem_theme_tokens.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/medicines/presentation/widgets/medicine_info_sheet.dart';
import 'package:medirem/features/pharmacies/data/pharmacy_finder_service.dart';
import 'package:medirem/features/pharmacies/presentation/widgets/pharmacy_sheet.dart';

class _GoldenLocationGateway implements LocationGateway {
  @override
  Future<LocationLookupResult> getCoarseLocation() async =>
      const LocationReady(latitude: 19.076, longitude: 72.877);

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class _GoldenPharmacyService extends PharmacyFinderService {
  _GoldenPharmacyService()
    : super(
        locationGateway: _GoldenLocationGateway(),
        apiKeyOverride: 'golden-key',
        mapsConfiguredOverride: true,
      );

  @override
  Future<PharmacySearchResult> findNearbyPharmacies({
    int radiusMeters = PharmacyFinderService.initialRadiusMeters,
    bool forceRefresh = false,
  }) async {
    return const PharmacySearchSuccess(<NearbyPharmacy>[
      NearbyPharmacy(
        id: '1',
        name: 'Apollo Pharmacy',
        address: 'MG Road',
        distanceLabel: '~400 m',
        distanceMeters: 400,
        hoursLabel: 'Open · closes 11 PM',
        isOpenNow: true,
        phoneNumber: '+9118605001066',
        latitude: 19.078,
        longitude: 72.879,
      ),
      NearbyPharmacy(
        id: '2',
        name: 'Shree Chemist',
        address: 'Station Road',
        distanceLabel: '~1.2 km',
        distanceMeters: 1200,
        hoursLabel: 'Closed · opens 8 AM',
        isOpenNow: false,
        phoneNumber: '+919988776655',
        latitude: 19.082,
        longitude: 72.881,
      ),
    ]);
  }
}

const UserSetting _goldenSettings = UserSetting(
  id: 1,
  ownerName: 'Veer',
  onboardingCompleted: true,
  dayStartMinutes: 240,
  defaultMorningTime: '08:00',
  defaultAfternoonTime: '13:30',
  defaultEveningTime: '20:00',
  defaultNightTime: '21:30',
  graceWindowMinutes: 60,
  soundEnabled: true,
  lockScreenPrivacy: true,
  appLockEnabled: false,
  appLockDelaySeconds: 0,
  reducedMotion: true,
  backupNudgeDismissedAt: null,
  lastBackupDate: null,
  timeFormat: 'system',
  themeMode: 'system',
  simpleMode: false,
  homeTimeZoneId: 'Asia/Kolkata',
  lastKnownTimeZoneId: 'Asia/Kolkata',
  tzChangeMode: 'ask',
  repeatCount: 2,
  repeatIntervalMinutes: 10,
  reminderSound: 'chime',
  vibrateEnabled: true,
  refillAlertsEnabled: true,
  refillThresholdsDays: '[5,2]',
  refillAlertTime: '09:00',
  myPharmacyName: 'Sanjivani Medical',
  myPharmacyPhone: '+919820012345',
  easyModeEnabled: false,
  easyNotifyHelperOnMissed: true,
  easyAutoReadAloud: false,
  scanAskBeforeUpload: true,
);

void main() {
  Future<void> pumpPharmacy(WidgetTester tester, {required bool dark}) async {
    tester.view.physicalSize = const Size(400, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pharmacyFinderServiceProvider.overrideWithValue(
            _GoldenPharmacyService(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: Scaffold(
            backgroundColor: dark
                ? MediRemThemeTokens.dark.bg
                : MediRemThemeTokens.light.bg,
            body: const SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  NearbyPharmaciesSection(settings: _goldenSettings),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpMedicineGuide(
    WidgetTester tester, {
    required bool dark,
  }) async {
    tester.view.physicalSize = const Size(400, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.runAsync(() => IndianMedicineCatalog().loadAll());
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
          home: const MedicineInfoSheet(initialQuery: 'Dolo'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Golden: Nearby pharmacies (light)', (WidgetTester tester) async {
    await pumpPharmacy(tester, dark: false);
    await expectLater(
      find.byType(NearbyPharmaciesSection),
      matchesGoldenFile('goldens/pharmacy_sheet_light.png'),
    );
  });

  testWidgets('Golden: Nearby pharmacies (dark)', (WidgetTester tester) async {
    await pumpPharmacy(tester, dark: true);
    await expectLater(
      find.byType(NearbyPharmaciesSection),
      matchesGoldenFile('goldens/pharmacy_sheet_dark.png'),
    );
  });

  testWidgets('Golden: Medicine info guide (light)', (
    WidgetTester tester,
  ) async {
    await pumpMedicineGuide(tester, dark: false);
    await expectLater(
      find.byType(MedicineInfoSheet),
      matchesGoldenFile('goldens/medicine_info_light.png'),
    );
  });

  testWidgets('Golden: Medicine info guide (dark)', (
    WidgetTester tester,
  ) async {
    await pumpMedicineGuide(tester, dark: true);
    await expectLater(
      find.byType(MedicineInfoSheet),
      matchesGoldenFile('goldens/medicine_info_dark.png'),
    );
  });
}
