import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/scan_capsule_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../easy_mode/application/easy_mode_providers.dart';
import '../../easy_mode/presentation/easy_help_screen.dart';
import '../../easy_mode/presentation/easy_home_screen.dart';
import '../../scan/presentation/widgets/scan_sheet.dart';
import '../../today/application/today_providers.dart';

/// Ensures [simpleModeProvider] text scaling applies once globally from
/// [MediRemApp] (covers Settings, Reminders, Pharmacies, and all pushed routes)
/// while still supporting standalone [AppShell] widget tests.
class SimpleModeTextScope extends InheritedWidget {
  const SimpleModeTextScope({super.key, required super.child});

  static bool isActiveAbove(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SimpleModeTextScope>() != null;

  @override
  bool updateShouldNotify(SimpleModeTextScope oldWidget) => false;

  static Widget apply(
    BuildContext context, {
    required bool simple,
    required Widget child,
  }) {
    if (isActiveAbove(context)) return child;
    final MediaQueryData mq = MediaQuery.of(context);
    final double currentScale = mq.textScaler.scale(1.0);
    return SimpleModeTextScope(
      child: MediaQuery(
        data: mq.copyWith(
          textScaler: simple
              ? TextScaler.linear(math.max(currentScale * 1.25, 1.25))
              : mq.textScaler,
        ),
        child: child,
      ),
    );
  }
}

/// The bottom-nav shell (spec §3): Today, Medicines, raised Scan capsule,
/// Insights, Family. When Easy mode (Spec §3.27) is on, switches strictly to
/// two 64 dp tabs (Today, Help) and hides every advanced tab and Scan button.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _easyTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bool simple = ref.watch(simpleModeProvider);
    final bool easyMode = ref.watch(easyModeEnabledProvider);

    ref.listen<bool>(easyModeEnabledProvider, (bool? prev, bool next) {
      if (prev != next && _easyTabIndex != 0) {
        setState(() => _easyTabIndex = 0);
      }
    });

    if (easyMode) {
      return Scaffold(
        backgroundColor: tokens.bg,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: IndexedStack(
              index: _easyTabIndex,
              children: const <Widget>[EasyHomeScreen(), EasyHelpScreen()],
            ),
          ),
        ),
        bottomNavigationBar: _EasyBottomBar(
          currentIndex: _easyTabIndex,
          onSelect: (int i) => setState(() => _easyTabIndex = i),
        ),
      );
    }

    return SimpleModeTextScope.apply(
      context,
      simple: simple,
      child: Scaffold(
        backgroundColor: tokens.bg,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: widget.navigationShell,
          ),
        ),
        bottomNavigationBar: _BottomBar(
          currentIndex: widget.navigationShell.currentIndex,
          onSelect: (int i) => widget.navigationShell.goBranch(
            i,
            initialLocation: i == widget.navigationShell.currentIndex,
          ),
          onScan: () => showScanSheet(context),
        ),
      ),
    );
  }
}

class _EasyBottomBar extends StatelessWidget {
  const _EasyBottomBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final AppLocalizations? l10n = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    final double inset = MediaQuery.of(context).padding.bottom;
    const double barHeight = 68;

    return Container(
      height: barHeight + inset,
      padding: EdgeInsets.only(bottom: inset),
      decoration: BoxDecoration(
        color: tokens.card,
        border: Border(
          top: BorderSide(color: tokens.line, width: tokens.borderWidth),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Row(
            children: <Widget>[
              _easyTab(
                tokens,
                icon: AppIconType.home,
                label: l10n?.easyNavToday ?? 'Today',
                index: 0,
              ),
              _easyTab(
                tokens,
                icon: AppIconType.phone,
                label: l10n?.easyNavHelp ?? 'Help',
                index: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _easyTab(
    MediRemThemeTokens tokens, {
    required AppIconType icon,
    required String label,
    required int index,
  }) {
    final bool active = index == currentIndex;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: () => onSelect(index),
          child: SizedBox(
            height: 68,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppIcon(
                  icon,
                  size: 28,
                  color: active ? tokens.ink : tokens.mute,
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: AppTypography.smallBold(tokens).copyWith(
                    color: active ? tokens.ink : tokens.mute,
                    fontSize: 15,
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
