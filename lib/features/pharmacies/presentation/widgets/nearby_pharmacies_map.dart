import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/pharmacy_finder_service.dart';
import 'nearby_pharmacies_l10n.dart';

/// Builder hook so widget tests can supply an interactive map canvas stub
/// without requiring Android/iOS native platform views.
typedef PharmacyMapCanvasBuilder =
    Widget Function(BuildContext context, PharmacyMapCanvasProps props);

class PharmacyMapCanvasProps {
  const PharmacyMapCanvasProps({
    required this.initialCenter,
    required this.initialZoom,
    required this.markers,
    required this.circles,
    required this.darkMode,
    required this.onMapCreated,
    required this.onMapError,
  });

  final LatLng initialCenter;
  final double initialZoom;
  final Set<Marker> markers;
  final Set<Circle> circles;
  final bool darkMode;
  final void Function(GoogleMapController controller) onMapCreated;
  final VoidCallback onMapError;
}

final pharmacyMapBuilderProvider = Provider<PharmacyMapCanvasBuilder>(
  (Ref ref) => _defaultGoogleMapBuilder,
);

Widget _defaultGoogleMapBuilder(
  BuildContext context,
  PharmacyMapCanvasProps props,
) {
  return _GuardedGoogleMap(props: props);
}

class _GuardedGoogleMap extends StatefulWidget {
  const _GuardedGoogleMap({required this.props});

  final PharmacyMapCanvasProps props;

  @override
  State<_GuardedGoogleMap> createState() => _GuardedGoogleMapState();
}

class _GuardedGoogleMapState extends State<_GuardedGoogleMap> {
  static const String _darkMapStyle =
      '[{"elementType":"geometry","stylers":[{"color":"#1E1C19"}]},'
      '{"elementType":"labels.text.fill","stylers":[{"color":"#A39B8F"}]},'
      '{"elementType":"labels.text.stroke","stylers":[{"color":"#1E1C19"}]},'
      '{"featureType":"road","elementType":"geometry","stylers":[{"color":"#2C2924"}]},'
      '{"featureType":"water","elementType":"geometry","stylers":[{"color":"#14181D"}]}]';

  @override
  Widget build(BuildContext context) {
    try {
      return GoogleMap(
        initialCameraPosition: CameraPosition(
          target: widget.props.initialCenter,
          zoom: widget.props.initialZoom,
        ),
        style: widget.props.darkMode ? _darkMapStyle : null,
        markers: widget.props.markers,
        circles: widget.props.circles,
        // Strictly preserve coarse-only privacy: do NOT activate Maps SDK's
        // built-in fine-GPS blue dot layer.
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: true,
        zoomControlsEnabled: false,
        onMapCreated: widget.props.onMapCreated,
      );
    } catch (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.props.onMapError();
      });
      return const SizedBox.shrink();
    }
  }
}

/// Interactive Google Map panel displaying approximate user location,
/// deduplicated pharmacy markers, recenter button, and selected-pharmacy card.
class NearbyPharmaciesMap extends ConsumerStatefulWidget {
  const NearbyPharmaciesMap({
    super.key,
    required this.pharmacies,
    required this.selectedPharmacyId,
    required this.originLatitude,
    required this.originLongitude,
    required this.radiusMeters,
    required this.mapsConfigured,
    required this.mapInitFailed,
    required this.hasAnyMissingCoordinates,
    required this.onSelectPharmacy,
    required this.onRecenterRequested,
    required this.onCall,
    required this.onDirections,
    required this.onOpenMapsExternal,
    required this.onSwitchToList,
    required this.onMapInitFailed,
  });

  final List<NearbyPharmacy> pharmacies;
  final String? selectedPharmacyId;
  final double? originLatitude;
  final double? originLongitude;
  final int radiusMeters;
  final bool mapsConfigured;
  final bool mapInitFailed;
  final bool hasAnyMissingCoordinates;
  final ValueChanged<String> onSelectPharmacy;
  final VoidCallback? onRecenterRequested;
  final void Function(NearbyPharmacy pharmacy) onCall;
  final void Function(NearbyPharmacy pharmacy) onDirections;
  final VoidCallback onOpenMapsExternal;
  final VoidCallback onSwitchToList;
  final VoidCallback onMapInitFailed;

