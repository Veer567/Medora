import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../application/today_view_model.dart';

/// "When did you take it?" sheet (spec §3.13). Returns the chosen time (today,
/// not in the future) or null if cancelled.
Future<DateTime?> showTakenEarlierSheet(
  BuildContext context, {
  required String medicineName,
  required DateTime plannedAt,
  required DateTime now,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _TakenEarlierSheet(
      medicineName: medicineName,
      plannedAt: plannedAt,
      now: now,
    ),
  );
}

class _TakenEarlierSheet extends StatefulWidget {
  const _TakenEarlierSheet({
    required this.medicineName,
    required this.plannedAt,
    required this.now,
  });

  final String medicineName;
  final DateTime plannedAt;
  final DateTime now;

  @override
  State<_TakenEarlierSheet> createState() => _TakenEarlierSheetState();
}

class _TakenEarlierSheetState extends State<_TakenEarlierSheet> {
  late DateTime _selected = widget.plannedAt.isAfter(widget.now)
      ? widget.now
      : widget.plannedAt;
  String? _error;

  Future<void> _pick() async {
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selected),
    );
    if (t == null) {
      return;
    }
    final DateTime candidate = DateTime(
      widget.now.year,
      widget.now.month,
      widget.now.day,
      t.hour,
      t.minute,
    );
    setState(() {
      if (candidate.isAfter(widget.now)) {
        _error = 'That time hasn\'t happened yet.';
      } else {
        _selected = candidate;
        _error = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tokens.card,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'When did you take it?',
              style: AppTypography.serifHeader(tokens),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.medicineName} · planned ${formatClockTime(widget.plannedAt)}',
              style: AppTypography.small(tokens),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _pick,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: tokens.bg,
                  borderRadius: BorderRadius.circular(tokens.radiusCard),
                  border: Border.all(
                    color: tokens.line,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      formatClockTime(_selected),
                      style: AppTypography.bodyBold(tokens),
                    ),
                    Text('Change', style: AppTypography.small(tokens)),
                  ],
                ),
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: AppTypography.small(tokens).copyWith(color: tokens.miss),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Save',
                    onPressed: () => Navigator.of(context).pop(_selected),
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  text: 'Cancel',
                  variant: AppButtonVariant.soft,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
