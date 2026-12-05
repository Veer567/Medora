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
import '../../../today/application/today_providers.dart';
import '../../data/pharmacy_finder_service.dart';

/// Opens the standalone "Nearby pharmacies" sheet (Spec §3.7, Phase 8).
Future<void> showNearbyPharmaciesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => const NearbyPharmaciesSheet(),
  );
}

class NearbyPharmaciesSheet extends ConsumerWidget {
  const NearbyPharmaciesSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 560),
        decoration: BoxDecoration(
          color: tokens.bg,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.radiusCard + 4),
          ),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Nearby pharmacies',
                style: AppTypography.serifHeader(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                'Uses your approximate location only while open. Never sends your medicine names.',
                style: AppTypography.small(tokens),
              ),
              NearbyPharmaciesSection(settings: settings),
              const SizedBox(height: 12),
              AppButton(
                text: 'Close',
                variant: AppButtonVariant.soft,
                isFullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared section listing saved "My pharmacy" first, followed by live nearby
/// pharmacy cards or clear permission/offline/empty messages (Spec §3.7, §3.23).
class NearbyPharmaciesSection extends ConsumerStatefulWidget {
  const NearbyPharmaciesSection({super.key, this.settings});

  final UserSetting? settings;

  @override
  ConsumerState<NearbyPharmaciesSection> createState() =>
      _NearbyPharmaciesSectionState();
}

class _NearbyPharmaciesSectionState
    extends ConsumerState<NearbyPharmaciesSection> {
  PharmacySearchResult? _result;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_loadNearby());
  }

  Future<void> _loadNearby() async {
    if (mounted) {
      setState(() => _loading = true);
    }
    final PharmacySearchResult next = await ref
        .read(pharmacyFinderServiceProvider)
        .findNearbyPharmacies();
    if (mounted) {
      setState(() {
        _result = next;
        _loading = false;
      });
    }
  }

  Future<void> _call(String name, String? phone) async {
    if (phone == null || phone.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text('No phone number listed for $name')),
          );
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
        ..showSnackBar(SnackBar(content: Text('Call $name: $phone')));
    }
  }

  Future<void> _directions(String query) async {
    final bool ok = await openPharmacyDirections(
      ref.read(externalLinksGatewayProvider),
      query,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('Directions to $query')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final String? savedName = widget.settings?.myPharmacyName;
    final String? savedPhone = widget.settings?.myPharmacyPhone;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (savedName != null && savedName.isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          Text('MY PHARMACY', style: AppTypography.micro(tokens)),
          const SizedBox(height: 6),
          PharmacyInfoCard(
            name: savedName,
            subtitle: (savedPhone != null && savedPhone.isNotEmpty)
                ? savedPhone
                : 'Saved on this phone',
            tag: const StatusTag('Saved'),
            onCall: (savedPhone != null && savedPhone.isNotEmpty)
                ? () => _call(savedName, savedPhone)
                : null,
            onDirections: () => _directions(savedName),
          ),
        ],
        const SizedBox(height: 14),
        Text('NEARBY', style: AppTypography.micro(tokens)),
        const SizedBox(height: 6),
        if (_loading)
          _stateCard(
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
                    'Finding nearby pharmacies...',
                    style: AppTypography.body(tokens),
                  ),
                ),
              ],
            ),
          )
        else
          _buildResult(tokens),
      ],
    );
  }

  Widget _buildResult(MediRemThemeTokens tokens) {
    final PharmacySearchResult? res = _result;
    switch (res) {
      case null:
      case PharmacySearchNotConfigured():
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Nearby search is not configured in this build',
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                'Add a restricted Google Places API key via --dart-define=GOOGLE_PLACES_API_KEY=... to load live local pharmacies, or open Maps directly.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: 'Open Maps',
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
                'Location permission needed',
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                permanent
                    ? 'Location is permanently denied for MediRem. Enable "While using the app" in phone settings to see nearby pharmacies.'
                    : 'Allow approximate location while using MediRem to look up nearby pharmacies. No medicine names leave this phone.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: permanent ? 'Open app settings' : 'Allow location',
                    onPressed: () async {
                      if (permanent) {
                        await ref
                            .read(pharmacyFinderServiceProvider)
                            .openAppSettings();
                      }
                      await _loadNearby();
                    },
                  ),
                  AppButton(
                    text: 'Open Maps',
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
                'Location is turned off',
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                'Turn on location services on your phone, then try again.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: 'Location settings',
                    onPressed: () => ref
                        .read(pharmacyFinderServiceProvider)
                        .openLocationSettings(),
                  ),
                  AppButton(
                    text: 'Try again',
                    variant: AppButtonVariant.soft,
                    onPressed: _loadNearby,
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
                'Can\'t reach pharmacy search',
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                'Check your internet connection and try again. Your saved pharmacy still works offline.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: 'Try again',
                    variant: AppButtonVariant.soft,
                    onPressed: _loadNearby,
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchEmpty():
        return _stateCard(
          tokens,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'No pharmacies found nearby',
                style: AppTypography.bodyBold(tokens),
              ),
              const SizedBox(height: 4),
              Text(
                'We searched within 5 km using your approximate area. Try searching directly in your maps app.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  AppButton(
                    text: 'Open Maps',
                    variant: AppButtonVariant.soft,
                    onPressed: () => _directions('pharmacy'),
                  ),
                  AppButton(
                    text: 'Try again',
                    variant: AppButtonVariant.soft,
                    onPressed: _loadNearby,
                  ),
                ],
              ),
            ],
          ),
        );
      case PharmacySearchSuccess(:final List<NearbyPharmacy> pharmacies):
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final NearbyPharmacy ph in pharmacies) ...<Widget>[
              PharmacyInfoCard(
                name: ph.name,
                subtitle: '${ph.distanceLabel} · ${ph.hoursLabel}',
                tag: ph.isOpenNow == true
                    ? const StatusTag.ok('Open')
                    : ph.isOpenNow == false
                    ? const StatusTag.warn('Closed')
                    : const StatusTag('Hours unknown'),
                onCall: ph.phoneNumber != null
                    ? () => _call(ph.name, ph.phoneNumber)
                    : null,
                onDirections: () {
                  final String query = ph.address.isNotEmpty
                      ? '${ph.name}, ${ph.address}'
                      : (ph.latitude != null && ph.longitude != null)
                      ? '${ph.latitude},${ph.longitude}'
                      : ph.name;
                  _directions(query);
                },
              ),
              const SizedBox(height: 8),
            ],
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

/// Spec §3.7 & §3.23 info card with name, distance/hours, Open/Closed tag, and
/// exactly two actions: Call and Directions.
class PharmacyInfoCard extends StatelessWidget {
  const PharmacyInfoCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.tag,
    this.onCall,
    required this.onDirections,
  });

  final String name;
  final String subtitle;
  final Widget tag;
  final VoidCallback? onCall;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: AppTypography.bodyBold(tokens)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.small(tokens)),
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
                text: 'Call',
                variant: AppButtonVariant.soft,
                icon: AppIcon(
                  AppIconType.phone,
                  size: 16,
                  color: onCall == null ? tokens.mute : tokens.ink,
                ),
                onPressed: onCall,
              ),
              AppButton(
                text: 'Directions',
                icon: AppIcon(AppIconType.nav, size: 16, color: tokens.on),
                onPressed: onDirections,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
