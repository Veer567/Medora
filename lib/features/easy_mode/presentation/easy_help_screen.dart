import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../data/database/app_database.dart';
import '../../../l10n/app_localizations.dart';
import '../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../today/application/today_providers.dart';
import '../../today/application/today_view_model.dart';
import '../application/easy_mode_providers.dart';
import '../data/tts_service.dart';
import 'widgets/easy_pill_list.dart';
import 'widgets/helper_pin_sheet.dart';

/// Easy mode Help tab (MEDIREM_SPEC.md §3.27).
/// Huge "Call {helper}", "Read today's pills aloud", and "For helpers" (PIN).
class EasyHelpScreen extends ConsumerStatefulWidget {
  const EasyHelpScreen({super.key});

  @override
  ConsumerState<EasyHelpScreen> createState() => _EasyHelpScreenState();
}

class _EasyHelpScreenState extends ConsumerState<EasyHelpScreen> {
  String? _statusMessage;
  bool _readingAloud = false;

  Future<void> _callHelper(String phone, String fallbackLabel) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool ok = await callPhoneNumber(
      ref.read(externalLinksGatewayProvider),
      phone,
    );
    if (!ok && mounted) {
      setState(() {
        _statusMessage = l10n.easyCallUnavailable(
          phone.isEmpty ? fallbackLabel : phone,
        );
      });
    } else if (mounted && _statusMessage != null) {
      setState(() => _statusMessage = null);
    }
  }

  Future<void> _readAloud() async {
    final AppLocalizations l10n = pharmacyL10n(context);
    final EasyOwnerTodayState? easyState = ref.read(easyOwnerTodayProvider);
    final TimeFormatPreference timePref = ref.read(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final String appLangCode = ref.read(appLanguageProvider).code;

    final DoseGroupVm? target = easyState?.nextPendingGroup;
    final String speechText = buildEasyPillsSpeechText(
      nextGroup: target?.doses ?? const <DoseVm>[],
      allDone: target == null,
      l10n: l10n,
      timePreference: timePref,
      systemUses24Hour: sys24,
    );

    setState(() {
      _readingAloud = true;
      _statusMessage = speechText;
    });

    await ref
        .read(ttsGatewayProvider)
        .speak(speechText, appLanguageCode: appLangCode);
  }

  Future<void> _stopAloud() async {
    await ref.read(ttsGatewayProvider).stop();
    if (mounted) {
      setState(() => _readingAloud = false);
    }
  }

  Future<void> _openHelperSettings() async {
    final bool ok = await showHelperPinSheet(context, ref);
    if (!ok || !mounted) return;
    ref.read(easyHelperUnlockProvider.notifier).unlock();
    unawaited(context.push('/easy-helper'));
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final String helperName = (settings?.easyHelperName ?? '').trim().isNotEmpty
        ? settings!.easyHelperName!.trim()
        : l10n.easyHelpYourFamily;
    final String helperPhone = (settings?.easyHelperPhone ?? '').trim();

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 32),
          children: <Widget>[
            Text(
              l10n.easyHelpTitle,
              style: AppTypography.serifHeader(
                tokens,
              ).copyWith(fontSize: 32, height: 1.15),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.easyHelpCallSub(helperName),
              style: AppTypography.body(
                tokens,
              ).copyWith(fontSize: 20, color: tokens.mute),
            ),
            const SizedBox(height: 22),
            EasyActionButton(
              label: l10n.easyCallHelperButton(helperName),
              minHeight: 68,
              fontSize: 21,
              icon: AppIcon(AppIconType.phone, size: 26, color: tokens.on),
              onPressed: () => _callHelper(helperPhone, helperName),
            ),
            const SizedBox(height: 14),
            EasyActionButton(
              label: l10n.easyReadAloudButton,
              minHeight: 64,
              fontSize: 19,
              style: EasyButtonStyle.soft,
              onPressed: _readAloud,
            ),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: tokens.card,
                  borderRadius: BorderRadius.circular(tokens.radiusCard),
                  border: Border.all(
                    color: tokens.line,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_readingAloud)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          l10n.easyReadingNow,
                          style: AppTypography.smallBold(
                            tokens,
                          ).copyWith(color: tokens.ok),
                        ),
                      ),
                    Text(
                      _statusMessage!,
                      style: AppTypography.body(tokens).copyWith(fontSize: 17),
                    ),
                    if (_readingAloud) ...<Widget>[
                      const SizedBox(height: 12),
                      EasyActionButton(
                        label: l10n.easyStopReading,
                        minHeight: 56,
                        style: EasyButtonStyle.soft,
                        onPressed: _stopAloud,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 44),
            Center(
              child: Semantics(
                button: true,
                label: l10n.easyForHelpersLink,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(120, 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    foregroundColor: tokens.mute,
                  ),
                  onPressed: _openHelperSettings,
                  child: Text(
                    l10n.easyForHelpersLink,
                    style: AppTypography.bodyBold(tokens).copyWith(
                      fontSize: 17,
                      color: tokens.mute,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
