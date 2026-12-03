import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';

/// Day | Week | Yesterday segmented control (spec §3.1 & §3.21).
/// Week arrives in Phase 6; Yesterday day detail arrives in Phase 7.
class DayWeekSegment extends StatelessWidget {
  const DayWeekSegment({super.key, this.onYesterday});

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
          Expanded(
            child: Semantics(
              button: true,
              selected: true,
              label: 'Day view',
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.ink,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Day',
                    style: AppTypography.bodyBold(
                      tokens,
                    ).copyWith(color: tokens.on),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            // Week view arrives in Phase 6; shown disabled for now.
            child: Semantics(
              button: true,
              enabled: false,
              label: 'Week view, arrives in a later phase',
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Week',
                    style: AppTypography.bodyBold(
                      tokens,
                    ).copyWith(color: tokens.mute.withValues(alpha: 0.5)),
                  ),
                ),
              ),
            ),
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
}
