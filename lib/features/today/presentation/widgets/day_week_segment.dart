import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../week/application/week_providers.dart';

/// Day | Week | Yesterday segmented control (spec §3.1, §3.2 & §3.21).
/// Yesterday day detail arrives in Phase 7.
class DayWeekSegment extends StatelessWidget {
  const DayWeekSegment({
    super.key,
    this.selected = TodayViewMode.day,
    this.onSelectMode,
    this.onYesterday,
  });

  final TodayViewMode selected;
  final ValueChanged<TodayViewMode>? onSelectMode;
  final VoidCallback? onYesterday;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: tokens.tray,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: <Widget>[
          _modeButton(
            context,
            label: 'Day',
            semanticsLabel: 'Day view',
            isSelected: selected == TodayViewMode.day,
            onTap: () => onSelectMode?.call(TodayViewMode.day),
          ),
          _modeButton(
            context,
            label: 'Week',
            semanticsLabel: 'Week view',
            isSelected: selected == TodayViewMode.week,
            onTap: () => onSelectMode?.call(TodayViewMode.week),
          ),
          Expanded(
            child: Semantics(
              button: true,
              label: 'Yesterday',
              child: InkWell(
                borderRadius: BorderRadius.circular(99),
                onTap: onYesterday,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  alignment: Alignment.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Yesterday',
                      style: AppTypography.bodyBold(
                        tokens,
                      ).copyWith(color: tokens.mute),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton(
    BuildContext context, {
    required String label,
    required String semanticsLabel,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final tokens = context.tokens;
    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: semanticsLabel,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            decoration: isSelected
                ? BoxDecoration(
                    color: tokens.ink,
                    borderRadius: BorderRadius.circular(99),
                  )
                : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTypography.bodyBold(
                  tokens,
                ).copyWith(color: isSelected ? tokens.on : tokens.mute),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
