import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/family_models.dart';
import '../../data/family_repository.dart';

Future<void> showCreateInviteSheet(
  BuildContext context, {
  required String creatorName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext _) => _CreateInviteSheet(creatorName: creatorName),
  );
}

class _CreateInviteSheet extends ConsumerStatefulWidget {
  const _CreateInviteSheet({required this.creatorName});

  final String creatorName;

  @override
  ConsumerState<_CreateInviteSheet> createState() => _CreateInviteSheetState();
}

class _CreateInviteSheetState extends ConsumerState<_CreateInviteSheet> {
  final TextEditingController _phoneCtrl = TextEditingController();
  bool _shareNames = false;
  bool _busy = false;
  FamilyInvite? _invite;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final FamilyInvite invite = await ref
          .read(familyGatewayProvider)
          .createInvite(
            creatorName: widget.creatorName,
            shareMedicineNames: _shareNames,
            creatorPhone: _phoneCtrl.text,
          );
      if (!mounted) return;
      setState(() {
        _invite = invite;
        _busy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not create invite code right now.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(tokens.radiusTray),
            ),
            border: Border(
              top: BorderSide(color: tokens.line, width: tokens.borderWidth),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Invite a family member',
                  style: AppTypography.serifHeader(tokens),
                ),
                const SizedBox(height: 6),
                Text(
                  'Share a temporary 24-hour code so someone caring for you can see when doses are logged.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 14),
                if (_invite == null) ...<Widget>[
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _shareNames,
                    onChanged: (bool v) => setState(() => _shareNames = v),
                    title: Text(
                      'Share medicine names',
                      style: AppTypography.bodyBold(tokens),
                    ),
                    subtitle: Text(
                      'Off by default. When off, family sees taken/missed status only.',
                      style: AppTypography.small(tokens),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Phone number for Call button (optional)',
                      filled: true,
                      fillColor: tokens.bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.radiusCompartment,
                        ),
                      ),
                    ),
                    style: AppTypography.body(tokens),
                  ),
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: AppTypography.small(
                        tokens,
                      ).copyWith(color: tokens.miss),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          text: 'Cancel',
                          variant: AppButtonVariant.soft,
                          onPressed: _busy
                              ? null
                              : () => Navigator.of(context).pop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          text: _busy ? 'Creating...' : 'Create invite code',
                          onPressed: _busy ? null : _generate,
                        ),
                      ),
                    ],
                  ),
                ] else ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: tokens.bg,
                      borderRadius: BorderRadius.circular(tokens.radiusCard),
                      border: Border.all(
                        color: tokens.ink,
                        width: tokens.selectedBorderWidth,
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(_invite!.code, style: AppTypography.title(tokens)),
                        const SizedBox(height: 4),
                        Text(
                          'Expires in 24 hours · You can revoke at any time.',
                          style: AppTypography.small(tokens),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: AppButton(
                          text: 'Copy code',
                          variant: AppButtonVariant.soft,
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: _invite!.code),
                            );
                            ScaffoldMessenger.of(context)
                              ..clearSnackBars()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text('Invite code copied'),
                                ),
                              );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppButton(
                          text: 'Share',
                          onPressed: () => SharePlus.instance.share(
                            ShareParams(
                              text:
                                  'Join my MediRem family link with invite code: ${_invite!.code}',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showAcceptInviteSheet(
  BuildContext context, {
  required String caregiverName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext _) =>
        _AcceptInviteSheet(caregiverName: caregiverName),
  );
}

class _AcceptInviteSheet extends ConsumerStatefulWidget {
  const _AcceptInviteSheet({required this.caregiverName});

  final String caregiverName;

  @override
  ConsumerState<_AcceptInviteSheet> createState() => _AcceptInviteSheetState();
}

class _AcceptInviteSheetState extends ConsumerState<_AcceptInviteSheet> {
  final TextEditingController _codeCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String clean = _codeCtrl.text.toUpperCase().replaceAll(
      RegExp(r'[^A-Z0-9]'),
      '',
    );
    if (clean.length < 6 || clean.length > 8) {
      setState(() => _error = 'Enter the 6-to-8 character invite code.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(familyGatewayProvider)
          .acceptInvite(code: clean, caregiverName: widget.caregiverName);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Family member linked')));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Invalid or expired invite code.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(tokens.radiusTray),
            ),
            border: Border(
              top: BorderSide(color: tokens.line, width: tokens.borderWidth),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'Enter invite code',
                  style: AppTypography.serifHeader(tokens),
                ),
                const SizedBox(height: 6),
                Text(
                  'Type the code your family member shared from their MediRem app.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 8,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                    labelText: 'Invite code',
                    hintText: 'e.g. AB4X7K',
                    errorText: _error,
                    counterText: '',
                    filled: true,
                    fillColor: tokens.bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        tokens.radiusCompartment,
                      ),
                    ),
                  ),
                  style: AppTypography.bodyBold(tokens),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        text: 'Cancel',
                        variant: AppButtonVariant.soft,
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        text: _busy ? 'Linking...' : 'Link family member',
                        onPressed: _busy ? null : _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
