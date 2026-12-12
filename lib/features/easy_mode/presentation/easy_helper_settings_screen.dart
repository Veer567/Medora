import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../today/application/today_providers.dart';
import '../application/easy_mode_providers.dart';

/// PIN-protected Helper Settings screen reached from Easy mode -> Help ->
/// "For helpers" (MEDIREM_SPEC.md §3.27).
class EasyHelperSettingsScreen extends ConsumerWidget {
  const EasyHelperSettingsScreen({super.key});

  void _backToEasy(BuildContext context, WidgetRef ref) {
    ref.read(easyHelperUnlockProvider.notifier).lock();
    context.go('/today');
  }

  Future<void> _confirmTurnOff(BuildContext context, WidgetRef ref) async {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          backgroundColor: tokens.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            side: BorderSide(color: tokens.line, width: tokens.borderWidth),
          ),
          title: Text(
            l10n.easyTurnOffTitle,
            style: AppTypography.serifHeader(tokens),
          ),
          content: Text(
            l10n.easyTurnOffBody,
            style: AppTypography.body(tokens),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.easyWizardCancel),
            ),
            AppButton(
              text: l10n.easyTurnOffConfirm,
              variant: AppButtonVariant.danger,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    await ref
        .read(settingsRepositoryProvider)
        .setEasyModeConfig(enabled: false);
    ref.read(easyHelperUnlockProvider.notifier).lock();
    ref.read(easyLastTakenProvider.notifier).clear();
    try {
      await ref.read(notificationServiceProvider).reconcileAll();
    } catch (_) {}
    if (context.mounted) {
      context.go('/today');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final String helperName = (settings?.easyHelperName ?? '').trim();
    final String helperPhone = (settings?.easyHelperPhone ?? '').trim();
    final bool autoRead = settings?.easyAutoReadAloud ?? false;

    final String helperSummary = helperName.isNotEmpty
        ? l10n.easyModeHelperSummary(helperName, helperPhone)
        : l10n.easyModeHelperNotSet;

    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (didPop) {
          ref.read(easyHelperUnlockProvider.notifier).lock();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.bg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Row(
                      children: <Widget>[
                        Semantics(
                          button: true,
                          label: l10n.actionBack,
                          child: InkWell(
                            onTap: () => _backToEasy(context, ref),
                            borderRadius: BorderRadius.circular(
                              tokens.radiusButton,
                            ),
                            child: Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: tokens.card,
                                border: Border.all(
                                  color: tokens.line,
                                  width: tokens.borderWidth,
                                ),
                              ),
                              child: AppIcon(
                                AppIconType.back,
                                color: tokens.ink,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.easyModeTitle,
                            style: AppTypography.serifHeader(
                              tokens,
                            ).copyWith(fontSize: 24),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusCard,
                            ),
                            border: Border.all(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.easyModeIsOnCardTitle,
                                style: AppTypography.bodyBold(tokens),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                helperSummary,
                                style: AppTypography.small(tokens),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusCard,
                            ),
                            border: Border.all(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  l10n.easyAutoReadAloudTitle,
                                  style: AppTypography.body(tokens),
                                ),
                              ),
                              Semantics(
                                label: l10n.easyAutoReadAloudTitle,
                                toggled: autoRead,
                                child: Switch(
                                  value: autoRead,
                                  activeTrackColor: tokens.ink,
                                  activeThumbColor: tokens.on,
                                  onChanged: (bool value) {
                                    unawaited(
                                      ref
                                          .read(settingsRepositoryProvider)
                                          .setEasyModeConfig(
                                            autoReadAloud: value,
                                          ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusCard,
                            ),
                            border: Border.all(
                              color: tokens.line,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Column(
                            children: <Widget>[
                              _HelperRow(
                                label: l10n.easyChangeHelperContact,
                                onTap: () => context.push('/easy-setup?edit=1'),
                              ),
                              Divider(height: 1, color: tokens.line),
                              _HelperRow(
                                label: l10n.easyTestFullScreenReminder,
                                onTap: () {
                                  ref
                                      .read(easyReminderLaunchProvider.notifier)
                                      .openForEpoch(null, isTest: true);
                                  context.push('/easy-reminder');
                                },
                              ),
                              Divider(height: 1, color: tokens.line),
                              _HelperRow(
                                label: l10n.easyBackToEasyMode,
                                onTap: () => _backToEasy(context, ref),
                              ),
                              Divider(height: 1, color: tokens.line),
                              _HelperRow(
                                label: l10n.easyTurnOffButton,
                                color: tokens.miss,
                                onTap: () => _confirmTurnOff(context, ref),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HelperRow extends StatelessWidget {
  const _HelperRow({required this.label, required this.onTap, this.color});

  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.bodyBold(
                      tokens,
                    ).copyWith(color: color ?? tokens.ink),
                  ),
                ),
                AppIcon(
                  AppIconType.chevron,
                  size: 18,
                  color: color ?? tokens.mute,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
