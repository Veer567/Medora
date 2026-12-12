import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../settings/presentation/widgets/legal_and_info_sheets.dart';
import '../../today/application/today_providers.dart';
import '../application/easy_mode_providers.dart';
import '../data/helper_pin_service.dart';
import 'widgets/easy_pill_list.dart';

/// 4-step helper setup wizard for Easy mode (MEDIREM_SPEC.md §3.27).
class EasyModeSetupScreen extends ConsumerStatefulWidget {
  const EasyModeSetupScreen({super.key, this.editContactOnly = false});

  final bool editContactOnly;

  @override
  ConsumerState<EasyModeSetupScreen> createState() =>
      _EasyModeSetupScreenState();
}

class _EasyModeSetupScreenState extends ConsumerState<EasyModeSetupScreen>
    with WidgetsBindingObserver {
  int _step = 0;
  bool _whoSimple = true;
  bool _notifyMissed = true;
  bool _prefilled = false;
  bool _saving = false;
  String? _errorMessage;

  ReminderHealthStatus _health = const ReminderHealthStatus();

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.editContactOnly) {
      _step = 1;
    }
    unawaited(_refreshHealth());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshHealth());
    }
  }

  Future<void> _refreshHealth() async {
    try {
      final ReminderHealthStatus status = await ref.read(
        reminderHealthCheckerProvider,
      )();
      if (mounted) {
        setState(() => _health = status);
      }
    } catch (_) {}
  }

  void _prefillIfNeeded(UserSetting? settings) {
    if (_prefilled || settings == null) return;
    _prefilled = true;
    if ((settings.easyHelperName ?? '').isNotEmpty) {
      _nameCtrl.text = settings.easyHelperName!;
    }
    if ((settings.easyHelperPhone ?? '').isNotEmpty) {
      _phoneCtrl.text = settings.easyHelperPhone!;
    }
    _notifyMissed = settings.easyNotifyHelperOnMissed;
  }

  String _sanitizedName() => PersonRepository.sanitizeName(_nameCtrl.text);

  String _sanitizedPhone() =>
      SettingsRepository.sanitizeHelperPhone(_phoneCtrl.text);

  Future<void> _handleNext() async {
    final AppLocalizations l10n = pharmacyL10n(context);
    setState(() => _errorMessage = null);

    if (_step == 0) {
      if (!_whoSimple) {
        if (mounted) {
          _closeWizard();
        }
        return;
      }
      setState(() => _step = 1);
      return;
    }

    if (_step == 1) {
      final String cleanName = _sanitizedName();
      final String cleanPhone = _sanitizedPhone();
      final String digitsOnly = cleanPhone.replaceAll(RegExp(r'\D'), '');
      if (cleanName.isEmpty) {
        setState(() => _errorMessage = l10n.easyWizardErrHelperName);
        return;
      }
      if (digitsOnly.length < 6) {
        setState(() => _errorMessage = l10n.easyWizardErrHelperPhone);
        return;
      }
      _nameCtrl.text = cleanName;
      _phoneCtrl.text = cleanPhone;

      if (widget.editContactOnly) {
        await _saveContactOnly(cleanName, cleanPhone);
        return;
      }
      setState(() => _step = 2);
      return;
    }

    if (_step == 2) {
      final String pin = _pinCtrl.text.trim();
      if (!HelperPinService.isValidPinFormat(pin)) {
        setState(() => _errorMessage = l10n.easyWizardErrPin);
        return;
      }
      await _refreshHealth();
      if (mounted) {
        setState(() => _step = 3);
      }
      return;
    }

    await _completeSetup();
  }

  Future<void> _saveContactOnly(String cleanName, String cleanPhone) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(settingsRepositoryProvider)
          .setEasyModeConfig(
            helperName: cleanName,
            helperPhone: cleanPhone,
            notifyHelperOnMissed: _notifyMissed,
          );
      if (mounted) {
        _closeWizard();
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _completeSetup() async {
    if (_saving) return;
    final AppLocalizations l10n = pharmacyL10n(context);
    final String cleanName = _sanitizedName();
    final String cleanPhone = _sanitizedPhone();
    final String pin = _pinCtrl.text.trim();
    if (cleanName.isEmpty) {
      setState(() {
        _step = 1;
        _errorMessage = l10n.easyWizardErrHelperName;
      });
      return;
    }
    if (cleanPhone.replaceAll(RegExp(r'\D'), '').length < 6) {
      setState(() {
        _step = 1;
        _errorMessage = l10n.easyWizardErrHelperPhone;
      });
      return;
    }
    if (!HelperPinService.isValidPinFormat(pin)) {
      setState(() {
        _step = 2;
        _errorMessage = l10n.easyWizardErrPin;
      });
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(helperPinServiceProvider).setPin(pin);
      await ref
          .read(settingsRepositoryProvider)
          .setEasyModeConfig(
            enabled: true,
            helperName: cleanName,
            helperPhone: cleanPhone,
            notifyHelperOnMissed: _notifyMissed,
          );
      ref.read(easyHelperUnlockProvider.notifier).lock();
      ref.read(easyLastTakenProvider.notifier).clear();
      try {
        await ref.read(notificationServiceProvider).reconcileAll();
      } catch (_) {}

      if (!mounted) return;
      final GoRouter? router = GoRouter.maybeOf(context);
      if (router != null) {
        router.go('/today');
      } else {
        await Navigator.maybeOf(context)?.maybePop(true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _closeWizard() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    _prefillIfNeeded(settings);

    final String primaryLabel = widget.editContactOnly
        ? l10n.easyWizardContinue
        : _step < 3
        ? l10n.easyWizardContinue
        : l10n.easyWizardTurnOn;

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Row(
                          children: <Widget>[
                            for (int i = 0; i < 4; i++) ...<Widget>[
                              if (i > 0) const SizedBox(width: 6),
                              Expanded(
                                child: Container(
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: i <= _step
                                        ? tokens.ink
                                        : tokens.line,
                                    borderRadius: BorderRadius.circular(
                                      tokens.radiusButton,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          foregroundColor: tokens.ink,
                        ),
                        onPressed: _saving ? null : _closeWizard,
                        child: Text(
                          l10n.easyWizardCancel,
                          style: AppTypography.bodyBold(tokens),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: switch (_step) {
                      0 => _buildStep1Who(tokens, l10n),
                      1 => _buildStep2Helper(tokens, l10n),
                      2 => _buildStep3Pin(tokens, l10n),
                      _ => _buildStep4Checks(tokens, l10n),
                    },
                  ),
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      _errorMessage!,
                      style: AppTypography.bodyBold(
                        tokens,
                      ).copyWith(color: tokens.miss),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(
                    children: <Widget>[
                      if (_step > 0 && !widget.editContactOnly) ...<Widget>[
                        Expanded(
                          flex: 2,
                          child: EasyActionButton(
                            label: l10n.actionBack,
                            minHeight: 56,
                            style: EasyButtonStyle.soft,
                            onPressed: _saving
                                ? null
                                : () => setState(() {
                                    _step--;
                                    _errorMessage = null;
                                  }),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        flex: 3,
                        child: EasyActionButton(
                          label: widget.editContactOnly
                              ? l10n.easyWizardContinue
                              : primaryLabel,
                          minHeight: 56,
                          onPressed: _saving ? null : _handleNext,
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
    );
  }

  Widget _buildStep1Who(MediRemThemeTokens tokens, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.easyWizardStep1Title,
          style: AppTypography.serifHeader(tokens).copyWith(fontSize: 28),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.easyWizardStep1Body,
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 20),
        _ChoiceCard(
          title: l10n.easyWizardWhoMe,
          subtitle: l10n.easyWizardWhoMeDesc,
          selected: !_whoSimple,
          onTap: () => setState(() {
            _whoSimple = false;
            _errorMessage = null;
          }),
        ),
        const SizedBox(height: 12),
        _ChoiceCard(
          title: l10n.easyWizardWhoSimple,
          subtitle: l10n.easyWizardWhoSimpleDesc,
          selected: _whoSimple,
          onTap: () => setState(() {
            _whoSimple = true;
            _errorMessage = null;
          }),
        ),
      ],
    );
  }

  Widget _buildStep2Helper(MediRemThemeTokens tokens, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.easyWizardStep2Title,
          style: AppTypography.serifHeader(tokens).copyWith(fontSize: 28),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.easyWizardStep2Body,
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _nameCtrl,
          maxLength: PersonRepository.maxNameLength,
          textCapitalization: TextCapitalization.words,
          style: AppTypography.body(tokens),
          decoration: InputDecoration(
            labelText: l10n.easyWizardHelperNameLabel,
            hintText: l10n.easyWizardHelperNameHint,
            counterText: '',
            filled: true,
            fillColor: tokens.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusCompartment),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phoneCtrl,
          maxLength: 20,
          keyboardType: TextInputType.phone,
          style: AppTypography.body(tokens),
          decoration: InputDecoration(
            labelText: l10n.easyWizardHelperPhoneLabel,
            hintText: l10n.easyWizardHelperPhoneHint,
            counterText: '',
            filled: true,
            fillColor: tokens.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusCompartment),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.easyWizardMissedAlertTitle,
                      style: AppTypography.bodyBold(tokens),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.easyWizardMissedAlertSub,
                      style: AppTypography.small(tokens),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: l10n.easyWizardMissedAlertTitle,
                toggled: _notifyMissed,
                child: Switch(
                  value: _notifyMissed,
                  activeTrackColor: tokens.ink,
                  activeThumbColor: tokens.on,
                  onChanged: (bool v) => setState(() => _notifyMissed = v),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Pin(MediRemThemeTokens tokens, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.easyWizardStep3Title,
          style: AppTypography.serifHeader(tokens).copyWith(fontSize: 28),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.easyWizardStep3Body,
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          maxLength: 4,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: AppTypography.bodyBold(tokens).copyWith(fontSize: 22),
          decoration: InputDecoration(
            labelText: l10n.easyWizardPinLabel,
            hintText: l10n.easyWizardPinHint,
            counterText: '',
            filled: true,
            fillColor: tokens.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.radiusCompartment),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(l10n.easyWizardPinResetNote, style: AppTypography.small(tokens)),
      ],
    );
  }

  Widget _buildStep4Checks(MediRemThemeTokens tokens, AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.easyWizardStep4Title,
          style: AppTypography.serifHeader(tokens).copyWith(fontSize: 28),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.easyWizardStep4Body,
          style: AppTypography.body(tokens).copyWith(color: tokens.mute),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: <Widget>[
              _CheckRow(
                label: l10n.easyWizardCheckNotifs,
                ok: _health.notificationsAllowed,
                okText: l10n.easyWizardStatusAllowed,
                fixLabel: l10n.actionFix,
                onFix: () async {
                  await AppSettings.openAppSettings(
                    type: AppSettingsType.notification,
                  );
                  await _refreshHealth();
                },
              ),
              Divider(height: 1, color: tokens.line),
              _CheckRow(
                label: l10n.easyWizardCheckAlarms,
                ok: _health.exactAlarmsAllowed,
                okText: l10n.easyWizardStatusAllowed,
                fixLabel: l10n.actionFix,
                onFix: () async {
                  try {
                    await ref
                        .read(notificationServiceProvider)
                        .requestExactAlarmsPermission();
                  } catch (_) {
                    await AppSettings.openAppSettings(
                      type: AppSettingsType.notification,
                    );
                  }
                  await _refreshHealth();
                },
              ),
              Divider(height: 1, color: tokens.line),
              _CheckRow(
                label: l10n.easyWizardCheckBattery,
                ok: _health.batteryUnrestricted,
                okText: l10n.easyWizardStatusUnrestricted,
                fixLabel: l10n.actionFix,
                onFix: () async {
                  if (mounted) {
                    await showBatteryReliabilitySheet(context);
                  }
                  await _refreshHealth();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          text: l10n.easyWizardTestReminderButton,
          variant: AppButtonVariant.soft,
          isFullWidth: true,
          onPressed: () {
            ref
                .read(easyReminderLaunchProvider.notifier)
                .openForEpoch(null, isTest: true);
            context.push('/easy-reminder');
          },
        ),
        const SizedBox(height: 8),
        Text(
          l10n.easyWizardTestReminderHint,
          style: AppTypography.small(tokens),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $subtitle',
      child: Material(
        color: tokens.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          side: BorderSide(
            color: selected ? tokens.ink : tokens.line,
            width: selected ? tokens.selectedBorderWidth : tokens.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: AppTypography.bodyBold(tokens)),
                        const SizedBox(height: 4),
                        Text(subtitle, style: AppTypography.small(tokens)),
                      ],
                    ),
                  ),
                  if (selected)
                    AppIcon(AppIconType.check, color: tokens.ink, size: 22),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.ok,
    required this.okText,
    required this.fixLabel,
    required this.onFix,
  });

  final String label;
  final bool ok;
  final String okText;
  final String fixLabel;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: AppTypography.body(tokens))),
          if (ok)
            StatusTag.ok(okText)
          else
            AppButton(text: fixLabel, onPressed: onFix),
        ],
      ),
    );
  }
}
