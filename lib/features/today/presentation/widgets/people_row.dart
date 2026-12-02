import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../data/database/app_database.dart';
import '../../application/today_providers.dart';

/// Row of person chips under the header (spec §3.16). Switching re-scopes the
/// whole screen. Add/rename/remove flows arrive in Phase 5.
class PeopleRow extends ConsumerWidget {
  const PeopleRow({super.key, required this.onAddPerson});

  final VoidCallback onAddPerson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? <Person>[];
    final int selected = ref.watch(selectedPersonProvider);
    if (persons.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        children: <Widget>[
          for (final Person p in persons)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _chip(
                context,
                tokens,
                label: p.name,
                initial: p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                selected: p.id == selected,
                onTap: () =>
                    ref.read(selectedPersonProvider.notifier).select(p.id),
              ),
            ),
          _addChip(context, tokens),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    MediRemThemeTokens tokens, {
    required String label,
    required String initial,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      label: '$label\'s tray',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? tokens.ink : tokens.line,
              width: selected ? tokens.selectedBorderWidth : tokens.borderWidth,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.alphaBlend(
                    tokens.ink.withValues(alpha: 0.12),
                    tokens.card,
                  ),
                ),
                child: Text(
                  initial,
                  style: AppTypography.small(
                    tokens,
                  ).copyWith(fontWeight: FontWeight.w700, color: tokens.ink),
                ),
              ),
              const SizedBox(width: 8),
              Text(label, style: AppTypography.bodyBold(tokens)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _addChip(BuildContext context, MediRemThemeTokens tokens) {
    return Semantics(
      button: true,
      label: 'Add a person',
      child: GestureDetector(
        onTap: onAddPerson,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tokens.card,
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Text(
            '+',
            style: AppTypography.section(tokens).copyWith(color: tokens.mute),
          ),
        ),
      ),
    );
  }
}
