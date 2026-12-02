import 'package:flutter/material.dart';

import '../../shell/presentation/widgets/coming_soon.dart';

// Replaced by the real Insights (stats, 14-day grid, doctor PDF) in Phase 7.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Insights',
      phaseNote: 'Arrives in Phase 7 (Insights & doctor report)',
    );
  }
}
