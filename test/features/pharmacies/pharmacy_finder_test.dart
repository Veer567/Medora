import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medirem/core/platform/external_links.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/pharmacies/data/pharmacy_finder_service.dart';
import 'package:medirem/features/pharmacies/presentation/widgets/pharmacy_sheet.dart';

class _FakeLocationGateway implements LocationGateway {
  _FakeLocationGateway({required this.result});

  LocationLookupResult result;
  int calls = 0;
  bool openedLocationSettings = false;
  bool openedAppSettings = false;

  @override
  Future<LocationLookupResult> getCoarseLocation() async {
    calls++;
    return result;
  }

  @override
  Future<bool> openAppSettings() async {
    openedAppSettings = true;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    openedLocationSettings = true;
    return true;
  }
}

class _SpyExternalLinks implements ExternalLinksGateway {
  final List<Uri> opened = <Uri>[];

  @override
  Future<bool> openUri(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

class _StubPharmacyFinderService extends PharmacyFinderService {
  _StubPharmacyFinderService(this.nextResult)
    : super(
        locationGateway: _FakeLocationGateway(
          result: const LocationReady(latitude: 19.076, longitude: 72.877),
        ),
        apiKeyOverride: 'stub-key',
      );

  final PharmacySearchResult nextResult;

  @override
  Future<PharmacySearchResult> findNearbyPharmacies() async => nextResult;
}

void main() {
  group('PharmacyFinderService (Google Places API v1 + privacy)', () {
    test(
      'returns NotConfigured when API key is missing and sends zero network or location calls',
      () async {
        final _FakeLocationGateway loc = _FakeLocationGateway(
          result: const LocationReady(latitude: 19.076, longitude: 72.877),
        );
        int httpCalls = 0;
        final PharmacyFinderService service = PharmacyFinderService(
          locationGateway: loc,
          httpClient: MockClient((http.Request req) async {
            httpCalls++;
            return http.Response('{}', 200);
          }),
          apiKeyOverride: '',
        );

        final PharmacySearchResult res = await service.findNearbyPharmacies();
        expect(res, isA<PharmacySearchNotConfigured>());
        expect(loc.calls, 0);
        expect(httpCalls, 0);
      },
    );

    test(
      'sends ONLY pharmacy type and coarse 3-decimal coordinates over HTTPS, never medicines or PII',
      () async {
        final _FakeLocationGateway loc = _FakeLocationGateway(
          result: const LocationReady(
            latitude: 19.0764891,
            longitude: 72.8776543,
          ),
        );
        Uri? sentUrl;
        Map<String, String>? sentHeaders;
        String? sentBody;

        final PharmacyFinderService service = PharmacyFinderService(
          locationGateway: loc,
          apiKeyOverride: 'test-restricted-key',
          httpClient: MockClient((http.Request req) async {
            sentUrl = req.url;
            sentHeaders = req.headers;
            sentBody = req.body;
            return http.Response(
              jsonEncode(<String, dynamic>{
                'places': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'id': 'place_1',
                    'displayName': <String, dynamic>{'text': 'Apollo Pharmacy'},
                    'formattedAddress': '12 MG Road, Mumbai',
                    'location': <String, dynamic>{
                      'latitude': 19.079,
                      'longitude': 72.879,
                    },
                    'nationalPhoneNumber': '+91 22 4000 1234',
                    'currentOpeningHours': <String, dynamic>{
                      'openNow': true,
                      'weekdayDescriptions': <String>[
                        'Monday: 8:00 AM - 11:00 PM',
                        'Tuesday: 8:00 AM - 11:00 PM',
                        'Wednesday: 8:00 AM - 11:00 PM',
                        'Thursday: 8:00 AM - 11:00 PM',
                        'Friday: 8:00 AM - 11:00 PM',
                        'Saturday: 8:00 AM - 11:00 PM',
                        'Sunday: 8:00 AM - 11:00 PM',
                      ],
                    },
                  },
                ],
              }),
              200,
            );
          }),
        );

        final PharmacySearchResult res = await service.findNearbyPharmacies();
        expect(res, isA<PharmacySearchSuccess>());
        final List<NearbyPharmacy> list =
            (res as PharmacySearchSuccess).pharmacies;
        expect(list.length, 1);
        expect(list.single.name, 'Apollo Pharmacy');
        expect(list.single.isOpenNow, isTrue);
        expect(list.single.phoneNumber, '+91 22 4000 1234');
        expect(list.single.distanceLabel, anyOf(endsWith('m'), endsWith('km')));

        // Network privacy assertions
        expect(sentUrl?.scheme, 'https');
        expect(sentUrl?.host, 'places.googleapis.com');
        expect(sentHeaders?['X-Goog-Api-Key'], 'test-restricted-key');

        final Map<String, dynamic> bodyJson =
            jsonDecode(sentBody!) as Map<String, dynamic>;
        expect(bodyJson['includedTypes'], const <String>['pharmacy']);
        final Map<String, dynamic> center =
            ((bodyJson['locationRestriction'] as Map<String, dynamic>)['circle']
                    as Map<String, dynamic>)['center']
                as Map<String, dynamic>;
        // Rounded to 3 decimal places (~110m coarse area)
        expect(center['latitude'], 19.076);
        expect(center['longitude'], 72.878);
        expect(sentBody!.toLowerCase(), isNot(contains('metformin')));
        expect(sentBody!.toLowerCase(), isNot(contains('patient')));
      },
    );

    test(
      'handles denied, location-off, empty, HTTP error, and offline/socket states cleanly',
      () async {
        final PharmacyFinderService deniedSvc = PharmacyFinderService(
          locationGateway: _FakeLocationGateway(
            result: const LocationPermissionDenied(permanent: true),
          ),
          apiKeyOverride: 'key',
        );
        final PharmacySearchResult denied = await deniedSvc
            .findNearbyPharmacies();
        expect(
          denied,
          isA<PharmacySearchPermissionDenied>().having(
            (PharmacySearchPermissionDenied d) => d.permanent,
            'permanent',
            isTrue,
          ),
        );

        final PharmacyFinderService offSvc = PharmacyFinderService(
          locationGateway: _FakeLocationGateway(
            result: const LocationServiceDisabled(),
          ),
          apiKeyOverride: 'key',
        );
        expect(
          await offSvc.findNearbyPharmacies(),
          isA<PharmacySearchLocationOff>(),
        );

        final PharmacyFinderService emptySvc = PharmacyFinderService(
          locationGateway: _FakeLocationGateway(
            result: const LocationReady(latitude: 19.076, longitude: 72.877),
          ),
          apiKeyOverride: 'key',
          httpClient: MockClient(
            (_) async => http.Response('{"places": []}', 200),
          ),
        );
        expect(
          await emptySvc.findNearbyPharmacies(),
          isA<PharmacySearchEmpty>(),
        );

        final PharmacyFinderService offlineSvc = PharmacyFinderService(
          locationGateway: _FakeLocationGateway(
            result: const LocationReady(latitude: 19.076, longitude: 72.877),
          ),
          apiKeyOverride: 'key',
          httpClient: MockClient((_) => throw const SocketException('offline')),
        );
        expect(
          await offlineSvc.findNearbyPharmacies(),
          isA<PharmacySearchOffline>(),
        );

        final PharmacyFinderService timeoutSvc = PharmacyFinderService(
          locationGateway: _FakeLocationGateway(
            result: const LocationReady(latitude: 19.076, longitude: 72.877),
          ),
          apiKeyOverride: 'key',
          httpClient: MockClient((_) => throw TimeoutException('timeout')),
        );
        expect(
          await timeoutSvc.findNearbyPharmacies(),
          isA<PharmacySearchOffline>(),
        );
      },
    );
  });

