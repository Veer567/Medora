import 'package:flutter/material.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/repositories/slot_calculator.dart';

/// "When did you take it?" / "When did you take them?" sheet (spec §3.13 /
/// §3.20 / §3.21). Returns the chosen instant (on the dose's logical day and
/// not in the future) or null if cancelled.
Future<DateTime?> showTakenEarlierSheet(
  BuildContext context, {
  required String subjectLabel,
  required DateTime plannedAt,
  required DateTime now,
  int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  TimeFormatPreference timeFormat = TimeFormatPreference.system,
  String titleText = 'When did you take it?',
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _TakenEarlierSheet(
      subjectLabel: subjectLabel,
      plannedAt: plannedAt,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timeFormat,
      titleText: titleText,
    ),
  );
}

class _TakenEarlierSheet extends StatefulWidget {
  const _TakenEarlierSheet({
    required this.subjectLabel,
    required this.plannedAt,
    required this.now,
    required this.dayStartMinutes,
    required this.timeFormat,
    required this.titleText,
  });

  final String subjectLabel;
  final DateTime plannedAt;
  final DateTime now;
  final int dayStartMinutes;
  final TimeFormatPreference timeFormat;
  final String titleText;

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
    final DateTime logicalDay = SlotCalculator.logicalDateOf(
      widget.now,
      dayStartMinutes: widget.dayStartMinutes,
    );
    final DateTime candidate = SlotCalculator.resolvePlannedDateTime(
      logicalDay,
      t.hour,
      t.minute,
      dayStartMinutes: widget.dayStartMinutes,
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
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final String plannedLabel = TimeFormatter.formatTime(
      widget.plannedAt,
      preference: widget.timeFormat,
      systemUses24Hour: sys24,
    );
    final String selectedLabel = TimeFormatter.formatTime(
      _selected,
      preference: widget.timeFormat,
      systemUses24Hour: sys24,
    );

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
            Text(widget.titleText, style: AppTypography.serifHeader(tokens)),
            const SizedBox(height: 6),
            Text(
              '${widget.subjectLabel} · planned $plannedLabel',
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
                    Text(selectedLabel, style: AppTypography.bodyBold(tokens)),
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
