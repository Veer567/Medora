import 'package:flutter/material.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../application/today_view_model.dart';
import 'compartment_view.dart';

/// The four-compartment tray container (spec §3.1 & §3.24):
/// - 4 columns by default
/// - 2 x 2 grid when the effective text scale is 1.3 or more.
class MedicationTray extends StatelessWidget {
  const MedicationTray({
    super.key,
    required this.view,
    required this.selectedSlot,
    required this.reducedMotion,
    required this.onSelect,
    required this.onSlotBecameDone,
    this.timeFormat = TimeFormatPreference.system,
  });

  final TodayView view;
  final int selectedSlot;
  final bool reducedMotion;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onSlotBecameDone;
  final TimeFormatPreference timeFormat;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final double scale = MediaQuery.textScalerOf(context).scale(1.0);
    final bool twoByTwo = scale >= 1.3;
    final double cellHeight = twoByTwo ? 170 : 178;

    Widget cell(int i) => Expanded(
      child: CompartmentView(
        slot: view.slots[i],
        selected: i == selectedSlot,
        isCurrent: i == view.currentSlot,
        reducedMotion: reducedMotion,
        timeFormat: timeFormat,
        height: cellHeight,
        onTap: () => onSelect(i),
        onBecameDone: () => onSlotBecameDone(i),
      ),
    );

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 16, 14, 0),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tokens.tray,
          borderRadius: BorderRadius.circular(tokens.radiusTray),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: twoByTwo
            ? Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      cell(0),
                      const SizedBox(width: 6),
                      cell(1),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      cell(2),
                      const SizedBox(width: 6),
                      cell(3),
                    ],
                  ),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (int i = 0; i < 4; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 6),
                    cell(i),
                  ],
                ],
              ),
      ),
    );
  }
}
