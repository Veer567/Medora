import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medirem/core/platform/external_links.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/pharmacies/data/pharmacy_finder_service.dart';
import 'package:medirem/features/pharmacies/presentation/nearby_pharmacies_screen.dart';
import 'package:medirem/features/pharmacies/presentation/widgets/nearby_pharmacies_map.dart';
import 'package:medirem/features/pharmacies/presentation/widgets/pharmacy_sheet.dart';
import 'package:medirem/features/today/application/today_providers.dart';
import 'package:medirem/features/today/presentation/widgets/today_header.dart';
import 'package:medirem/l10n/app_localizations.dart';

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
  _StubPharmacyFinderService(
    this.nextResult, {
    this.expandedResult,
    this.mapsConfigured = true,
  }) : super(
         locationGateway: _FakeLocationGateway(
           result: const LocationReady(latitude: 19.076, longitude: 72.877),
         ),
         apiKeyOverride: 'stub-key',
         mapsConfiguredOverride: mapsConfigured,
       );

  final PharmacySearchResult nextResult;
  final PharmacySearchResult? expandedResult;
  final bool mapsConfigured;
  int searchCalls = 0;
  final List<int> requestedRadii = <int>[];

  @override
  Future<bool> isGoogleMapsConfigured() async => mapsConfigured;

  @override
  Future<PharmacySearchResult> findNearbyPharmacies({
    int radiusMeters = PharmacyFinderService.initialRadiusMeters,
    bool forceRefresh = false,
  }) async {
    searchCalls++;
    requestedRadii.add(radiusMeters);
    if (radiusMeters >= PharmacyFinderService.expandedRadiusMeters &&
        expandedResult != null) {
      return expandedResult!;
    }
    return nextResult;
  }
}

const UserSetting _sampleSettings = UserSetting(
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
  easyModeEnabled: false,
  easyNotifyHelperOnMissed: true,
  easyAutoReadAloud: false,
  scanAskBeforeUpload: true,
);

/// Interactive fake map canvas widget used in offline widget tests.
Widget _fakeMapCanvasBuilder(
  BuildContext context,
  PharmacyMapCanvasProps props,
) {
  return Container(
    key: const ValueKey<String>('fake-google-map'),
    color: Colors.grey.shade200,
    padding: const EdgeInsets.fromLTRB(10, 52, 56, 120),
    alignment: Alignment.topLeft,
    child: Wrap(
      spacing: 4,
      runSpacing: 4,
      children: <Widget>[
        TextButton(
          onPressed: props.onMapError,
          child: const Text('TriggerMapError'),
        ),
        for (final Marker m in props.markers)
          TextButton(
            onPressed: m.onTap,
            child: Text('Marker:${m.markerId.value}'),
          ),
      ],
    ),
  );
}

