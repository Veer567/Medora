import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/medirem_theme_tokens.dart';
import 'app_icons.dart';

/// ScanCapsuleButton is the signature central scan button per MEDIREM_SPEC.md:
/// - 76x52 pill capsule (amber left half, ink right half)
/// - Raised 22 px above the bottom navigation bar
/// - 4 px card-coloured outline
/// - White scan icon
class ScanCapsuleButton extends StatelessWidget {
  const ScanCapsuleButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 76.0,
        height: 52.0,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26.0),
          border: Border.all(color: tokens.card, width: 4.0),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.0),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              // Two-tone background: amber left half, ink right half
              Row(
                children: <Widget>[
                  Expanded(child: Container(color: AppColors.pillAmber)),
                  Expanded(child: Container(color: tokens.ink)),
                ],
              ),
              // Center scan icon (white)
              const Center(
                child: AppIcon(
                  AppIconType.scan,
                  size: 26.0,
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