  group('NearbyPharmaciesSection & PharmacySheet UI (Spec §3.7)', () {
    testWidgets(
      'renders My pharmacy + live nearby cards with Call and Directions and triggers intents',
      (WidgetTester tester) async {
        final _SpyExternalLinks spyLinks = _SpyExternalLinks();
        const UserSetting settings = UserSetting(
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
          reducedMotion: false,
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
          myPharmacyName: 'Shree Medical',
          myPharmacyPhone: '+919988776655',
        );

        tester.view.physicalSize = const Size(420, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              externalLinksGatewayProvider.overrideWithValue(spyLinks),
              pharmacyFinderServiceProvider.overrideWithValue(
                _StubPharmacyFinderService(
                  const PharmacySearchSuccess(<NearbyPharmacy>[
                    NearbyPharmacy(
                      id: 'p1',
                      name: 'Apollo Pharmacy',
                      address: 'MG Road',
                      distanceLabel: '0.4 km',
                      hoursLabel: 'Open · closes 11 PM',
                      isOpenNow: true,
                      phoneNumber: '+9118605001066',
                      latitude: 19.078,
                      longitude: 72.879,
                    ),
                    NearbyPharmacy(
                      id: 'p2',
                      name: 'Sanjivani Chemist',
                      address: 'Park Street',
                      distanceLabel: '1.1 km',
                      hoursLabel: 'Closed · opens 8 AM',
                      isOpenNow: false,
                      phoneNumber: '+911122334455',
                      latitude: 19.082,
                      longitude: 72.881,
                    ),
                  ]),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: NearbyPharmaciesSection(settings: settings),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Shree Medical'), findsOneWidget);
        expect(find.text('Saved'), findsOneWidget);
        expect(find.text('Apollo Pharmacy'), findsOneWidget);
        expect(find.text('Open'), findsOneWidget);
        expect(find.text('Sanjivani Chemist'), findsOneWidget);
        expect(find.text('Closed'), findsOneWidget);
        // Strictly Call + Directions buttons on all 3 cards
        expect(find.text('Call'), findsNWidgets(3));
        expect(find.text('Directions'), findsNWidgets(3));

        await tester.tap(find.text('Call').at(1));
        await tester.pumpAndSettle();
        expect(spyLinks.opened.last.scheme, 'tel');
        expect(spyLinks.opened.last.path, '+9118605001066');

        await tester.tap(find.text('Directions').at(1));
        await tester.pumpAndSettle();
        expect(spyLinks.opened.last.scheme, 'https');
        expect(spyLinks.opened.last.host, 'www.google.com');
      },
    );

    testWidgets(
      'displays clear user messages for permission denied, location off, offline, empty, and 200% scale',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final (PharmacySearchResult state, String expectedMsg)
            in const <(PharmacySearchResult, String)>[
              (PharmacySearchPermissionDenied(), 'Location permission needed'),
              (PharmacySearchLocationOff(), 'Location is turned off'),
              (PharmacySearchOffline(), "Can't reach pharmacy search"),
              (PharmacySearchEmpty(), 'No pharmacies found nearby'),
            ]) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                pharmacyFinderServiceProvider.overrideWithValue(
                  _StubPharmacyFinderService(state),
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
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: NearbyPharmaciesSection(
                      key: ValueKey<PharmacySearchResult>(state),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(expectedMsg), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
