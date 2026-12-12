import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/medirem_logo.dart';
import '../../../../l10n/app_localizations.dart';

/// Today top bar + greeting block (spec §3.1).
class TodayHeader extends StatelessWidget {
  const TodayHeader({
    super.key,
    required this.dateLabel,
    required this.title,
    required this.subtitle,
    required this.simpleModeOn,
    required this.onSettings,
    required this.onNearbyPharmacies,
    required this.onToggleSimple,
  });

  final String dateLabel;
  final String title;
  final String subtitle;
  final bool simpleModeOn;
  final VoidCallback onSettings;
  final VoidCallback onNearbyPharmacies;
  final VoidCallback onToggleSimple;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              // Expand across remaining width before the trailing chips so the
              // enlarge icon always aligns flush with the 20 dp right margin,
              // scaling the logo down only when horizontal space is tight.
              const Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MediRemLogo(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _chip(
                context,
                child: AppIcon(AppIconType.gear, size: 18, color: tokens.ink),
                label:
                    Localizations.of<AppLocalizations>(
                      context,
                      AppLocalizations,
                    )?.settingsTitle ??
                    'Settings',
                onTap: onSettings,
              ),
              const SizedBox(width: 8),
              _chip(
                context,
                child: AppIcon(AppIconType.nav, size: 18, color: tokens.ink),
                label:
                    Localizations.of<AppLocalizations>(
                      context,
                      AppLocalizations,
                    )?.findNearbyRowTitle ??
                    'Find nearby pharmacies',
                onTap: onNearbyPharmacies,
              ),
              const SizedBox(width: 8),
              _chip(
                context,
                active: simpleModeOn,
                label: 'Simple mode, larger text',
                onTap: onToggleSimple,
                child: Text(
                  'Aa',
                  style: AppTypography.bodyBold(
                    tokens,
                  ).copyWith(color: simpleModeOn ? tokens.on : tokens.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(dateLabel, style: AppTypography.small(tokens)),
          const SizedBox(height: 2),
          Text(title, style: AppTypography.title(tokens)),
          if (subtitle.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(subtitle, style: AppTypography.body(tokens)),
          ],
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required Widget child,
    required String label,
    required VoidCallback onTap,
    bool active = false,
  }) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? tokens.ink : tokens.card,
            border: Border.all(
              color: active ? tokens.ink : tokens.line,
              width: tokens.borderWidth,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      ),
    );
  }
}
