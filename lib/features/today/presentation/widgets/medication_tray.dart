import 'package:flutter/material.dart';

import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../application/today_view_model.dart';
import 'compartment_view.dart';

/// The four-compartment tray container (spec §3.1): radius 22, `tray` colour.
class MedicationTray extends StatelessWidget {
  const MedicationTray({
    super.key,
    required this.view,
    required this.selectedSlot,
    required this.reducedMotion,
    required this.onSelect,
    required this.onSlotBecameDone,
  });

  final TodayView view;
  final int selectedSlot;
  final bool reducedMotion;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onSlotBecameDone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: tokens.tray,
        borderRadius: BorderRadius.circular(tokens.radiusTray),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < 4; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: CompartmentView(
                slot: view.slots[i],
                selected: i == selectedSlot,
                isCurrent: i == view.currentSlot,
                reducedMotion: reducedMotion,
                onTap: () => onSelect(i),
                onBecameDone: () => onSlotBecameDone(i),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
