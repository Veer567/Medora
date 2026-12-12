import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

import '../../../core/constants/app_constants.dart';

final Logger _log = Logger('PharmacyFinderService');

/// Sanitized pharmacy result returned by Google Places API (New).
class NearbyPharmacy {
  const NearbyPharmacy({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceLabel,
    required this.hoursLabel,
    this.distanceMeters,
    this.isOpenNow,
    this.phoneNumber,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String address;
  final String distanceLabel;
  final String hoursLabel;
  final double? distanceMeters;
  final bool? isOpenNow;
  final String? phoneNumber;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;
}

sealed class LocationLookupResult {
  const LocationLookupResult();
}

class LocationReady extends LocationLookupResult {
  const LocationReady({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocationServiceDisabled extends LocationLookupResult {
  const LocationServiceDisabled();
}

class LocationPermissionDenied extends LocationLookupResult {
  const LocationPermissionDenied({this.permanent = false});

  final bool permanent;
}

/// Abstracts OS while-in-use location access for clean offline unit testing.
abstract class LocationGateway {
  Future<LocationLookupResult> getCoarseLocation();

  Future<bool> openLocationSettings();

  Future<bool> openAppSettings();
}

class GeolocatorLocationGateway implements LocationGateway {
  const GeolocatorLocationGateway();

  @override
  Future<LocationLookupResult> getCoarseLocation() async {
    if (PharmacyFinderService._isFlutterTest()) {
      return const LocationPermissionDenied();
    }
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationServiceDisabled();
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationPermissionDenied();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationPermissionDenied(permanent: true);
      }

      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationReady(latitude: pos.latitude, longitude: pos.longitude);
    } catch (_) {
      return const LocationPermissionDenied();
    }
  }

  @override
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }
}

sealed class PharmacySearchResult {
  const PharmacySearchResult();
}

class PharmacySearchNotConfigured extends PharmacySearchResult {
  const PharmacySearchNotConfigured();
}

class PharmacySearchPermissionDenied extends PharmacySearchResult {
  const PharmacySearchPermissionDenied({this.permanent = false});

  final bool permanent;
}

class PharmacySearchLocationOff extends PharmacySearchResult {
  const PharmacySearchLocationOff();
}

class PharmacySearchOffline extends PharmacySearchResult {
  const PharmacySearchOffline();
}

enum PharmacyDataSource { googlePlaces, openStreetMap }

class PharmacySearchEmpty extends PharmacySearchResult {
  const PharmacySearchEmpty({
    this.radiusMeters = PharmacyFinderService.initialRadiusMeters,
    this.canExpand = true,
    this.originLatitude,
    this.originLongitude,
    this.source = PharmacyDataSource.googlePlaces,
  });

  final int radiusMeters;
  final bool canExpand;
  final double? originLatitude;
  final double? originLongitude;
  final PharmacyDataSource source;
}

class PharmacySearchSuccess extends PharmacySearchResult {
  const PharmacySearchSuccess(
    this.pharmacies, {
    this.radiusMeters = PharmacyFinderService.initialRadiusMeters,
    this.canExpand = true,
    this.originLatitude,
    this.originLongitude,
    this.source = PharmacyDataSource.googlePlaces,
  });

  final List<NearbyPharmacy> pharmacies;
  final int radiusMeters;
  final bool canExpand;
  final double? originLatitude;
  final double? originLongitude;
  final PharmacyDataSource source;
}

class _CachedSearch {
  const _CachedSearch({required this.result, required this.cachedAt});

  final PharmacySearchResult result;
  final DateTime cachedAt;
}

/// Google Places API (New v1) pharmacy discovery service (Spec §3.7 + Discovery 2.0).
///
/// Uses `places:searchText` with curated local terms (`medical store`,
/// `pharmacy`, `chemist`), strict rectangular `locationRestriction`, Place ID
/// deduplication, and explicit Haversine nearest-first sorting.
///
/// Privacy guarantee:
/// - Requests coarse while-in-use location only when invoked by user action.
/// - Rounds coordinates to 3 decimals (~110 m) before transmitting to Google.
/// - Retains exact coarse/available coordinates in memory only for local distance
///   math; never persists location to disk.
/// - Sends ZERO medicine names, prescriptions, or personal identifiers.
class PharmacyFinderService {
  PharmacyFinderService({
    required LocationGateway locationGateway,
    http.Client? httpClient,
    String? apiKeyOverride,
    String? androidCertSha1Override,
    bool? mapsConfiguredOverride,
    bool enableOsmFallback = true,
    DateTime Function()? clock,
  }) : _locationGateway = locationGateway,
       _httpClient = httpClient ?? http.Client(),
       _apiKeyOverride = apiKeyOverride,
       _apiKey = apiKeyOverride ?? AppConstants.googlePlacesApiKey,
       _androidCertSha1Override = androidCertSha1Override,
       _androidCertSha1 = androidCertSha1Override ?? _buildAndroidCertSha1,
       _mapsConfiguredOverride = mapsConfiguredOverride,
       _enableOsmFallback = enableOsmFallback,
       _clock = clock ?? DateTime.now;

  static const int initialRadiusMeters = 2000;
  static const int expandedRadiusMeters = 5000;
  static const int minResultsBeforeExpandPrompt = 3;
  static const Duration _cacheTtl = Duration(minutes: 5);
  static const List<String> searchQueries = <String>[
    'medical store',
    'pharmacy',
    'chemist',
  ];

  static const String _buildAndroidCertSha1 = String.fromEnvironment(
    'ANDROID_CERT_SHA1',
  );
  static const MethodChannel _platformChannel = MethodChannel(
    'com.vir.medirem/platform_info',
  );
  static final Uri _searchTextEndpoint = Uri.https(
    'places.googleapis.com',
    '/v1/places:searchText',
  );
  static final List<Uri> _overpassEndpoints = <Uri>[
    Uri.https('overpass-api.de', '/api/interpreter'),
    Uri.https('overpass.kumi.systems', '/api/interpreter'),
  ];

  final LocationGateway _locationGateway;
  final http.Client _httpClient;
  final String? _apiKeyOverride;
  String _apiKey;
  final String? _androidCertSha1Override;
  String _androidCertSha1;
  bool _platformConfigResolved = false;
  final bool? _mapsConfiguredOverride;
  final bool _enableOsmFallback;
  final DateTime Function() _clock;
  final Map<String, _CachedSearch> _sessionCache = <String, _CachedSearch>{};

  bool get isPlacesApiConfigured => _apiKey.trim().isNotEmpty;

  Future<void> _ensurePlatformConfig() async {
    if (_platformConfigResolved) return;
    _platformConfigResolved = true;
    if (kIsWeb ||
        _isFlutterTest() ||
        defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    if (_apiKeyOverride != null && _androidCertSha1Override != null) {
      return;
    }
    try {
      final Map<Object?, Object?>? raw = await _platformChannel
          .invokeMapMethod<Object?, Object?>('getPlacesApiConfig')
          .timeout(const Duration(seconds: 2));
      if (raw == null) return;
      if (_apiKeyOverride == null && _apiKey.trim().isEmpty) {
        final String manifestKey = (raw['apiKey'] as String? ?? '').trim();
        if (manifestKey.isNotEmpty) {
          _apiKey = manifestKey;
        }
      }
      if (_androidCertSha1Override == null && _androidCertSha1.trim().isEmpty) {
        final String sha1 = (raw['certSha1'] as String? ?? '').trim();
        if (sha1.isNotEmpty) {
          _androidCertSha1 = sha1;
        }
      }
    } catch (_) {
      // Missing plugin or non-Android test host falls back cleanly.
    }
  }

  static bool _isFlutterTest() {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  Future<bool> isGoogleMapsConfigured() async {
    if (_mapsConfiguredOverride != null) {
      return _mapsConfiguredOverride;
    }
    if (kIsWeb || _isFlutterTest()) return false;
    try {
      final bool? configured = await _platformChannel
          .invokeMethod<bool>('isGoogleMapsConfigured')
          .timeout(const Duration(seconds: 2));
      return configured ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openLocationSettings() =>
      _locationGateway.openLocationSettings();

  Future<bool> openAppSettings() => _locationGateway.openAppSettings();

  void clearSessionCache() => _sessionCache.clear();

  /// Computes a rectangular geographic bounding box centered on [coarseLat],
  /// [coarseLng] covering [radiusMeters] in all cardinal directions.
  static Map<String, dynamic> buildRectangleBounds({
    required double coarseLat,
    required double coarseLng,
    required int radiusMeters,
  }) {
    const double metersPerDegreeLat = 111320.0;
    final double latDelta = radiusMeters / metersPerDegreeLat;
    final double cosLat = math.max(0.01, math.cos(coarseLat * math.pi / 180.0));
    final double lngDelta = radiusMeters / (metersPerDegreeLat * cosLat);

    final double lowLat = (coarseLat - latDelta).clamp(-90.0, 90.0);
    final double highLat = (coarseLat + latDelta).clamp(-90.0, 90.0);
    final double lowLng = (coarseLng - lngDelta).clamp(-180.0, 180.0);
    final double highLng = (coarseLng + lngDelta).clamp(-180.0, 180.0);

    return <String, dynamic>{
      'low': <String, double>{'latitude': lowLat, 'longitude': lowLng},
      'high': <String, double>{'latitude': highLat, 'longitude': highLng},
    };
  }

  /// Rounds coordinate to 3 decimal places (~110 m) for network privacy.
  static double roundCoarseCoordinate(double coord) =>
      (coord * 1000).roundToDouble() / 1000.0;

  Future<PharmacySearchResult> findNearbyPharmacies({
    int radiusMeters = initialRadiusMeters,
    bool forceRefresh = false,
  }) async {
    await _ensurePlatformConfig();
    final bool usePlacesApi = isPlacesApiConfigured;
    if (!usePlacesApi && !_enableOsmFallback) {
      return const PharmacySearchNotConfigured();
    }

    final int boundedRadius = radiusMeters.clamp(500, expandedRadiusMeters);
    final LocationLookupResult loc = await _locationGateway.getCoarseLocation();
    switch (loc) {
      case LocationServiceDisabled():
        return const PharmacySearchLocationOff();
      case LocationPermissionDenied(:final bool permanent):
        return PharmacySearchPermissionDenied(permanent: permanent);
      case LocationReady(:final double latitude, :final double longitude):
        if (!latitude.isFinite ||
            !longitude.isFinite ||
            latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180) {
          return const PharmacySearchLocationOff();
        }
        // Only coarse 3-decimal coordinates (~110 m) leave the device.
        final double coarseLat = roundCoarseCoordinate(latitude);
        final double coarseLng = roundCoarseCoordinate(longitude);
        final String sourceKey = usePlacesApi ? 'places' : 'osm';
        final String cacheKey =
            '${sourceKey}_${coarseLat.toStringAsFixed(3)}_${coarseLng.toStringAsFixed(3)}_$boundedRadius';
        final DateTime now = _clock();
        if (!forceRefresh) {
          final _CachedSearch? cached = _sessionCache[cacheKey];
          if (cached != null && now.difference(cached.cachedAt) <= _cacheTtl) {
            return cached.result;
          }
        }

        final PharmacySearchResult fresh = usePlacesApi
            ? await _queryPlacesText(
                userLat: latitude,
                userLng: longitude,
                coarseLat: coarseLat,
                coarseLng: coarseLng,
                radiusMeters: boundedRadius,
              )
            : await _queryOverpass(
                userLat: latitude,
                userLng: longitude,
                coarseLat: coarseLat,
                coarseLng: coarseLng,
                radiusMeters: boundedRadius,
              );
        if (fresh is PharmacySearchSuccess || fresh is PharmacySearchEmpty) {
          _sessionCache[cacheKey] = _CachedSearch(result: fresh, cachedAt: now);
        }
        return fresh;
    }
  }

  Future<PharmacySearchResult> _queryPlacesText({
    required double userLat,
    required double userLng,
    required double coarseLat,
    required double coarseLng,
    required int radiusMeters,
  }) async {
    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      'X-Goog-Api-Key': _apiKey.trim(),
      'X-Goog-FieldMask':
          'places.id,places.displayName,places.formattedAddress,places.location,places.nationalPhoneNumber,places.internationalPhoneNumber,places.currentOpeningHours.openNow,places.currentOpeningHours.weekdayDescriptions',
    };
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      headers['X-Android-Package'] = AppConstants.applicationId;
      if (_androidCertSha1.trim().isNotEmpty) {
        headers['X-Android-Cert'] = _androidCertSha1.trim();
      }
    } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      headers['X-Ios-Bundle-Identifier'] = AppConstants.applicationId;
    }

    final Map<String, dynamic> rectangle = buildRectangleBounds(
      coarseLat: coarseLat,
      coarseLng: coarseLng,
      radiusMeters: radiusMeters,
    );

    final List<({bool ok, List<Map<String, dynamic>> places})> queryOutcomes =
        await Future.wait(
          searchQueries.map((String query) async {
            try {
              final Map<String, dynamic> payload = <String, dynamic>{
                'textQuery': query,
                'pageSize': 15,
                'rankPreference': 'DISTANCE',
                'locationRestriction': <String, dynamic>{
                  'rectangle': rectangle,
                },
              };

              final http.Response response = await _httpClient
                  .post(
                    _searchTextEndpoint,
                    headers: headers,
                    body: jsonEncode(payload),
                  )
                  .timeout(const Duration(seconds: 12));

              if (response.statusCode != 200) {
                _log.warning(
                  'Places Text Search returned HTTP ${response.statusCode}',
                );
                return (ok: false, places: const <Map<String, dynamic>>[]);
              }

              final dynamic decoded = jsonDecode(response.body);
              if (decoded is! Map<String, dynamic>) {
                return (ok: false, places: const <Map<String, dynamic>>[]);
              }

              final dynamic rawPlaces = decoded['places'];
              if (rawPlaces is! List) {
                return (ok: true, places: const <Map<String, dynamic>>[]);
              }

              final List<Map<String, dynamic>> typed = rawPlaces
                  .whereType<Map<String, dynamic>>()
                  .toList(growable: false);
              return (ok: true, places: typed);
            } on TimeoutException {
              return (ok: false, places: const <Map<String, dynamic>>[]);
            } on SocketException {
              return (ok: false, places: const <Map<String, dynamic>>[]);
            } on http.ClientException {
              return (ok: false, places: const <Map<String, dynamic>>[]);
            } on FormatException {
              return (ok: false, places: const <Map<String, dynamic>>[]);
            } catch (_) {
              return (ok: false, places: const <Map<String, dynamic>>[]);
            }
          }),
        );

    final bool anySucceeded = queryOutcomes.any((r) => r.ok);
    if (!anySucceeded) {
      return const PharmacySearchOffline();
    }

    // Deduplicate across queries by Google Place ID (or normalized fallback key).
    final Map<String, NearbyPharmacy> byId = <String, NearbyPharmacy>{};
    for (final outcome in queryOutcomes) {
      for (final Map<String, dynamic> item in outcome.places) {
        final NearbyPharmacy? parsed = _parsePlace(
          item,
          originLat: userLat,
          originLng: userLng,
        );
        if (parsed == null) continue;

        // Filter places with coordinates strictly within the requested radius
        // (+5% tolerance) so diagonal corners of the bounding rectangle don't
        // leak distant shops into the 2 km results.
        if (parsed.distanceMeters != null &&
            parsed.distanceMeters! > radiusMeters * 1.05) {
          continue;
        }

        final NearbyPharmacy? existing = byId[parsed.id];
        if (existing == null) {
          byId[parsed.id] = parsed;
        } else {
          byId[parsed.id] = _mergeDuplicate(existing, parsed);
        }
      }
    }

    final bool canExpand = radiusMeters < expandedRadiusMeters;
    if (byId.isEmpty) {
      return PharmacySearchEmpty(
        radiusMeters: radiusMeters,
        canExpand: canExpand,
        originLatitude: coarseLat,
        originLongitude: coarseLng,
      );
    }

    // Explicitly sort nearest-first using calculated Haversine distance;
    // results with missing coordinates appear last.
    final List<NearbyPharmacy> sorted = _sortNearestFirst(byId.values);

    return PharmacySearchSuccess(
      sorted,
      radiusMeters: radiusMeters,
      canExpand: canExpand,
      originLatitude: coarseLat,
      originLongitude: coarseLng,
      source: PharmacyDataSource.googlePlaces,
    );
  }

  /// Queries OpenStreetMap Overpass API using coarse rounded coordinates when
  /// Google Places API key is not configured so users still see real nearby
  /// medical stores and pharmacies inside the app.
  Future<PharmacySearchResult> _queryOverpass({
    required double userLat,
    required double userLng,
    required double coarseLat,
    required double coarseLng,
    required int radiusMeters,
  }) async {
    final String latStr = coarseLat.toStringAsFixed(3);
    final String lngStr = coarseLng.toStringAsFixed(3);
    final String overpassQl =
        '[out:json][timeout:10];('
        'node["amenity"="pharmacy"](around:$radiusMeters,$latStr,$lngStr);'
        'way["amenity"="pharmacy"](around:$radiusMeters,$latStr,$lngStr);'
        'node["shop"="chemist"](around:$radiusMeters,$latStr,$lngStr);'
        'way["shop"="chemist"](around:$radiusMeters,$latStr,$lngStr);'
        'node["healthcare"="pharmacy"](around:$radiusMeters,$latStr,$lngStr);'
        'way["healthcare"="pharmacy"](around:$radiusMeters,$latStr,$lngStr);'
        ');out center tags 60;';

    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/x-www-form-urlencoded; charset=utf-8',
      'User-Agent': 'MedoraApp/1.0 (nearby-pharmacy-discovery)',
    };
    final String body = 'data=${Uri.encodeQueryComponent(overpassQl)}';

    List<dynamic>? elements;
    for (final Uri endpoint in _overpassEndpoints) {
      try {
        final http.Response response = await _httpClient
            .post(endpoint, headers: headers, body: body)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode != 200) {
          _log.warning('Overpass returned HTTP ${response.statusCode}');
          continue;
        }
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is! Map<String, dynamic>) continue;
        final dynamic rawElements = decoded['elements'];
        if (rawElements is List) {
          elements = rawElements;
          break;
        }
      } on TimeoutException {
        continue;
      } on SocketException {
        continue;
      } on http.ClientException {
        continue;
      } on FormatException {
        continue;
      } catch (_) {
        continue;
      }
    }

    if (elements == null) {
      return const PharmacySearchOffline();
    }

    final Map<String, NearbyPharmacy> byKey = <String, NearbyPharmacy>{};
    for (final Map<String, dynamic> el
        in elements.whereType<Map<String, dynamic>>()) {
      final NearbyPharmacy? parsed = _parseOverpassElement(
        el,
        originLat: userLat,
        originLng: userLng,
      );
      if (parsed == null) continue;
      if (parsed.distanceMeters != null &&
          parsed.distanceMeters! > radiusMeters * 1.05) {
        continue;
      }
      final String dedupeKey =
          '${parsed.name.toLowerCase()}_${parsed.latitude?.toStringAsFixed(4) ?? 'x'}_${parsed.longitude?.toStringAsFixed(4) ?? 'x'}';
      final NearbyPharmacy? existing = byKey[dedupeKey];
      if (existing == null) {
        byKey[dedupeKey] = parsed;
      } else {
        byKey[dedupeKey] = _mergeDuplicate(existing, parsed);
      }
    }

    final bool canExpand = radiusMeters < expandedRadiusMeters;
    if (byKey.isEmpty) {
      return PharmacySearchEmpty(
        radiusMeters: radiusMeters,
        canExpand: canExpand,
        originLatitude: coarseLat,
        originLongitude: coarseLng,
        source: PharmacyDataSource.openStreetMap,
      );
    }

    return PharmacySearchSuccess(
      _sortNearestFirst(byKey.values),
      radiusMeters: radiusMeters,
      canExpand: canExpand,
      originLatitude: coarseLat,
      originLongitude: coarseLng,
      source: PharmacyDataSource.openStreetMap,
    );
  }

