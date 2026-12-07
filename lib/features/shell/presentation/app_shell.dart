import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/scan_capsule_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../today/application/today_providers.dart';
import '../../scan/presentation/widgets/scan_sheet.dart';

/// The bottom-nav shell (spec §3): Today, Medicines, raised Scan capsule,
/// Insights, Family. Settings is reached from the gear on Today, not a tab.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final bool simple = ref.watch(simpleModeProvider);
    final MediaQueryData mq = MediaQuery.of(context);
    final double currentScale = mq.textScaler.scale(1.0);

    return MediaQuery(
      // Simple mode boosts text by 1.25x without shrinking OS scales > 1.25x.
      data: mq.copyWith(
        textScaler: simple
            ? TextScaler.linear(math.max(currentScale * 1.25, 1.25))
            : mq.textScaler,
      ),
      child: Scaffold(
        backgroundColor: tokens.bg,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: navigationShell,
          ),
        ),
        bottomNavigationBar: _BottomBar(
          currentIndex: navigationShell.currentIndex,
          onSelect: (int i) => navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          ),
          onScan: () => showScanSheet(context),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.currentIndex,
    required this.onSelect,
    required this.onScan,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final AppLocalizations? l10n = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    final double inset = MediaQuery.of(context).padding.bottom;
    const double barHeight = 58;
    const double raise = 20;

    return SizedBox(
      height: barHeight + raise + inset,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: barHeight + inset,
              padding: EdgeInsets.only(bottom: inset),
              decoration: BoxDecoration(
                color: tokens.card,
                border: Border(
                  top: BorderSide(
                    color: tokens.line,
                    width: tokens.borderWidth,
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Row(
                    children: <Widget>[
                      _item(
                        tokens,
                        AppIconType.home,
                        l10n?.navToday ?? 'Today',
                        0,
                      ),
                      _item(
                        tokens,
                        AppIconType.pill,
                        l10n?.navMedicines ?? 'Medicines',
                        1,
                      ),
                      const SizedBox(width: 76),
                      _item(
                        tokens,
                        AppIconType.chart,
                        l10n?.navInsights ?? 'Insights',
                        2,
                      ),
                      _item(
                        tokens,
                        AppIconType.users,
                        l10n?.navFamily ?? 'Family',
                        3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                button: true,
                label: l10n?.navScanLabel ?? 'Scan a prescription',
                child: ScanCapsuleButton(onTap: onScan),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    MediRemThemeTokens tokens,
    AppIconType icon,
    String label,
    int index,
  ) {
    final bool active = index == currentIndex;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: () => onSelect(index),
          child: SizedBox(
            height: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppIcon(
                  icon,
                  size: 22,
                  color: active ? tokens.ink : tokens.mute,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: AppTypography.micro(tokens).copyWith(
                    color: active ? tokens.ink : tokens.mute,
                    letterSpacing: 0.2,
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
