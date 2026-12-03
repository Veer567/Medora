import 'package:flutter/material.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';

enum TimeZoneChangeChoice { followPhone, keepHome, decideLater }

/// One-time sheet surfaced when the phone's time zone changes and
/// `tzChangeMode == 'ask'` (MEDIREM_SPEC.md §3.25).
Future<TimeZoneChangeChoice?> showTimeZoneChangeSheet(
  BuildContext context, {
  required String homeZoneId,
  required String newZoneId,
  TimeFormatPreference timePreference = TimeFormatPreference.system,
}) {
  return showModalBottomSheet<TimeZoneChangeChoice>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _TimeZoneChangeSheet(
      homeZoneId: homeZoneId,
      newZoneId: newZoneId,
      timePreference: timePreference,
    ),
  );
}

class _TimeZoneChangeSheet extends StatelessWidget {
  const _TimeZoneChangeSheet({
    required this.homeZoneId,
    required this.newZoneId,
    required this.timePreference,
  });

  final String homeZoneId;
  final String newZoneId;
  final TimeFormatPreference timePreference;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final String eightAm = TimeFormatter.formatHm(
      '08:00',
      preference: timePreference,
      systemUses24Hour: sys24,
    );

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tokens.bg,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Your time zone changed',
              style: AppTypography.serifHeader(tokens),
            ),
            const SizedBox(height: 6),
            Text(
              'You are now on $newZoneId time. Your home time zone is $homeZoneId.',
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Same clock times here',
                    style: AppTypography.bodyBold(tokens),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$eightAm rings at $eightAm local time here.',
                    style: AppTypography.small(tokens),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Keep my home times',
                    style: AppTypography.bodyBold(tokens),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$eightAm stays anchored to $homeZoneId.',
                    style: AppTypography.small(tokens),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Medicines set to "Keep my home time" always stay on home time.',
              style: AppTypography.small(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Same clock times',
                    onPressed: () => Navigator.of(
                      context,
                    ).pop(TimeZoneChangeChoice.followPhone),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Keep home times',
                    variant: AppButtonVariant.soft,
                    onPressed: () => Navigator.of(
                      context,
                    ).pop(TimeZoneChangeChoice.keepHome),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                text: 'Decide later',
                variant: AppButtonVariant.soft,
                onPressed: () =>
                    Navigator.of(context).pop(TimeZoneChangeChoice.decideLater),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
