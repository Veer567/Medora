import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/external_links.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../data/database/app_database.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/nearby_pharmacies_controller.dart';
import '../../data/pharmacy_finder_service.dart';
import '../nearby_pharmacies_screen.dart';
import 'nearby_pharmacies_l10n.dart';
import 'nearby_pharmacies_map.dart';

/// Opens the standalone Nearby Pharmacies discovery experience in a dedicated
/// full-screen route so the List and interactive Map both have full space.
Future<void> showNearbyPharmaciesSheet(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push<void>(
    MaterialPageRoute<void>(builder: (_) => const NearbyPharmaciesScreen()),
  );
}

/// Legacy wrapper kept for callers referencing [NearbyPharmaciesSheet].
class NearbyPharmaciesSheet extends ConsumerWidget {
  const NearbyPharmaciesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const NearbyPharmaciesScreen();
  }
}

/// Shared Nearby Pharmacies discovery section (used by [NearbyPharmaciesScreen]
/// and [showRefillSheet]):
/// - Shows saved "My pharmacy" first when present.
/// - Provides a List / Map switch without re-issuing API calls.
/// - Displays nearest-first results, 2 km initial + 5 km expansion, and all
///   permission/location/offline/empty/error states using localized strings.
class NearbyPharmaciesSection extends ConsumerStatefulWidget {
  const NearbyPharmaciesSection({
    super.key,
    this.settings,
    this.fillMapSpace = false,
  });

  final UserSetting? settings;
  final bool fillMapSpace;

  @override
  ConsumerState<NearbyPharmaciesSection> createState() =>
      _NearbyPharmaciesSectionState();
}

