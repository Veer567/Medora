import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/app_localizations_en.dart';
import '../../data/family_models.dart';
import '../../data/family_repository.dart';

/// Shared helper to sign in with Google and show a friendly error if aborted.
Future<AccountSession?> performGoogleSignIn(
  BuildContext context,
  WidgetRef ref,
) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  try {
    final AccountSession? session = await ref
        .read(familyGatewayProvider)
        .signInWithGoogle();
    if (session == null && context.mounted) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Google Sign-In is unavailable or was cancelled.'),
          ),
        );
    }
    return session;
  } catch (_) {
    if (context.mounted) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not sign in right now. Please try again.'),
          ),
        );
    }
    return null;
  }
}

/// Account card inside Settings home (Spec §3.11 & §3.17).
class SettingsAccountSection extends ConsumerStatefulWidget {
  const SettingsAccountSection({super.key});

  @override
  ConsumerState<SettingsAccountSection> createState() =>
      _SettingsAccountSectionState();
}

class _SettingsAccountSectionState
    extends ConsumerState<SettingsAccountSection> {
  bool _signingIn = false;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizationsEn();
    final AccountSession? session = ref.watch(accountSessionProvider).value;

    if (session == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.guestTitle, style: AppTypography.bodyBold(tokens)),
          const SizedBox(height: 4),
          Text(l10n.guestBody, style: AppTypography.small(tokens)),
          const SizedBox(height: 12),
          AppButton(
            text: _signingIn ? l10n.signingIn : l10n.signInWithGoogle,
            isFullWidth: true,
            onPressed: _signingIn
                ? null
                : () async {
                    setState(() => _signingIn = true);
                    try {
                      await performGoogleSignIn(context, ref);
                    } finally {
                      if (mounted) setState(() => _signingIn = false);
                    }
                  },
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    session.displayName,
                    style: AppTypography.bodyBold(tokens),
                  ),
                  if (session.email.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(session.email, style: AppTypography.small(tokens)),
                  ],
                ],
              ),
            ),
            StatusTag.ok(l10n.signedInTag),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton(
                text: 'Sign out',
                variant: AppButtonVariant.soft,
                onPressed: () => showSignOutSheet(context, ref),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                text: 'Delete account',
                variant: AppButtonVariant.soft,
                onPressed: () => showDeleteAccountSheet(context, ref),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Future<void> showSignOutSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final MediRemThemeTokens tokens = sheetContext.tokens;
      return SafeArea(
        top: false,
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('Sign out?', style: AppTypography.serifHeader(tokens)),
              const SizedBox(height: 6),
              Text(
                'Your tray stays on this phone. Family links stop syncing until you sign in again.',
                style: AppTypography.body(tokens),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      text: 'Cancel',
                      variant: AppButtonVariant.soft,
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      text: 'Sign out',
                      onPressed: () async {
                        await ref.read(familyGatewayProvider).signOut();
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> showDeleteAccountSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) => const _DeleteAccountSheet(),
  );
}

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet();

  @override
  ConsumerState<_DeleteAccountSheet> createState() =>
      _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  final TextEditingController _confirmCtrl = TextEditingController();
  bool _deleting = false;
  String? _errorText;

  @override
  void dispose() {
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bool canDelete = _confirmCtrl.text.trim() == 'DELETE' && !_deleting;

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
                  'Delete account forever',
                  style: AppTypography.serifHeader(tokens),
                ),
                const SizedBox(height: 8),
                Text(
                  'This permanently deletes your account, family links, synced status, and push tokens from the cloud, and cannot be undone. Linked family members will be told the link ended.',
                  style: AppTypography.body(tokens),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your medicines, dose history, and saved local backups stay on this phone.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _confirmCtrl,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (_) => setState(() => _errorText = null),
                  decoration: InputDecoration(
                    labelText: 'Type DELETE to confirm',
                    errorText: _errorText,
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
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppButton(
                        text: 'Cancel',
                        variant: AppButtonVariant.soft,
                        onPressed: _deleting
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        text: _deleting ? 'Deleting...' : 'Delete account',
                        variant: AppButtonVariant.danger,
                        onPressed: canDelete ? _delete : null,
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

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _errorText = null;
    });
    final DeleteAccountResult res = await ref
        .read(familyGatewayProvider)
        .deleteAccountAndCloudData();
    if (!mounted) return;
    if (res.deleted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Account and cloud data deleted. Local tray kept.'),
          ),
        );
    } else {
      setState(() {
        _deleting = false;
        _errorText = res.message ?? 'Could not delete account right now.';
      });
    }
  }
}
