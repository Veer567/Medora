import 'package:flutter/material.dart';

import '../../shell/presentation/widgets/coming_soon.dart';

// Replaced by the real Medicines list + add/edit form in Phase 5.
class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Medicines',
      phaseNote: 'Arrives in Phase 5 (Medicines, onboarding, settings)',
    );
  }
}