class _NearbyPharmaciesSectionState
    extends ConsumerState<NearbyPharmaciesSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref.read(nearbyPharmaciesControllerProvider.notifier).ensureLoaded(),
        );
      }
    });
  }

  Future<void> _call(String name, String? phone) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    if (phone == null || phone.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(l10n.noPhoneListed(name))));
      }
      return;
    }
    final bool ok = await callPhoneNumber(
      ref.read(externalLinksGatewayProvider),
      phone,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.actionCall} $name: $phone')),
        );
    }
  }

  Future<void> _directions(String query) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool ok = await openPharmacyDirections(
      ref.read(externalLinksGatewayProvider),
      query,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text('${l10n.actionDirections}: $query')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final NearbyPharmaciesState state = ref.watch(
      nearbyPharmaciesControllerProvider,
    );
    final NearbyPharmaciesController controller = ref.read(
      nearbyPharmaciesControllerProvider.notifier,
    );

    final String? savedName = widget.settings?.myPharmacyName;
    final String? savedPhone = widget.settings?.myPharmacyPhone;
    final bool isMapMode = state.viewMode == PharmacyViewMode.map;

    final Widget headerBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (!widget.fillMapSpace &&
            savedName != null &&
            savedName.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Text(l10n.myPharmacySection, style: AppTypography.micro(tokens)),
          const SizedBox(height: 6),
          PharmacyInfoCard(
            name: savedName,
            subtitle: (savedPhone != null && savedPhone.isNotEmpty)
                ? savedPhone
                : l10n.savedOnPhone,
            tag: StatusTag(l10n.tagSaved),
            onCall: (savedPhone != null && savedPhone.isNotEmpty)
                ? () => _call(savedName, savedPhone)
                : null,
            onDirections: () => _directions(savedName),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            Text(l10n.nearbySection, style: AppTypography.micro(tokens)),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                if (!widget.fillMapSpace && isMapMode)
                  Semantics(
                    button: true,
                    label: l10n.actionFullMap,
                    child: InkWell(
                      onTap: () => showNearbyPharmaciesSheet(context),
                      borderRadius: BorderRadius.circular(tokens.radiusButton),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.actionFullMap,
                          style: AppTypography.smallBold(tokens),
                        ),
                      ),
                    ),
                  ),
                _ListMapSwitch(
                  mode: state.viewMode,
                  onChanged: controller.setViewMode,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );

    if (widget.fillMapSpace && isMapMode) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          headerBlock,
          Expanded(child: _buildBody(context, tokens, l10n, state, controller)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        headerBlock,
        _buildBody(context, tokens, l10n, state, controller),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    MediRemThemeTokens tokens,
    AppLocalizations l10n,
    NearbyPharmaciesState state,
    NearbyPharmaciesController controller,
  ) {
    if (state.loading) {
      return _stateCard(
        tokens,
        child: Row(
          children: <Widget>[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.findingPharmacies,
                style: AppTypography.body(tokens),
              ),
            ),
          ],
        ),
      );
    }

    final PharmacySearchResult? res = state.result;
    switch (res) {
      case null:
      case PharmacySearchNotConfigured():
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.notConfiguredTitle,
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(l10n.notConfiguredBody, style: AppTypography.small(tokens)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: l10n.actionOpenMaps,
                    variant: AppButtonVariant.soft,
                    icon: AppIcon(AppIconType.nav, size: 16, color: tokens.ink),
                    onPressed: () => _directions('pharmacy near me'),
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchPermissionDenied(:final bool permanent):
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.locationPermTitle,
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                permanent
                    ? l10n.locationPermPermanent
                    : l10n.locationPermPrompt,
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: permanent
                        ? l10n.actionOpenAppSettings
                        : l10n.actionAllowLocation,
                    onPressed: () async {
                      if (permanent) {
                        await ref
                            .read(pharmacyFinderServiceProvider)
                            .openAppSettings();
                      }
                      await controller.retry();
                    },
                  ),
                  AppButton(
                    text: l10n.actionOpenMaps,
                    variant: AppButtonVariant.soft,
                    onPressed: () => _directions('pharmacy near me'),
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchLocationOff():
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.locationOffTitle,
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(l10n.locationOffBody, style: AppTypography.small(tokens)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: l10n.actionLocationSettings,
                    onPressed: () => ref
                        .read(pharmacyFinderServiceProvider)
                        .openLocationSettings(),
                  ),
                  AppButton(
                    text: l10n.actionTryAgain,
                    variant: AppButtonVariant.soft,
                    onPressed: controller.retry,
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchOffline():
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.searchErrorTitle,
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(l10n.searchErrorBody, style: AppTypography.small(tokens)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: l10n.actionTryAgain,
                    variant: AppButtonVariant.soft,
                    onPressed: controller.retry,
                  ),
                  AppButton(
                    text: l10n.actionOpenMaps,
                    variant: AppButtonVariant.soft,
                    onPressed: () => _directions('pharmacy near me'),
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchEmpty(
        :final bool canExpand,
        :final PharmacyDataSource source,
      ):
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                canExpand ? l10n.empty2KmTitle : l10n.empty5KmTitle,
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                canExpand ? l10n.empty2KmBody : l10n.empty5KmBody,
                style: AppTypography.small(tokens),
              ),
              if (source == PharmacyDataSource.openStreetMap) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  l10n.osmFallbackNote,
                  style: AppTypography.micro(
                    tokens,
                  ).copyWith(color: tokens.mute),
                ),
              ],
              if (source == PharmacyDataSource.openStreetMap) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  l10n.osmFallbackNote,
                  style: AppTypography.micro(
                    tokens,
                  ).copyWith(color: tokens.mute),
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (canExpand)
                    AppButton(
                      text: state.expanding
                          ? l10n.expandingSearch
                          : l10n.showMore5Km,
                      onPressed: state.expanding
                          ? null
                          : controller.expandTo5Km,
                    ),
                  AppButton(
                    text: l10n.actionOpenMaps,
                    variant: AppButtonVariant.soft,
                    onPressed: () => _directions('pharmacy'),
                  ),
                  AppButton(
                    text: l10n.actionTryAgain,
                    variant: AppButtonVariant.soft,
                    onPressed: controller.retry,
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchSuccess(
        :final List<NearbyPharmacy> pharmacies,
        :final PharmacyDataSource source,
      ):
        if (state.viewMode == PharmacyViewMode.map) {
          final Widget mapWidget = NearbyPharmaciesMap(
            pharmacies: pharmacies,
            selectedPharmacyId: state.selectedPharmacyId,
            originLatitude: state.originLatitude,
            originLongitude: state.originLongitude,
            radiusMeters: state.radiusMeters,
            mapsConfigured: state.mapsConfigured ?? true,
            mapInitFailed: state.mapInitFailed,
            hasAnyMissingCoordinates: state.hasAnyMissingCoordinates,
            onSelectPharmacy: controller.selectPharmacy,
            onRecenterRequested: null,
            onCall: (NearbyPharmacy ph) => _call(ph.name, ph.phoneNumber),
            onDirections: (NearbyPharmacy ph) =>
                _directions(pharmacyDirectionsQuery(ph)),
            onOpenMapsExternal: () => _directions('pharmacy near me'),
            onSwitchToList: () => controller.setViewMode(PharmacyViewMode.list),
            onMapInitFailed: controller.markMapInitFailed,
          );

          final Widget mapContainer = widget.fillMapSpace
              ? mapWidget
              : SizedBox(height: 360, child: mapWidget);

          if (!state.canExpandTo5Km) {
            return mapContainer;
          }
          if (widget.fillMapSpace) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: mapContainer),
                if (pharmacies.length <
                    PharmacyFinderService.minResultsBeforeExpandPrompt)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: AppButton(
                      text: state.expanding
                          ? l10n.expandingSearch
                          : l10n.showMore5Km,
                      variant: AppButtonVariant.soft,
                      isFullWidth: true,
                      onPressed: state.expanding
                          ? null
                          : controller.expandTo5Km,
                    ),
                  ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              mapContainer,
              if (pharmacies.length <
                  PharmacyFinderService
                      .minResultsBeforeExpandPrompt) ...<Widget>[
                const SizedBox(height: 8),
                AppButton(
                  text: state.expanding
                      ? l10n.expandingSearch
                      : l10n.showMore5Km,
                  variant: AppButtonVariant.soft,
                  isFullWidth: true,
                  onPressed: state.expanding ? null : controller.expandTo5Km,
                ),
              ],
            ],
          );
        }

        final String kmLabel = (state.radiusMeters / 1000).toStringAsFixed(0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.radiusBadge(kmLabel),
                    style: AppTypography.small(tokens),
                  ),
                  if (source == PharmacyDataSource.openStreetMap) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      l10n.osmFallbackNote,
                      style: AppTypography.micro(
                        tokens,
                      ).copyWith(color: tokens.mute),
                    ),
                  ],
                ],
              ),
            ),
            for (final NearbyPharmacy ph in pharmacies) ...<Widget>[
              PharmacyInfoCard(
                name: ph.name,
                subtitle: formatPharmacySubtitle(context, ph),
                address: ph.address,
                selected: ph.id == state.selectedPharmacyId,
                onTap: () => controller.selectPharmacy(ph.id),
                tag: ph.isOpenNow == true
                    ? StatusTag.ok(l10n.tagOpen)
                    : ph.isOpenNow == false
                    ? StatusTag.warn(l10n.tagClosed)
                    : StatusTag(l10n.tagHoursUnknown),
                onCall: ph.phoneNumber != null
                    ? () => _call(ph.name, ph.phoneNumber)
                    : null,
                onDirections: () => _directions(pharmacyDirectionsQuery(ph)),
              ),
              const SizedBox(height: 8),
            ],
            if (state.canExpandTo5Km)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: AppButton(
                  text: state.expanding
                      ? l10n.expandingSearch
                      : l10n.showMore5Km,
                  variant: AppButtonVariant.soft,
                  isFullWidth: true,
                  onPressed: state.expanding ? null : controller.expandTo5Km,
                ),
              ),
          ],
        );
    }
  }

  Widget _stateCard(MediRemThemeTokens tokens, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: child,
    );
  }
}

