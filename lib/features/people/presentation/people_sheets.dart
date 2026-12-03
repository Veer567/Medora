import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../data/repositories/person_repository.dart';
import '../../today/application/today_providers.dart';

/// Shows the bottom sheet to add a new profile or rename an existing one
/// (Spec §3.16: max 24 chars, markup stripped, max 6 people).
Future<bool> showAddOrRenamePersonSheet(
  BuildContext context,
  WidgetRef ref, {
  Person? editing,
}) async {
  final bool? changed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext ctx) => _PersonFormSheet(ref: ref, editing: editing),
  );
  return changed ?? false;
}

class _PersonFormSheet extends StatefulWidget {
  const _PersonFormSheet({required this.ref, this.editing});

  final WidgetRef ref;
  final Person? editing;

  @override
  State<_PersonFormSheet> createState() => _PersonFormSheetState();
}

class _PersonFormSheetState extends State<_PersonFormSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.editing?.name ?? '',
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final String clean = PersonRepository.sanitizeName(_controller.text);
    if (clean.isEmpty) {
      setState(() => _error = 'Type a name first.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final PersonRepository repo = widget.ref.read(personRepositoryProvider);
      if (widget.editing != null) {
        await repo.renamePerson(widget.editing!.id, clean);
        if (!mounted) return;
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(const SnackBar(content: Text('Renamed')));
      } else {
        final int newId = await repo.addPerson(clean);
        widget.ref.read(selectedPersonProvider.notifier).select(newId);
        if (!mounted) return;
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text('$clean added. Add their first medicine.')),
          );
      }
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Could not save that name.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bool isEdit = widget.editing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            isEdit ? 'Rename person' : 'Add a person',
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 6),
          Text(
            isEdit
                ? 'Their reminders ring on this phone, labelled with their name.'
                : 'Add someone whose medicines you look after on this phone, like a parent. Their reminders ring on this phone, labelled with their name.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            maxLength: PersonRepository.maxNameLength,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.body(tokens),
            decoration: InputDecoration(
              hintText: 'Name, for example Mom',
              errorText: _error,
              filled: true,
              fillColor: tokens.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                borderSide: BorderSide(
                  color: tokens.line,
                  width: tokens.borderWidth,
                ),
              ),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: isEdit ? 'Save' : 'Add person',
                  onPressed: _saving ? null : _submit,
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Confirmation sheet before deleting a non-owner profile, its medicines,
/// doses, and reminders (Spec §3.16).
Future<bool> showRemovePersonConfirmSheet(
  BuildContext context,
  WidgetRef ref,
  Person person,
) async {
  final tokens = context.tokens;
  final bool? confirmed = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (BuildContext ctx) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Remove ${person.name}?',
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 8),
          Text(
            'Their medicines and history on this phone will be deleted, and their reminders will stop. Back up first if you want to keep a copy.',
            style: AppTypography.body(tokens),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: 'Remove',
                  variant: AppButtonVariant.danger,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  if (confirmed != true) {
    return false;
  }

  final DateTime now = ref.read(clockProvider)();
  await ref
      .read(medicineLifecycleServiceProvider)
      .removePerson(person.id, now: now);
  if (ref.read(selectedPersonProvider) == person.id) {
    ref.read(selectedPersonProvider.notifier).select(1);
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text('${person.name} removed')));
  }
  return true;
}
