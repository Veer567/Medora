import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icons.dart';

/// Non-blocking banner shown when exact alarms are denied. Reminders still fire
/// via inexact-while-idle scheduling, which the OS may delay. Tapping the
/// action opens the system "Alarms & reminders" page.
class ExactAlarmBanner extends StatelessWidget {
  const ExactAlarmBanner({super.key, required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      container: true,
      label:
          'Exact alarms are off. Reminders may arrive a little late until you '
          'allow exact alarms.',
      child: AppCard(
        borderType: AppCardBorderType.warn,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppIcon(AppIconType.alert, size: 18, color: tokens.soon),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Reminders may arrive late',
                    style: AppTypography.bodyBold(tokens),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Android is not allowing exact alarms, so reminders use a '
              'battery-friendly fallback that can run a few minutes late. '
              'Allow exact alarms for on-time reminders.',
              style: AppTypography.small(tokens),
            ),
            const SizedBox(height: 12),
            AppButton(
              text: 'Allow exact alarms',
              variant: AppButtonVariant.soft,
              onPressed: onAllow,
            ),
          ],
        ),
      ),
    );
  }
}
