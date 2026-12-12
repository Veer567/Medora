import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../data/security/app_lock_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../data/helper_pin_service.dart';
import 'easy_pill_list.dart';

/// Prompts for the 4-digit Helper PIN, enforces lockout after 5 wrong tries,
/// and supports resetting the PIN via the phone's own lock screen (biometric or
/// device credential) per Spec §3.27.
Future<bool> showHelperPinSheet(BuildContext context, WidgetRef ref) async {
  final bool? ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => const HelperPinSheet(),
  );
  return ok ?? false;
}

class HelperPinSheet extends ConsumerStatefulWidget {
  const HelperPinSheet({super.key});

  @override
  ConsumerState<HelperPinSheet> createState() => _HelperPinSheetState();
}

class _HelperPinSheetState extends ConsumerState<HelperPinSheet> {
  final TextEditingController _pinCtrl = TextEditingController();
  final TextEditingController _newPinCtrl = TextEditingController();

  bool _resetFlow = false;
  bool _busy = false;
  String? _errorText;
  Timer? _countdownTimer;
  int _lockedSeconds = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_syncLockStatus());
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pinCtrl.dispose();
    _newPinCtrl.dispose();
    super.dispose();
  }

  Future<void> _syncLockStatus() async {
    final HelperPinLockStatus status = await ref
        .read(helperPinServiceProvider)
        .getLockStatus();
    if (!mounted) return;
    if (status.isLockedOut) {
      _startLockoutCountdown(status.retryAfter.inSeconds + 1);
    }
  }

  void _startLockoutCountdown(int seconds) {
    _countdownTimer?.cancel();
    setState(() {
      _lockedSeconds = seconds.clamp(1, 300);
      _errorText = pharmacyL10n(context).easyPinLockedError(_lockedSeconds);
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_lockedSeconds <= 1) {
        t.cancel();
        setState(() {
          _lockedSeconds = 0;
          _errorText = null;
        });
      } else {
        setState(() {
          _lockedSeconds--;
          _errorText = pharmacyL10n(context).easyPinLockedError(_lockedSeconds);
        });
      }
    });
  }

  Future<void> _verify() async {
    if (_busy || _lockedSeconds > 0) return;
    final AppLocalizations l10n = pharmacyL10n(context);
    final String candidate = _pinCtrl.text.trim();
    if (!HelperPinService.isValidPinFormat(candidate)) {
      setState(() {
        _errorText = l10n.easyWizardErrPin;
      });
      return;
    }

    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final PinVerifyResult res = await ref
          .read(helperPinServiceProvider)
          .verifyPin(candidate);
      if (!mounted) return;
      if (res.isSuccess) {
        Navigator.of(context, rootNavigator: true).pop(true);
        return;
      }
      if (res.isLockedOut) {
        final int secs = res.retryAfter.inSeconds.clamp(1, 300);
        _startLockoutCountdown(secs);
        return;
      }
      setState(() {
        _pinCtrl.clear();
        _errorText = l10n.easyPinWrongError(res.attemptsRemaining);
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _forgotPinWithDeviceLock() async {
    if (_busy) return;
    final AppLocalizations l10n = pharmacyL10n(context);
    final LocalAuthGateway auth = ref.read(localAuthGatewayProvider);
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      final bool canCheck = await auth.canCheckDeviceAuth();
      if (!canCheck) {
        if (!mounted) return;
        setState(() {
          _errorText = l10n.easyPinDeviceLockMissing;
        });
        return;
      }
      final bool unlocked = await auth.authenticate(
        localizedReason: l10n.easyPinSheetTitle,
      );
      if (!mounted) return;
      if (!unlocked) {
        return;
      }
      _countdownTimer?.cancel();
      setState(() {
        _resetFlow = true;
        _lockedSeconds = 0;
        _errorText = null;
      });
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _saveNewPin() async {
    if (_busy) return;
    final AppLocalizations l10n = pharmacyL10n(context);
    final String nextPin = _newPinCtrl.text.trim();
    if (!HelperPinService.isValidPinFormat(nextPin)) {
      setState(() {
        _errorText = l10n.easyWizardErrPin;
      });
      return;
    }
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      await ref.read(helperPinServiceProvider).setPin(nextPin);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(true);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: tokens.card,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(tokens.radiusTray),
            ),
            border: Border(
              top: BorderSide(color: tokens.line, width: tokens.borderWidth),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.lid,
                      borderRadius: BorderRadius.circular(tokens.radiusButton),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _resetFlow ? l10n.easyPinResetTitle : l10n.easyPinSheetTitle,
                  style: AppTypography.serifHeader(tokens),
                ),
                const SizedBox(height: 6),
                Text(
                  _resetFlow ? l10n.easyPinResetBody : l10n.easyPinSheetBody,
                  style: AppTypography.body(
                    tokens,
                  ).copyWith(color: tokens.mute),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _resetFlow ? _newPinCtrl : _pinCtrl,
                  autofocus: true,
                  obscureText: true,
                  enabled: _resetFlow || _lockedSeconds == 0,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: AppTypography.bodyBold(tokens).copyWith(fontSize: 22),
                  decoration: InputDecoration(
                    hintText: l10n.easyWizardPinHint,
                    labelText: l10n.easyWizardPinLabel,
                    counterText: '',
                    filled: true,
                    fillColor: tokens.bg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        tokens.radiusCompartment,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => _resetFlow ? _saveNewPin() : _verify(),
                ),
                if (_errorText != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: AppTypography.bodyBold(
                      tokens,
                    ).copyWith(color: tokens.miss),
                  ),
                ],
                const SizedBox(height: 16),
                EasyActionButton(
                  label: _resetFlow
                      ? l10n.easyPinSaveNew
                      : l10n.easyPinOpenButton,
                  minHeight: 56,
                  onPressed: _busy || (!_resetFlow && _lockedSeconds > 0)
                      ? null
                      : (_resetFlow ? _saveNewPin : _verify),
                ),
                const SizedBox(height: 10),
                EasyActionButton(
                  label: l10n.easyWizardCancel,
                  minHeight: 56,
                  style: EasyButtonStyle.soft,
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).pop(false),
                ),
                if (!_resetFlow) ...<Widget>[
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 48),
                        foregroundColor: tokens.ink,
                      ),
                      onPressed: _busy ? null : _forgotPinWithDeviceLock,
                      child: Text(
                        l10n.easyPinForgotLink,
                        style: AppTypography.smallBold(
                          tokens,
                        ).copyWith(decoration: TextDecoration.underline),
                      ),
                    ),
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