class _ListMapSwitch extends StatelessWidget {
  const _ListMapSwitch({required this.mode, required this.onChanged});

  final PharmacyViewMode mode;
  final ValueChanged<PharmacyViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);

    Widget segment(PharmacyViewMode target, String label) {
      final bool active = mode == target;
      return Semantics(
        button: true,
        selected: active,
        label: label,
        child: GestureDetector(
          onTap: () => onChanged(target),
          child: Container(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: active ? tokens.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(tokens.radiusButton),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(color: active ? tokens.on : tokens.mute),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.tray,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          segment(PharmacyViewMode.list, l10n.viewList),
          segment(PharmacyViewMode.map, l10n.viewMap),
        ],
      ),
    );
  }
}

/// Spec §3.7 & §3.23 info card with name, distance/hours, optional address,
/// Open/Closed/Hours-unknown tag, selection border, and Call + Directions.
class PharmacyInfoCard extends StatelessWidget {
  const PharmacyInfoCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.tag,
    this.address = '',
    this.selected = false,
    this.onTap,
    this.onCall,
    required this.onDirections,
  });

  final String name;
  final String subtitle;
  final String address;
  final bool selected;
  final VoidCallback? onTap;
  final Widget tag;
  final VoidCallback? onCall;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);

    return Material(
      color: tokens.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        side: BorderSide(
          color: selected ? tokens.ink : tokens.line,
          width: selected ? tokens.selectedBorderWidth : tokens.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(name, style: AppTypography.bodyBold(tokens)),
                        const SizedBox(height: 2),
                        Text(subtitle, style: AppTypography.small(tokens)),
                        if (address.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            address,
                            style: AppTypography.small(
                              tokens,
                            ).copyWith(color: tokens.mute),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  tag,
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: l10n.actionCall,
                    variant: AppButtonVariant.soft,
                    icon: AppIcon(
                      AppIconType.phone,
                      size: 16,
                      color: onCall == null ? tokens.mute : tokens.ink,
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
      ),
    );
  }
}