void main() {
  group('PharmacyFinderService (Places Text Search New + privacy)', () {
    test(
      'returns NotConfigured when API key is missing and OSM fallback is disabled',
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
          enableOsmFallback: false,
        );

        final PharmacySearchResult res = await service.findNearbyPharmacies();
        expect(res, isA<PharmacySearchNotConfigured>());
        expect(loc.calls, 0);
        expect(httpCalls, 0);
      },
    );

    test(
      'falls back to OpenStreetMap Overpass nearest-first when API key is missing',
      () async {
        final _FakeLocationGateway loc = _FakeLocationGateway(
          result: const LocationReady(
            latitude: 19.0764891,
            longitude: 72.8776543,
          ),
        );
        late String capturedBody;
        final PharmacyFinderService service = PharmacyFinderService(
          locationGateway: loc,
          apiKeyOverride: '',
          httpClient: MockClient((http.Request req) async {
            capturedBody = Uri.decodeQueryComponent(req.body);
            expect(req.url.host, 'overpass-api.de');
            expect(capturedBody, contains('19.076,72.878'));
            expect(capturedBody, isNot(contains('19.0764891')));
            expect(capturedBody, isNot(contains('72.8776543')));
            expect(capturedBody, contains('amenity"="pharmacy'));
            expect(capturedBody, contains('shop"="chemist'));

            return http.Response(
              jsonEncode(<String, dynamic>{
                'elements': <Map<String, dynamic>>[
                  <String, dynamic>{
                    'type': 'node',
                    'id': 1,
                    'lat': 19.0885,
                    'lon': 72.87765,
                    'tags': <String, dynamic>{
                      'name': 'Farther Medical Store',
                      'amenity': 'pharmacy',
                      'addr:street': 'Station Road',
                    },
                  },
                  <String, dynamic>{
                    'type': 'way',
                    'id': 2,
                    'center': <String, dynamic>{
                      'lat': 19.0785,
                      'lon': 72.87765,
                    },
                    'tags': <String, dynamic>{
                      'name': 'Closer Jan Aushadhi',
                      'amenity': 'pharmacy',
                      'opening_hours': '24/7',
                      'phone': '+91 22 4000 5000',
                    },
                  },
                  // Duplicate same name/location should collapse once.
                  <String, dynamic>{
                    'type': 'node',
                    'id': 3,
                    'lat': 19.0785,
                    'lon': 72.87765,
                    'tags': <String, dynamic>{
                      'name': 'Closer Jan Aushadhi',
                      'addr:street': 'Main Bazaar',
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
        final PharmacySearchSuccess ok = res as PharmacySearchSuccess;
        expect(ok.source, PharmacyDataSource.openStreetMap);
        expect(ok.pharmacies.length, 2);
        expect(ok.pharmacies.first.name, 'Closer Jan Aushadhi');
        expect(ok.pharmacies.first.isOpenNow, isTrue);
        expect(ok.pharmacies.first.hoursLabel, '24/7');
        expect(ok.pharmacies.first.phoneNumber, '+91 22 4000 5000');
        expect(ok.pharmacies.first.address, 'Main Bazaar');
        expect(ok.pharmacies.last.name, 'Farther Medical Store');
        expect(
          ok.pharmacies.first.distanceMeters!,
          lessThan(ok.pharmacies.last.distanceMeters!),
        );
      },
    );

    test(
      'issues Text Search (New) with rectangle restriction, coarse coords, field mask, and zero PII',
      () async {
        final _FakeLocationGateway loc = _FakeLocationGateway(
          result: const LocationReady(
            latitude: 19.0764891,
            longitude: 72.8776543,
          ),
        );
        final List<Uri> sentUrls = <Uri>[];
        final List<Map<String, String>> sentHeaders = <Map<String, String>>[];
        final List<String> sentQueries = <String>[];
        final List<Map<String, dynamic>> sentRectangles =
            <Map<String, dynamic>>[];

        final PharmacyFinderService service = PharmacyFinderService(
          locationGateway: loc,
          apiKeyOverride: 'test-places-key',
          httpClient: MockClient((http.Request req) async {
            sentUrls.add(req.url);
            sentHeaders.add(req.headers);
            final Map<String, dynamic> body =
                jsonDecode(req.body) as Map<String, dynamic>;
            final String q = body['textQuery'] as String;
            sentQueries.add(q);
            sentRectangles.add(
              (body['locationRestriction'] as Map<String, dynamic>)['rectangle']
                  as Map<String, dynamic>,
            );
            expect(body['rankPreference'], 'DISTANCE');
            expect(req.body.toLowerCase(), isNot(contains('metformin')));
            expect(req.body.toLowerCase(), isNot(contains('patient')));

            if (q == 'pharmacy') {
              return http.Response(
                jsonEncode(<String, dynamic>{
                  'places': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'id': 'place_far',
                      'displayName': <String, dynamic>{'text': 'MedPlus Mart'},
                      'formattedAddress': 'Link Road',
                      'location': <String, dynamic>{
                        'latitude': 19.0885,
                        'longitude': 72.87765,
                      },
                      'currentOpeningHours': <String, dynamic>{'openNow': true},
                    },
                    <String, dynamic>{
                      'id': 'place_dup',
                      'displayName': <String, dynamic>{
                        'text': 'Apollo Pharmacy',
                      },
                      'location': <String, dynamic>{
                        'latitude': 19.0805,
                        'longitude': 72.87765,
                      },
                    },
                  ],
                }),
                200,
              );
            }
            if (q == 'medical store') {
              return http.Response(
                jsonEncode(<String, dynamic>{
                  'places': <Map<String, dynamic>>[
                    // Overlapping Place ID merges phone & address cleanly.
                    <String, dynamic>{
                      'id': 'place_dup',
                      'displayName': <String, dynamic>{
                        'text': 'Apollo Pharmacy',
                      },
                      'formattedAddress': '12 MG Road',
                      'nationalPhoneNumber': '+91 22 4000 1234',
                      'location': <String, dynamic>{
                        'latitude': 19.0805,
                        'longitude': 72.87765,
                      },
                    },
                    <String, dynamic>{
                      'id': 'place_nearest',
                      'displayName': <String, dynamic>{
                        'text': 'Shree Medical Store',
                      },
                      'location': <String, dynamic>{
                        'latitude': 19.0785,
                        'longitude': 72.87765,
                      },
                    },
                    // Outside 2 km radius (should be excluded from 2 km list).
                    <String, dynamic>{
                      'id': 'place_outside_2km',
                      'displayName': <String, dynamic>{'text': 'Far Chemist'},
                      'location': <String, dynamic>{
                        'latitude': 19.1050,
                        'longitude': 72.87765,
                      },
                    },
                  ],
                }),
                200,
              );
            }
            return http.Response(
              jsonEncode(<String, dynamic>{
                'places': <Map<String, dynamic>>[
                  // Missing coordinates, missing phone, missing hours -> sorted last without crashing.
                  <String, dynamic>{
                    'id': 'place_no_coords',
                    'displayName': <String, dynamic>{'text': 'Corner Chemist'},
                  },
                ],
              }),
              200,
            );
          }),
        );

        final PharmacySearchResult res = await service.findNearbyPharmacies();
        expect(res, isA<PharmacySearchSuccess>());
        final PharmacySearchSuccess success = res as PharmacySearchSuccess;

        expect(
          sentQueries,
          containsAll(<String>['medical store', 'pharmacy', 'chemist']),
        );
        for (final Uri u in sentUrls) {
          expect(u.scheme, 'https');
          expect(u.host, 'places.googleapis.com');
          expect(u.path, '/v1/places:searchText');
        }
        for (final Map<String, String> h in sentHeaders) {
          expect(h['X-Goog-Api-Key'], 'test-places-key');
          expect(h['X-Goog-FieldMask'], contains('places.id'));
          expect(h['X-Goog-FieldMask'], contains('places.location'));
        }

        // Rectangular center matches coarse 3-decimal coordinate (19.076, 72.878), never raw 19.0764891.
        final Map<String, dynamic> rect = sentRectangles.first;
        final Map<String, dynamic> low = rect['low'] as Map<String, dynamic>;
        final Map<String, dynamic> high = rect['high'] as Map<String, dynamic>;
        final double centerLat =
            ((low['latitude'] as num).toDouble() +
                (high['latitude'] as num).toDouble()) /
            2;
        final double centerLng =
            ((low['longitude'] as num).toDouble() +
                (high['longitude'] as num).toDouble()) /
            2;
        expect(centerLat, closeTo(19.076, 0.0005));
        expect(centerLng, closeTo(72.878, 0.0005));

        expect(success.radiusMeters, 2000);
        expect(success.canExpand, isTrue);
        expect(success.originLatitude, 19.076);
        expect(success.originLongitude, 72.878);

        // Deduplicated (place_dup appeared twice -> kept once with merged fields)
        // and out-of-radius (place_outside_2km) filtered out.
        final List<NearbyPharmacy> list = success.pharmacies;
        expect(list.map((NearbyPharmacy p) => p.id).toList(), <String>[
          'place_nearest',
          'place_dup',
          'place_far',
          'place_no_coords',
        ]);

        // Explicitly nearest-first Haversine ordering.
        expect(list[0].distanceMeters, lessThan(list[1].distanceMeters!));
        expect(list[1].distanceMeters, lessThan(list[2].distanceMeters!));
        expect(list[3].distanceMeters, isNull);
        expect(list[0].distanceLabel, startsWith('~'));
        expect(list[1].address, '12 MG Road');
        expect(list[1].phoneNumber, '+91 22 4000 1234');
      },
    );

    test(
      'expands search cleanly from 2 km to 5 km and reuses session cache',
      () async {
        final _FakeLocationGateway loc = _FakeLocationGateway(
          result: const LocationReady(latitude: 19.076, longitude: 72.877),
        );
        int httpCallCount = 0;
        final PharmacyFinderService service = PharmacyFinderService(
          locationGateway: loc,
          apiKeyOverride: 'key',
          httpClient: MockClient((http.Request req) async {
            httpCallCount++;
            final Map<String, dynamic> body =
                jsonDecode(req.body) as Map<String, dynamic>;
            if (body['textQuery'] == 'pharmacy') {
              return http.Response(
                jsonEncode(<String, dynamic>{
                  'places': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'id': 'far_3_5km',
                      'displayName': <String, dynamic>{'text': 'Far Pharmacy'},
                      'location': <String, dynamic>{
                        'latitude': 19.108,
                        'longitude': 72.877,
                      },
                    },
                  ],
                }),
                200,
              );
            }
            return http.Response('{"places": []}', 200);
          }),
        );

        // 2 km search filters out 3.5 km result.
        final PharmacySearchResult r2 = await service.findNearbyPharmacies(
          radiusMeters: 2000,
        );
        expect(r2, isA<PharmacySearchEmpty>());
        expect((r2 as PharmacySearchEmpty).canExpand, isTrue);
        final int callsAfter2Km = httpCallCount;
        expect(callsAfter2Km, 3);

        // Repeated 2 km call uses in-memory cache -> 0 new HTTP requests.
        await service.findNearbyPharmacies(radiusMeters: 2000);
        expect(httpCallCount, callsAfter2Km);

        // 5 km search includes 3.5 km result and sets canExpand = false.
        final PharmacySearchResult r5 = await service.findNearbyPharmacies(
          radiusMeters: 5000,
        );
        expect(r5, isA<PharmacySearchSuccess>());
        final PharmacySearchSuccess s5 = r5 as PharmacySearchSuccess;
        expect(s5.pharmacies.single.id, 'far_3_5km');
        expect(s5.radiusMeters, 5000);
        expect(s5.canExpand, isFalse);
        expect(s5.pharmacies.single.distanceLabel, '~3.6 km');
      },
    );

    test(
      'handles partial failures gracefully and returns Offline on total timeout/error',
      () async {
        // 1 query succeeds, 2 fail -> returns partial results.
        final PharmacyFinderService partialSvc = PharmacyFinderService(
          locationGateway: _FakeLocationGateway(
            result: const LocationReady(latitude: 19.076, longitude: 72.877),
          ),
          apiKeyOverride: 'key',
          httpClient: MockClient((http.Request req) async {
            final Map<String, dynamic> body =
                jsonDecode(req.body) as Map<String, dynamic>;
            if (body['textQuery'] == 'pharmacy') {
              return http.Response(
                jsonEncode(<String, dynamic>{
                  'places': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'id': 'ok_1',
                      'displayName': <String, dynamic>{'text': 'Good Chemist'},
                      'location': <String, dynamic>{
                        'latitude': 19.077,
                        'longitude': 72.877,
                      },
                    },
                  ],
                }),
                200,
              );
            }
            return http.Response('{"error":"quota"}', 500);
          }),
        );
        final PharmacySearchResult partial = await partialSvc
            .findNearbyPharmacies();
        expect(partial, isA<PharmacySearchSuccess>());
        expect((partial as PharmacySearchSuccess).pharmacies.length, 1);

        // Total timeout / SocketException -> Offline.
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

  group('NearbyPharmacies UI (List, Map, Sync, Expansion, Localization)', () {
    testWidgets(
      'List/Map switch keeps search & selected state synced with zero extra API calls',
      (WidgetTester tester) async {
        final _SpyExternalLinks spyLinks = _SpyExternalLinks();
        final _StubPharmacyFinderService stubSvc = _StubPharmacyFinderService(
          const PharmacySearchSuccess(
            <NearbyPharmacy>[
              NearbyPharmacy(
                id: 'p1',
                name: 'Apollo Pharmacy',
                address: 'MG Road',
                distanceLabel: '~250 m',
                distanceMeters: 250,
                hoursLabel: '8 AM - 11 PM',
                isOpenNow: true,
                phoneNumber: '+9118605001066',
                latitude: 19.078,
                longitude: 72.879,
              ),
              NearbyPharmacy(
                id: 'p2',
                name: 'Sanjivani Chemist',
                address: 'Park Street',
                distanceLabel: '~1.1 km',
                distanceMeters: 1100,
                hoursLabel: '',
                isOpenNow: null,
                phoneNumber: null,
                latitude: 19.082,
                longitude: 72.881,
              ),
              NearbyPharmacy(
                id: 'p3',
                name: 'Unmapped Medico',
                address: 'Lane 4',
                distanceLabel: '',
                hoursLabel: 'Closed',
                isOpenNow: false,
                phoneNumber: null,
              ),
            ],
            originLatitude: 19.076,
            originLongitude: 72.878,
          ),
        );

        tester.view.physicalSize = const Size(430, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              externalLinksGatewayProvider.overrideWithValue(spyLinks),
              pharmacyFinderServiceProvider.overrideWithValue(stubSvc),
              pharmacyMapBuilderProvider.overrideWithValue(
                _fakeMapCanvasBuilder,
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: NearbyPharmaciesSection(settings: _sampleSettings),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(stubSvc.searchCalls, 1);
        expect(find.text('Shree Medical'), findsOneWidget);
        expect(find.text('Apollo Pharmacy'), findsOneWidget);
        expect(find.text('Sanjivani Chemist'), findsOneWidget);
        expect(find.text('Hours unknown'), findsOneWidget);

        // Select card p2 in List view.
        await tester.tap(find.text('Sanjivani Chemist'));
        await tester.pumpAndSettle();

        // Switch to Map mode -> NO extra search API call executed.
        await tester.tap(find.text('Map'));
        await tester.pumpAndSettle();
        expect(stubSvc.searchCalls, 1);
        expect(
          find.byKey(const ValueKey<String>('fake-google-map')),
          findsOneWidget,
        );
        // p2 remained selected when switching to Map!
        expect(find.text('Sanjivani Chemist'), findsOneWidget);
        expect(
          find.text(
            'Some shops have no map coordinates and appear in the list only.',
          ),
          findsOneWidget,
        );

        // Tap marker for p1 -> selected card switches to Apollo Pharmacy.
        await tester.tap(find.text('Marker:pharmacy_p1'));
        await tester.pumpAndSettle();
        expect(find.text('Apollo Pharmacy'), findsOneWidget);

        // Directions on selected map card opens Google Maps externally.
        await tester.tap(find.text('Directions').last);
        await tester.pumpAndSettle();
        expect(spyLinks.opened.last.host, 'www.google.com');

        // Trigger map init failure -> graceful fallback card shown.
        await tester.tap(find.text('TriggerMapError'));
        await tester.pumpAndSettle();
        expect(find.text('Interactive map unavailable'), findsOneWidget);

        // Switch back to List -> still 1 API call total.
        await tester.tap(find.text('List').last);
        await tester.pumpAndSettle();
        expect(stubSvc.searchCalls, 1);
      },
    );

    testWidgets(
      'Empty 2 km expands cleanly to 5 km on "Show more within 5 km"',
      (WidgetTester tester) async {
        final _StubPharmacyFinderService stubSvc = _StubPharmacyFinderService(
          const PharmacySearchEmpty(radiusMeters: 2000, canExpand: true),
          expandedResult: const PharmacySearchSuccess(
            <NearbyPharmacy>[
              NearbyPharmacy(
                id: 'p5k',
                name: 'Metro Medical',
                address: 'Station Road',
                distanceLabel: '~3.2 km',
                distanceMeters: 3200,
                hoursLabel: '9 AM - 10 PM',
                isOpenNow: true,
                latitude: 19.10,
                longitude: 72.88,
              ),
            ],
            radiusMeters: 5000,
            canExpand: false,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pharmacyFinderServiceProvider.overrideWithValue(stubSvc),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: SingleChildScrollView(child: NearbyPharmaciesSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('No pharmacies found within 2 km'), findsOneWidget);
        expect(stubSvc.requestedRadii, <int>[2000]);

        await tester.tap(find.text('Show more within 5 km'));
        await tester.pumpAndSettle();

        expect(stubSvc.requestedRadii, <int>[2000, 5000]);
        expect(find.text('Metro Medical'), findsOneWidget);
      },
    );

    testWidgets(
      'Renders Hindi and Gujarati localized UI and handles error/map-unconfigured states at 200% scale',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(380, 840);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // Full-screen screen in Hindi with unconfigured Maps key fallback.
        final _StubPharmacyFinderService stubSvc = _StubPharmacyFinderService(
          const PharmacySearchSuccess(<NearbyPharmacy>[
            NearbyPharmacy(
              id: 'p1',
              name: 'Apollo Pharmacy',
              address: 'MG Road',
              distanceLabel: '~300 m',
              distanceMeters: 300,
              hoursLabel: '',
              isOpenNow: true,
              latitude: 19.077,
              longitude: 72.878,
            ),
          ]),
          mapsConfigured: false,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pharmacyFinderServiceProvider.overrideWithValue(stubSvc),
              userSettingsStreamProvider.overrideWithValue(
                const AsyncData<UserSetting?>(null),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('hi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              builder: (BuildContext ctx, Widget? child) => MediaQuery(
                data: MediaQuery.of(
                  ctx,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child!,
              ),
              home: const NearbyPharmaciesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('नज़दीकी फ़ार्मेसी'), findsOneWidget);
        expect(find.text('सूची'), findsOneWidget);
        expect(find.text('नक़्शा'), findsOneWidget);

        // Switch to Map -> shows Hindi unconfigured fallback without crashing.
        await tester.tap(find.text('नक़्शा'));
        await tester.pumpAndSettle();
        expect(find.text('इंटरैक्टिव नक़्शा उपलब्ध नहीं है'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Gujarati empty-5km + permission/offline checks.
        for (final (PharmacySearchResult state, String expectedGuj)
            in const <(PharmacySearchResult, String)>[
              (PharmacySearchNotConfigured(), 'આ બિલ્ડમાં નજીકની શોધ સેટ નથી'),
              (PharmacySearchPermissionDenied(), 'લોકેશન પરવાનગી જરૂરી છે'),
              (PharmacySearchLocationOff(), 'લોકેશન બંધ છે'),
              (PharmacySearchOffline(), 'ફાર્મસી શોધ સુધી પહોંચી શકાયું નહીં'),
              (
                PharmacySearchEmpty(radiusMeters: 5000, canExpand: false),
                '5 કિમીમાં કોઈ ફાર્મસી મળી નથી',
              ),
            ]) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey<PharmacySearchResult>(state),
              overrides: [
                pharmacyFinderServiceProvider.overrideWithValue(
                  _StubPharmacyFinderService(state),
                ),
              ],
              child: MaterialApp(
                locale: const Locale('gu'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.darkTheme,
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

          expect(find.text(expectedGuj), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Displays OSM fallback pharmacy list inside app when Places key is missing',
      (WidgetTester tester) async {
        const PharmacySearchSuccess osmResult =
            PharmacySearchSuccess(<NearbyPharmacy>[
              NearbyPharmacy(
                id: 'osm_node_1',
                name: 'City Chemist',
                address: 'MG Road',
                distanceLabel: '~300 m',
                hoursLabel: '24/7',
                distanceMeters: 300,
                isOpenNow: true,
                phoneNumber: '+91 98000 11223',
                latitude: 19.078,
                longitude: 72.877,
              ),
            ], source: PharmacyDataSource.openStreetMap);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pharmacyFinderServiceProvider.overrideWithValue(
                _StubPharmacyFinderService(osmResult, mapsConfigured: false),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              home: const Scaffold(
                body: SingleChildScrollView(child: NearbyPharmaciesSection()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('City Chemist'), findsOneWidget);
        expect(find.text('MG Road'), findsOneWidget);
        expect(
          find.text(
            'Google Places key not configured — showing free OpenStreetMap results nearby.',
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'TodayHeader Nearby Pharmacies shortcut chip triggers callback',
      (WidgetTester tester) async {
        bool tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: TodayHeader(
                dateLabel: 'Wed, 9 Dec',
                title: 'Good evening',
                subtitle: '2 pills left',
                simpleModeOn: false,
                onSettings: () {},
                onNearbyPharmacies: () => tapped = true,
                onToggleSimple: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.bySemanticsLabel('Find nearby pharmacies'));
        await tester.pump();
        expect(tapped, isTrue);
      },
    );

    testWidgets(
      'TodayHeader Nearby Pharmacies shortcut chip triggers callback',
      (WidgetTester tester) async {
        bool tapped = false;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: TodayHeader(
                dateLabel: 'Wed, 9 Dec',
                title: 'Good evening',
                subtitle: '2 pills left',
                simpleModeOn: false,
                onSettings: () {},
                onNearbyPharmacies: () => tapped = true,
                onToggleSimple: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.bySemanticsLabel('Find nearby pharmacies'));
        await tester.pump();
        expect(tapped, isTrue);
      },
    );
  });
}
