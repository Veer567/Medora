import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Parses a `#RRGGBB` (or `RRGGBB`) medicine colour hex into a [Color].
/// Falls back to a neutral pill colour on malformed input.
Color colorFromHex(String hex) {
  String h = hex.replaceAll('#', '').trim();
  if (h.length == 6) {
    h = 'FF$h';
  }
  final int? value = int.tryParse(h, radix: 16);
  return value == null ? AppColors.pillCream : Color(value);
}