  @override
  ConsumerState<NearbyPharmaciesMap> createState() =>
      _NearbyPharmaciesMapState();
}

class _NearbyPharmaciesMapState extends ConsumerState<NearbyPharmaciesMap> {
  GoogleMapController? _controller;

  @override
  void didUpdateWidget(covariant NearbyPharmaciesMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedPharmacyId != oldWidget.selectedPharmacyId &&
        widget.selectedPharmacyId != null) {
      _moveCameraToSelected(widget.selectedPharmacyId!);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  double get _zoomForRadius =>
      widget.radiusMeters <= PharmacyFinderService.initialRadiusMeters
      ? 14.2
      : 12.8;

  LatLng _resolveInitialCenter() {
    final NearbyPharmacy? selected = _selectedPharmacy();
    if (selected != null && selected.hasCoordinates) {
      return LatLng(selected.latitude!, selected.longitude!);
    }
    if (widget.originLatitude != null && widget.originLongitude != null) {
      return LatLng(widget.originLatitude!, widget.originLongitude!);
    }
    for (final NearbyPharmacy ph in widget.pharmacies) {
      if (ph.hasCoordinates) {
        return LatLng(ph.latitude!, ph.longitude!);
      }
    }
    return const LatLng(20.5937, 78.9629);
  }

  NearbyPharmacy? _selectedPharmacy() {
    final String? id = widget.selectedPharmacyId;
    if (id == null) return null;
    for (final NearbyPharmacy ph in widget.pharmacies) {
      if (ph.id == id) return ph;
    }
    return null;
  }

  void _moveCameraToSelected(String pharmacyId) {
    final GoogleMapController? ctrl = _controller;
    if (ctrl == null) return;
    for (final NearbyPharmacy ph in widget.pharmacies) {
      if (ph.id == pharmacyId && ph.hasCoordinates) {
        unawaited(
          ctrl.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(ph.latitude!, ph.longitude!),
              15.2,
            ),
          ),
        );
        return;
      }
    }
  }

  void _recenter() {
    widget.onRecenterRequested?.call();
    final GoogleMapController? ctrl = _controller;
    if (ctrl == null) return;
    if (widget.originLatitude != null && widget.originLongitude != null) {
      unawaited(
        ctrl.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(widget.originLatitude!, widget.originLongitude!),
            _zoomForRadius,
          ),
        ),
      );
      return;
    }
    unawaited(
      ctrl.animateCamera(
        CameraUpdate.newLatLngZoom(_resolveInitialCenter(), _zoomForRadius),
      ),
    );
  }

  Set<Marker> _buildMarkers(AppLocalizations l10n) {
    final Set<Marker> markers = <Marker>{};
    final Set<String> seenIds = <String>{};

    if (widget.originLatitude != null && widget.originLongitude != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('user_approximate_area'),
          position: LatLng(widget.originLatitude!, widget.originLongitude!),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          zIndexInt: 0,
          infoWindow: InfoWindow(title: l10n.mapUserMarkerTitle),
        ),
      );
    }

    for (final NearbyPharmacy ph in widget.pharmacies) {
      if (!ph.hasCoordinates) continue;
      if (!seenIds.add(ph.id)) continue;
      final bool isSelected = ph.id == widget.selectedPharmacyId;
      markers.add(
        Marker(
          markerId: MarkerId('pharmacy_${ph.id}'),
          position: LatLng(ph.latitude!, ph.longitude!),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            isSelected ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueOrange,
          ),
          zIndexInt: isSelected ? 2 : 1,
          infoWindow: InfoWindow(
            title: ph.name,
            snippet: ph.distanceLabel.isNotEmpty ? ph.distanceLabel : null,
          ),
          onTap: () => widget.onSelectPharmacy(ph.id),
        ),
      );
    }
    return markers;
  }

  Set<Circle> _buildCircles(MediRemThemeTokens tokens) {
    if (widget.originLatitude == null || widget.originLongitude == null) {
      return const <Circle>{};
    }
    return <Circle>{
      Circle(
        circleId: const CircleId('user_approximate_circle'),
        center: LatLng(widget.originLatitude!, widget.originLongitude!),
        radius: 140,
        strokeWidth: 2,
        strokeColor: tokens.ok.withValues(alpha: 0.7),
        fillColor: tokens.ok.withValues(alpha: 0.14),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    if (!widget.mapsConfigured || widget.mapInitFailed) {
      return _buildMapUnavailableFallback(context, tokens, l10n);
    }

    final PharmacyMapCanvasBuilder canvasBuilder = ref.watch(
      pharmacyMapBuilderProvider,
    );
    final NearbyPharmacy? selected = _selectedPharmacy();
    final Set<Marker> markers = _buildMarkers(l10n);
    final Set<Circle> circles = _buildCircles(tokens);

    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radiusCard),
      child: Container(
        decoration: BoxDecoration(
          color: tokens.card,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: canvasBuilder(
                context,
                PharmacyMapCanvasProps(
                  initialCenter: _resolveInitialCenter(),
                  initialZoom: _zoomForRadius,
                  markers: markers,
                  circles: circles,
                  darkMode: isDark,
                  onMapCreated: (GoogleMapController ctrl) {
                    _controller = ctrl;
                  },
                  onMapError: widget.onMapInitFailed,
                ),
              ),
            ),
            if (widget.hasAnyMissingCoordinates)
              Positioned(
                top: 10,
                left: 10,
                right: 64,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.card,
                    borderRadius: BorderRadius.circular(tokens.radiusButton),
                    border: Border.all(
                      color: tokens.line,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Text(
                    l10n.mapNoCoordinatesNote,
                    style: AppTypography.micro(tokens),
                  ),
                ),
              ),
            Positioned(
              top: 10,
              right: 10,
              child: Semantics(
                button: true,
                label: l10n.actionRecenter,
                child: Material(
                  color: tokens.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(tokens.radiusButton),
                    side: BorderSide(
                      color: tokens.line,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: InkWell(
                    onTap: _recenter,
                    borderRadius: BorderRadius.circular(tokens.radiusButton),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.my_location_outlined,
                        size: 20,
                        color: tokens.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (selected != null)
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: _SelectedMapCard(
                    pharmacy: selected,
                    onCall: selected.phoneNumber != null
                        ? () => widget.onCall(selected)
                        : null,
                    onDirections: () => widget.onDirections(selected),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapUnavailableFallback(
    BuildContext context,
    MediRemThemeTokens tokens,
    AppLocalizations l10n,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.mapUnavailableTitle,
              style: AppTypography.bodyBold(tokens),
            ),
            const SizedBox(height: 6),
            Text(l10n.mapUnavailableBody, style: AppTypography.small(tokens)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                AppButton(
                  text: l10n.viewList,
                  onPressed: widget.onSwitchToList,
                ),
                AppButton(
                  text: l10n.actionOpenMaps,
                  variant: AppButtonVariant.soft,
                  icon: AppIcon(AppIconType.nav, size: 16, color: tokens.ink),
                  onPressed: widget.onOpenMapsExternal,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedMapCard extends StatelessWidget {
  const _SelectedMapCard({
    required this.pharmacy,
    this.onCall,
    required this.onDirections,
  });

  final NearbyPharmacy pharmacy;
  final VoidCallback? onCall;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);

    return Container(
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        // Flat surfaces; selected state uses 2 dp ink border per Design Rule 4.
        border: Border.all(
          color: tokens.ink,
          width: tokens.selectedBorderWidth,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        pharmacy.name,
                        style: AppTypography.bodyBold(tokens),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatPharmacySubtitle(context, pharmacy),
                        style: AppTypography.small(tokens),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                pharmacy.isOpenNow == true
                    ? StatusTag.ok(l10n.tagOpen)
                    : pharmacy.isOpenNow == false
                    ? StatusTag.warn(l10n.tagClosed)
                    : StatusTag(l10n.tagHoursUnknown),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                if (onCall != null)
                  AppButton(
                    text: l10n.actionCall,
                    variant: AppButtonVariant.soft,
                    icon: AppIcon(
                      AppIconType.phone,
                      size: 16,
                      color: tokens.ink,
                    ),
                    onPressed: onCall,
                  ),
                AppButton(
                  text: l10n.actionDirections,
                  icon: AppIcon(AppIconType.nav, size: 16, color: tokens.on),
                  onPressed: onDirections,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