  static List<NearbyPharmacy> _sortNearestFirst(
    Iterable<NearbyPharmacy> entries,
  ) {
    final List<NearbyPharmacy> sorted = entries.toList()
      ..sort((NearbyPharmacy a, NearbyPharmacy b) {
        final double? da = a.distanceMeters;
        final double? db = b.distanceMeters;
        if (da == null && db == null) {
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        }
        if (da == null) return 1;
        if (db == null) return -1;
        final int cmp = da.compareTo(db);
        if (cmp != 0) return cmp;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return sorted;
  }

  NearbyPharmacy? _parseOverpassElement(
    Map<String, dynamic> element, {
    required double originLat,
    required double originLng,
  }) {
    final dynamic rawTags = element['tags'];
    if (rawTags is! Map<String, dynamic>) return null;

    final String rawName =
        (rawTags['name'] as String?) ??
        (rawTags['brand'] as String?) ??
        (rawTags['operator'] as String?) ??
        '';
    final String name = _cleanText(rawName, maxLen: 70);
    if (name.isEmpty) return null;

    double? lat;
    double? lng;
    num? rLat = element['lat'] as num?;
    num? rLng = element['lon'] as num?;
    if (rLat == null || rLng == null) {
      final dynamic center = element['center'];
      if (center is Map<String, dynamic>) {
        rLat = center['lat'] as num?;
        rLng = center['lon'] as num?;
      }
    }
    if (rLat != null && rLng != null) {
      final double dLat = rLat.toDouble();
      final double dLng = rLng.toDouble();
      if (dLat.isFinite &&
          dLng.isFinite &&
          dLat >= -90 &&
          dLat <= 90 &&
          dLng >= -180 &&
          dLng <= 180) {
        lat = dLat;
        lng = dLng;
      }
    }

    final String typePart = _cleanText(
      element['type']?.toString() ?? 'node',
      maxLen: 16,
    );
    final String idPart = _cleanText(
      element['id']?.toString() ?? '',
      maxLen: 32,
    );
    final String id = idPart.isNotEmpty
        ? 'osm_${typePart}_$idPart'
        : 'osm_${name.toLowerCase()}';

    final List<String> addrParts = <String>[
      _cleanText(rawTags['addr:housename'] as String? ?? '', maxLen: 40),
      _cleanText(rawTags['addr:housenumber'] as String? ?? '', maxLen: 20),
      _cleanText(rawTags['addr:street'] as String? ?? '', maxLen: 50),
      _cleanText(
        (rawTags['addr:suburb'] as String?) ??
            (rawTags['addr:neighbourhood'] as String?) ??
            '',
        maxLen: 40,
      ),
      _cleanText(
        (rawTags['addr:city'] as String?) ??
            (rawTags['addr:town'] as String?) ??
            '',
        maxLen: 40,
      ),
    ].where((String p) => p.isNotEmpty).toList();
    final String address = _cleanText(addrParts.join(', '), maxLen: 120);

    final double? distanceMeters = (lat != null && lng != null)
        ? haversineMeters(originLat, originLng, lat, lng)
        : null;
    final String distanceLabel = distanceMeters != null
        ? formatApproximateDistance(distanceMeters)
        : '';

    final String rawHours = _cleanText(
      rawTags['opening_hours'] as String? ?? '',
      maxLen: 60,
    );
    final bool? openNow = rawHours.toLowerCase() == '24/7' ? true : null;

    final String rawPhone =
        (rawTags['phone'] as String?) ??
        (rawTags['contact:phone'] as String?) ??
        (rawTags['mobile'] as String?) ??
        (rawTags['contact:mobile'] as String?) ??
        '';
    final String cleanedPhone = rawPhone
        .replaceAll(RegExp(r'[^0-9+ ]'), '')
        .trim();

    return NearbyPharmacy(
      id: id,
      name: name,
      address: address,
      distanceLabel: distanceLabel,
      distanceMeters: distanceMeters,
      hoursLabel: rawHours,
      isOpenNow: openNow,
      phoneNumber: cleanedPhone.isEmpty ? null : cleanedPhone,
      latitude: lat,
      longitude: lng,
    );
  }

  static NearbyPharmacy _mergeDuplicate(NearbyPharmacy a, NearbyPharmacy b) {
    final bool useBDist = a.distanceMeters == null && b.distanceMeters != null;
    return NearbyPharmacy(
      id: a.id,
      name: a.name,
      address: a.address.isNotEmpty ? a.address : b.address,
      distanceLabel: useBDist ? b.distanceLabel : a.distanceLabel,
      distanceMeters: useBDist ? b.distanceMeters : a.distanceMeters,
      hoursLabel: a.hoursLabel.isNotEmpty ? a.hoursLabel : b.hoursLabel,
      isOpenNow: a.isOpenNow ?? b.isOpenNow,
      phoneNumber: a.phoneNumber ?? b.phoneNumber,
      latitude: a.latitude ?? b.latitude,
      longitude: a.longitude ?? b.longitude,
    );
  }

  NearbyPharmacy? _parsePlace(
    Map<String, dynamic> place, {
    required double originLat,
    required double originLng,
  }) {
    final dynamic displayMap = place['displayName'];
    final String rawName = displayMap is Map<String, dynamic>
        ? (displayMap['text'] as String? ?? '')
        : '';
    final String name = _cleanText(rawName, maxLen: 70);
    if (name.isEmpty) return null;

    final String address = _cleanText(
      place['formattedAddress'] as String? ?? '',
      maxLen: 120,
    );

    double? lat;
    double? lng;
    final dynamic locMap = place['location'];
    if (locMap is Map<String, dynamic>) {
      final num? rLat = locMap['latitude'] as num?;
      final num? rLng = locMap['longitude'] as num?;
      if (rLat != null && rLng != null) {
        final double dLat = rLat.toDouble();
        final double dLng = rLng.toDouble();
        if (dLat.isFinite &&
            dLng.isFinite &&
            dLat >= -90 &&
            dLat <= 90 &&
            dLng >= -180 &&
            dLng <= 180) {
          lat = dLat;
          lng = dLng;
        }
      }
    }

    final String rawPlaceId = _cleanText(
      place['id'] as String? ?? '',
      maxLen: 100,
    );
    final String dedupeId = rawPlaceId.isNotEmpty
        ? rawPlaceId
        : '${name.toLowerCase()}_${lat?.toStringAsFixed(4) ?? 'x'}_${lng?.toStringAsFixed(4) ?? 'x'}';

    final double? distanceMeters = (lat != null && lng != null)
        ? haversineMeters(originLat, originLng, lat, lng)
        : null;
    final String distanceLabel = distanceMeters != null
        ? formatApproximateDistance(distanceMeters)
        : '';

    bool? openNow;
    String hoursLabel = '';
    final dynamic hoursMap = place['currentOpeningHours'];
    if (hoursMap is Map<String, dynamic>) {
      final dynamic rawOpen = hoursMap['openNow'];
      if (rawOpen is bool) {
        openNow = rawOpen;
      }
      final dynamic descList = hoursMap['weekdayDescriptions'];
      if (descList is List && descList.isNotEmpty) {
        final int wdIndex = (_clock().weekday - 1).clamp(
          0,
          descList.length - 1,
        );
        final String dayLine = _cleanText(
          descList[wdIndex].toString(),
          maxLen: 60,
        );
        if (dayLine.isNotEmpty) {
          hoursLabel = dayLine;
        }
      }
    }

    final String rawPhone =
        (place['internationalPhoneNumber'] as String?) ??
        (place['nationalPhoneNumber'] as String?) ??
        '';
    final String cleanedPhone = rawPhone
        .replaceAll(RegExp(r'[^0-9+ ]'), '')
        .trim();

    return NearbyPharmacy(
      id: dedupeId,
      name: name,
      address: address,
      distanceLabel: distanceLabel,
      distanceMeters: distanceMeters,
      hoursLabel: hoursLabel,
      isOpenNow: openNow,
      phoneNumber: cleanedPhone.isEmpty ? null : cleanedPhone,
      latitude: lat,
      longitude: lng,
    );
  }

  static String _cleanText(String raw, {required int maxLen}) {
    final String stripped = raw
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (stripped.length <= maxLen) return stripped;
    return stripped.substring(0, maxLen).trim();
  }

  static double haversineMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const double r = 6371000.0;
    final double dLat = (lat2 - lat1) * math.pi / 180.0;
    final double dLng = (lng2 - lng1) * math.pi / 180.0;
    final double a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  /// Formats an explicitly approximate distance label (`~250 m`, `~1.4 km`).
  static String formatApproximateDistance(double meters) {
    if (meters < 1000) {
      final int rounded = ((meters / 50).round() * 50).clamp(50, 950);
      return '~$rounded m';
    }
    return '~${(meters / 1000).toStringAsFixed(1)} km';
  }
}

final locationGatewayProvider = Provider<LocationGateway>((Ref ref) {
  return const GeolocatorLocationGateway();
});

final pharmacyHttpClientProvider = Provider<http.Client>((Ref ref) {
  final http.Client client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final pharmacyFinderServiceProvider = Provider<PharmacyFinderService>((
  Ref ref,
) {
  return PharmacyFinderService(
    locationGateway: ref.watch(locationGatewayProvider),
    httpClient: ref.watch(pharmacyHttpClientProvider),
  );
});
