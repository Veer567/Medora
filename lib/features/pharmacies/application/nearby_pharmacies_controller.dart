import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/pharmacy_finder_service.dart';

enum PharmacyViewMode { list, map }

class NearbyPharmaciesState {
  const NearbyPharmaciesState({
    this.loading = false,
    this.expanding = false,
    this.hasRequested = false,
    this.radiusMeters = PharmacyFinderService.initialRadiusMeters,
    this.viewMode = PharmacyViewMode.list,
    this.selectedPharmacyId,
    this.result,
    this.mapsConfigured,
    this.mapInitFailed = false,
  });

  final bool loading;
  final bool expanding;
  final bool hasRequested;
  final int radiusMeters;
  final PharmacyViewMode viewMode;
  final String? selectedPharmacyId;
  final PharmacySearchResult? result;
  final bool? mapsConfigured;
  final bool mapInitFailed;

  List<NearbyPharmacy> get pharmacies {
    final PharmacySearchResult? r = result;
    if (r is PharmacySearchSuccess) return r.pharmacies;
    return const <NearbyPharmacy>[];
  }

  NearbyPharmacy? get selectedPharmacy {
    final String? id = selectedPharmacyId;
    if (id == null) return null;
    for (final NearbyPharmacy ph in pharmacies) {
      if (ph.id == id) return ph;
    }
    return null;
  }

  double? get originLatitude {
    final PharmacySearchResult? r = result;
    if (r is PharmacySearchSuccess) return r.originLatitude;
    if (r is PharmacySearchEmpty) return r.originLatitude;
    return null;
  }

  double? get originLongitude {
    final PharmacySearchResult? r = result;
    if (r is PharmacySearchSuccess) return r.originLongitude;
    if (r is PharmacySearchEmpty) return r.originLongitude;
    return null;
  }

  bool get canExpandTo5Km {
    final PharmacySearchResult? r = result;
    if (r is PharmacySearchEmpty) return r.canExpand;
    if (r is PharmacySearchSuccess) {
      return r.canExpand &&
          radiusMeters < PharmacyFinderService.expandedRadiusMeters;
    }
    return false;
  }

  bool get hasAnyMissingCoordinates =>
      pharmacies.any((NearbyPharmacy p) => !p.hasCoordinates);

  NearbyPharmaciesState copyWith({
    bool? loading,
    bool? expanding,
    bool? hasRequested,
    int? radiusMeters,
    PharmacyViewMode? viewMode,
    String? selectedPharmacyId,
    bool clearSelected = false,
    PharmacySearchResult? result,
    bool? mapsConfigured,
    bool? mapInitFailed,
  }) {
    return NearbyPharmaciesState(
      loading: loading ?? this.loading,
      expanding: expanding ?? this.expanding,
      hasRequested: hasRequested ?? this.hasRequested,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      viewMode: viewMode ?? this.viewMode,
      selectedPharmacyId: clearSelected
          ? null
          : (selectedPharmacyId ?? this.selectedPharmacyId),
      result: result ?? this.result,
      mapsConfigured: mapsConfigured ?? this.mapsConfigured,
      mapInitFailed: mapInitFailed ?? this.mapInitFailed,
    );
  }
}

final nearbyPharmaciesControllerProvider =
    NotifierProvider<NearbyPharmaciesController, NearbyPharmaciesState>(
      NearbyPharmaciesController.new,
    );

class NearbyPharmaciesController extends Notifier<NearbyPharmaciesState> {
  int _requestSeq = 0;

  @override
  NearbyPharmaciesState build() => const NearbyPharmaciesState();

  Future<void> ensureLoaded() async {
    if (state.hasRequested || state.loading) return;
    await loadInitial();
  }

  Future<void> loadInitial({bool forceRefresh = false}) async {
    final int seq = ++_requestSeq;
    state = state.copyWith(
      loading: true,
      expanding: false,
      hasRequested: true,
      radiusMeters: PharmacyFinderService.initialRadiusMeters,
      clearSelected: true,
    );
    final PharmacyFinderService service = ref.read(
      pharmacyFinderServiceProvider,
    );
    final Future<bool> mapsFuture = service.isGoogleMapsConfigured();
    final PharmacySearchResult next = await service.findNearbyPharmacies(
      radiusMeters: PharmacyFinderService.initialRadiusMeters,
      forceRefresh: forceRefresh,
    );
    final bool mapsReady = await mapsFuture;
    if (!ref.mounted || seq != _requestSeq) return;

    final String? defaultSelected = _firstMappedId(next);
    state = state.copyWith(
      loading: false,
      expanding: false,
      result: next,
      mapsConfigured: mapsReady,
      selectedPharmacyId: defaultSelected,
      clearSelected: defaultSelected == null,
    );
  }

  Future<void> retry() => loadInitial(forceRefresh: true);

  Future<void> expandTo5Km() async {
    if (state.expanding || state.loading) return;
    final int seq = ++_requestSeq;
    state = state.copyWith(
      expanding: true,
      radiusMeters: PharmacyFinderService.expandedRadiusMeters,
    );
    final PharmacyFinderService service = ref.read(
      pharmacyFinderServiceProvider,
    );
    final PharmacySearchResult next = await service.findNearbyPharmacies(
      radiusMeters: PharmacyFinderService.expandedRadiusMeters,
    );
    if (!ref.mounted || seq != _requestSeq) return;

    final String? keptOrFirst = _preserveSelectionOrFirst(
      next,
      state.selectedPharmacyId,
    );
    state = state.copyWith(
      expanding: false,
      result: next,
      selectedPharmacyId: keptOrFirst,
      clearSelected: keptOrFirst == null,
    );
  }

  void setViewMode(PharmacyViewMode mode) {
    if (state.viewMode == mode) return;
    state = state.copyWith(viewMode: mode);
  }

  void selectPharmacy(String? pharmacyId) {
    if (pharmacyId == state.selectedPharmacyId) return;
    state = state.copyWith(
      selectedPharmacyId: pharmacyId,
      clearSelected: pharmacyId == null,
    );
  }

  void markMapInitFailed() {
    if (state.mapInitFailed) return;
    state = state.copyWith(mapInitFailed: true);
  }

  static String? _firstMappedId(PharmacySearchResult result) {
    if (result is! PharmacySearchSuccess || result.pharmacies.isEmpty) {
      return null;
    }
    for (final NearbyPharmacy ph in result.pharmacies) {
      if (ph.hasCoordinates) return ph.id;
    }
    return result.pharmacies.first.id;
  }

  static String? _preserveSelectionOrFirst(
    PharmacySearchResult result,
    String? previousId,
  ) {
    if (result is! PharmacySearchSuccess || result.pharmacies.isEmpty) {
      return null;
    }
    if (previousId != null &&
        result.pharmacies.any((NearbyPharmacy p) => p.id == previousId)) {
      return previousId;
    }
    return _firstMappedId(result);
  }
}
