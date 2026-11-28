import 'package:flutter/material.dart';

/// Pill colors and raw hex constants specified in MEDIREM_SPEC.md.
class AppColors {
  AppColors._();

  // 7 medicine pill colors (user-pickable per medicine)
  static const Color pillCream = Color(0xFFEDE7D6);
  static const Color pillAmber = Color(0xFFE8A33D);
  static const Color pillBlue = Color(0xFF4F7CAC);
  static const Color pillRose = Color(0xFFE27D8F);
  static const Color pillGreen = Color(0xFF7DB36B);
  static const Color pillLime = Color(0xFFC9C34A);
  static const Color pillLilac = Color(0xFFB493D9);

  static const List<Color> pillPalette = <Color>[
    pillCream,
    pillAmber,
    pillBlue,
    pillRose,
    pillGreen,
    pillLime,
    pillLilac,
  ];

  static const Map<String, Color> pillColorNames = <String, Color>{
    'Cream': pillCream,
    'Amber': pillAmber,
    'Blue': pillBlue,
    'Rose': pillRose,
    'Green': pillGreen,
    'Lime': pillLime,
    'Lilac': pillLilac,
  };
}
