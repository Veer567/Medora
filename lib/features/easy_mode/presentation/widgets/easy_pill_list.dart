import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../../today/application/today_view_model.dart';

/// Shared pill row list for Easy mode (Spec §3.27).
/// Always identifies every medicine by name, colour, and shape (never colour
/// alone) and wraps cleanly at 200% text scale on a 360 dp phone.
class EasyPillList extends StatelessWidget {
  const EasyPillList({super.key, required this.doses, this.big = false});

  final List<DoseVm> doses;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final double scale = big ? 1.65 : 1.35;
    final double nameSize = big ? 22 : 19;
    final double detailSize = big ? 18 : 16;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < doses.length; i++) ...<Widget>[
          if (i > 0) Divider(height: 16, color: tokens.line),
          Semantics(
            label:
                '${doses[i].medicine.name}, ${doses[i].medicine.shape}, ${formatAmount(doses[i].dose.amount)} ${unitLabel(doses[i].dose.amount, doses[i].medicine.unit)}',
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    width: big ? 64 : 54,
                    child: Center(
                      child: PillView(
                        color: colorFromHex(doses[i].medicine.colorHex),
                        shape: PillShape.fromString(doses[i].medicine.shape),
                        scale: scale,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          doses[i].medicine.strength.trim().isEmpty
                              ? doses[i].medicine.name
                              : '${doses[i].medicine.name} ${doses[i].medicine.strength}',
                          style: AppTypography.bodyBold(
                            tokens,
                          ).copyWith(fontSize: nameSize, height: 1.2),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _subtitleFor(doses[i]),
                          style: AppTypography.body(tokens).copyWith(
                            fontSize: detailSize,
                            color: tokens.mute,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _subtitleFor(DoseVm vm) {
    final String base =
        '${formatAmount(vm.dose.amount)} ${unitLabel(vm.dose.amount, vm.medicine.unit)}';
    final String note = vm.medicine.instructions.trim();
    return note.isEmpty ? base : '$base · $note';
  }
}

enum EasyButtonStyle { primary, soft, danger }

/// Large high-contrast Easy mode button meeting Spec §3.27 target rules
/// (`>= 56` dp, `>= 72` dp for "I took it"). Zero hidden gestures.
class EasyActionButton extends StatelessWidget {
  const EasyActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.minHeight = 60,
    this.style = EasyButtonStyle.primary,
    this.fontSize = 19,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final double minHeight;
  final EasyButtonStyle style;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final Color bg;
    final Color fg;
    final BorderSide? side;

    switch (style) {
      case EasyButtonStyle.primary:
        bg = onPressed != null ? tokens.ink : tokens.line;
        fg = tokens.on;
        side = null;
        break;
      case EasyButtonStyle.soft:
        bg = Color.alphaBlend(tokens.ink.withValues(alpha: 0.08), tokens.card);
        fg = tokens.ink;
        side = BorderSide(color: tokens.line, width: tokens.borderWidth);
        break;
      case EasyButtonStyle.danger:
        bg = onPressed != null ? tokens.miss : tokens.line;
        fg = tokens.on;
        side = null;
        break;
    }

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusButton),
          side: side ?? BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: minHeight,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    icon!,
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyBold(
                        tokens,
                      ).copyWith(color: fg, fontSize: fontSize, height: 1.2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
