import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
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
  final bool? isOpenNow;
  final String? phoneNumber;
  final double? latitude;
  final double? longitude;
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

class PharmacySearchEmpty extends PharmacySearchResult {
  const PharmacySearchEmpty();
}

class PharmacySearchSuccess extends PharmacySearchResult {
  const PharmacySearchSuccess(this.pharmacies);

  final List<NearbyPharmacy> pharmacies;
}

/// Google Places API (New v1) pharmacy search client (Spec §3.7, Phase 8).
///
/// Privacy guarantee:
/// - Requests coarse while-in-use location only when invoked by user action.
/// - Rounds coordinates to 3 decimals (~110 m) before sending.
/// - Sends ONLY `includedTypes: ['pharmacy']` and coarse center/radius — NEVER
///   any medicine name, prescription, or person name.
class PharmacyFinderService {
  PharmacyFinderService({
    required LocationGateway locationGateway,
    http.Client? httpClient,
    String? apiKeyOverride,
    String? androidCertSha1Override,
  }) : _locationGateway = locationGateway,
       _httpClient = httpClient ?? http.Client(),
       _apiKey = apiKeyOverride ?? AppConstants.googlePlacesApiKey,
       _androidCertSha1 = androidCertSha1Override ?? _buildAndroidCertSha1;

  static const String _buildAndroidCertSha1 = String.fromEnvironment(
    'ANDROID_CERT_SHA1',
  );
  static final Uri _searchNearbyEndpoint = Uri.https(
    'places.googleapis.com',
    '/v1/places:searchNearby',
  );

  final LocationGateway _locationGateway;
  final http.Client _httpClient;
  final String _apiKey;
  final String _androidCertSha1;

  Future<bool> openLocationSettings() =>
      _locationGateway.openLocationSettings();

  Future<bool> openAppSettings() => _locationGateway.openAppSettings();

  Future<PharmacySearchResult> findNearbyPharmacies() async {
    if (_apiKey.trim().isEmpty) {
      return const PharmacySearchNotConfigured();
    }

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
        // Round to 3 decimals (~110m coarse area) so precise GPS never leaves.
        final double coarseLat = (latitude * 1000).roundToDouble() / 1000.0;
        final double coarseLng = (longitude * 1000).roundToDouble() / 1000.0;
        return _queryPlaces(coarseLat, coarseLng);
    }
  }

  Future<PharmacySearchResult> _queryPlaces(
    double coarseLat,
    double coarseLng,
  ) async {
    try {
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

      final Map<String, dynamic> payload = <String, dynamic>{
        'includedTypes': const <String>['pharmacy'],
        'maxResultCount': 10,
        'rankPreference': 'DISTANCE',
        'locationRestriction': <String, dynamic>{
          'circle': <String, dynamic>{
            'center': <String, double>{
              'latitude': coarseLat,
              'longitude': coarseLng,
            },
            'radius': 5000.0,
          },
        },
      };

      final http.Response response = await _httpClient
          .post(
            _searchNearbyEndpoint,
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        _log.warning('Places API returned HTTP ${response.statusCode}');
        return const PharmacySearchOffline();
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const PharmacySearchOffline();
      }

      final dynamic rawPlaces = decoded['places'];
      if (rawPlaces is! List || rawPlaces.isEmpty) {
        return const PharmacySearchEmpty();
      }

      final List<NearbyPharmacy> parsed = <NearbyPharmacy>[];
      for (final dynamic item in rawPlaces.take(15)) {
        if (item is! Map<String, dynamic>) continue;
        final NearbyPharmacy? ph = _parsePlace(
          item,
          originLat: coarseLat,
          originLng: coarseLng,
        );
        if (ph != null) parsed.add(ph);
      }
      if (parsed.isEmpty) {
        return const PharmacySearchEmpty();
      }
      return PharmacySearchSuccess(parsed);
    } on TimeoutException {
      return const PharmacySearchOffline();
    } on SocketException {
      return const PharmacySearchOffline();
    } on http.ClientException {
      return const PharmacySearchOffline();
    } on FormatException {
      return const PharmacySearchOffline();
    } catch (_) {
      return const PharmacySearchOffline();
    }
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

    final String id = _cleanText(place['id'] as String? ?? name, maxLen: 80);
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
        if (dLat >= -90 && dLat <= 90 && dLng >= -180 && dLng <= 180) {
          lat = dLat;
          lng = dLng;
        }
      }
    }

    final String distanceLabel = (lat != null && lng != null)
        ? _formatDistanceMeters(
            _haversineMeters(originLat, originLng, lat, lng),
          )
        : 'Nearby';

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
        final int wdIndex = (DateTime.now().weekday - 1).clamp(
          0,
          descList.length - 1,
        );
        final String dayLine = _cleanText(
          descList[wdIndex].toString(),
          maxLen: 60,
        );
        if (dayLine.isNotEmpty) {
          hoursLabel = openNow == null
              ? dayLine
              : '${openNow ? 'Open' : 'Closed'} · $dayLine';
        }
      }
    }
    if (hoursLabel.isEmpty) {
      hoursLabel = openNow == true
          ? 'Open now'
          : openNow == false
          ? 'Closed'
          : 'Hours unavailable';
    }

    final String rawPhone =
        (place['internationalPhoneNumber'] as String?) ??
        (place['nationalPhoneNumber'] as String?) ??
        '';
    final String cleanedPhone = rawPhone
        .replaceAll(RegExp(r'[^0-9+ ]'), '')
        .trim();

    return NearbyPharmacy(
      id: id,
      name: name,
      address: address,
      distanceLabel: distanceLabel,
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

  static double _haversineMeters(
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

  static String _formatDistanceMeters(double meters) {
    if (meters < 1000) {
      final int rounded = ((meters / 50).round() * 50).clamp(50, 950);
      return '$rounded m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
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
