import 'package:flutter/material.dart';

import '../../shell/presentation/widgets/coming_soon.dart';

// Replaced by the real Family (caregiver links, live status) in Phase 10.
class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Family',
      phaseNote: 'Arrives in Phase 10 (Firebase & family mode)',
    );
  }
}
