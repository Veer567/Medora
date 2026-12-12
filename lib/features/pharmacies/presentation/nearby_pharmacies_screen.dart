import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../today/application/today_providers.dart';
import '../application/nearby_pharmacies_controller.dart';
import '../data/pharmacy_finder_service.dart';
import 'widgets/nearby_pharmacies_l10n.dart';
import 'widgets/pharmacy_sheet.dart';

/// Full-screen Nearby Pharmacies discovery experience (Medora 2.0).
///
/// Gives both the nearest-first List and the interactive Google Map full
/// viewport space rather than squeezing a map inside a bottom sheet.
class NearbyPharmaciesScreen extends ConsumerStatefulWidget {
  const NearbyPharmaciesScreen({super.key});

  @override
  ConsumerState<NearbyPharmaciesScreen> createState() =>
      _NearbyPharmaciesScreenState();
}

class _NearbyPharmaciesScreenState
    extends ConsumerState<NearbyPharmaciesScreen> {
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

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final NearbyPharmaciesState state = ref.watch(
      nearbyPharmaciesControllerProvider,
    );
    final bool useFullHeightMap =
        state.viewMode == PharmacyViewMode.map &&
        !state.loading &&
        state.result is PharmacySearchSuccess &&
        (state.mapsConfigured ?? true) &&
        !state.mapInitFailed;

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: <Widget>[
                      Semantics(
                        button: true,
                        label: l10n.actionBack,
                        child: Material(
                          color: tokens.card,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).maybePop(),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: AppIcon(
                                  AppIconType.back,
                                  size: 20,
                                  color: tokens.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.nearbyPharmaciesTitle,
                          style: AppTypography.serifHeader(tokens),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Text(
                    l10n.nearbyPharmaciesPrivacyNote,
                    style: AppTypography.small(tokens),
                  ),
                ),
                if (useFullHeightMap)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: NearbyPharmaciesSection(
                        settings: settings,
                        fillMapSpace: true,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: NearbyPharmaciesSection(
                        settings: settings,
                        fillMapSpace: false,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
