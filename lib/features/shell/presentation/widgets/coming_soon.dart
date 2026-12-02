import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_icons.dart';

/// Honest "arrives in a later phase" content — NO fake data or flows.
/// Used by not-yet-built tabs and actions. Each caller names the phase.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, required this.title, required this.phaseNote});

  final String title;

  /// e.g. "Arrives in Phase 5 (Medicines)".
  final String phaseNote;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(AppIconType.pill, size: 40, color: tokens.mute),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.serifHeader(tokens),
            ),
            const SizedBox(height: 8),
            Text(
              phaseNote,
              textAlign: TextAlign.center,
              style: AppTypography.small(tokens),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen placeholder for a not-yet-built tab.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.phaseNote,
  });

  final String title;
  final String phaseNote;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: ComingSoon(title: title, phaseNote: phaseNote),
      ),
    );
  }
}

/// Bottom-sheet placeholder for a not-yet-built action (add medicine, scan, add
/// person, settings bits, etc.). Honest — opens nothing real.
Future<void> showComingSoon(
  BuildContext context, {
  required String title,
  required String phaseNote,
}) {
  final tokens = context.tokens;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        decoration: BoxDecoration(
          color: tokens.card,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: ComingSoon(title: title, phaseNote: phaseNote),
      ),
    ),
  );
}
