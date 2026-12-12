import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/sound_service.dart';
import '../../../core/formatting/time_formatter.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../data/database/app_database.dart';
import '../../../data/home_widget/home_widget_service.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/notifications/reminder_planner.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../../l10n/app_localizations.dart';
import '../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../today/application/today_providers.dart';
import '../../today/application/today_view_model.dart';
import '../application/easy_mode_providers.dart';
import '../data/tts_service.dart';
import 'widgets/easy_pill_list.dart';

/// Full-screen Easy mode reminder view (MEDIREM_SPEC.md §3.27).
/// Opened when the user taps the heads-up notification or triggers a test
/// reminder.
class EasyReminderScreen extends ConsumerStatefulWidget {
  const EasyReminderScreen({super.key});

  @override
  ConsumerState<EasyReminderScreen> createState() => _EasyReminderScreenState();
}

class _EasyReminderScreenState extends ConsumerState<EasyReminderScreen> {
  bool _autoSpoken = false;
  String? _statusMessage;

  List<DoseVm> _samplePreviewDoses(DateTime now) {
    final DateTime planned = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      0,
    );
    final Medicine sampleMed = Medicine(
      id: -1,
      personId: 1,
      name: 'Amlodipine',
      strength: '5 mg',
      genericName: 'Amlodipine',
      colorHex: '#4F7CAC',
      shape: 'capsule',
      doseAmount: 1.0,
      unit: 'capsule',
      isAsNeeded: false,
      instructions: '',
      stockCount: 10,
      status: 'active',
      keepHomeTime: false,
      zeroStockAlertSent: false,
      createdAt: now,
    );
    final DoseEvent sampleDose = DoseEvent(
      id: -1,
      personId: 1,
      medicineId: -1,
      plannedAt: planned,
      logicalDate: SlotCalculator.logicalDateKey(planned),
      timeZoneId: 'UTC',
      amount: 1.0,
      status: 'pending',
      isEdited: false,
    );
    return <DoseVm>[
      DoseVm(
        dose: sampleDose,
        medicine: sampleMed,
        status: DoseDisplayStatus.pending,
        isDue: true,
      ),
    ];
  }

  ({List<DoseVm> doses, bool isSamplePreview, DateTime plannedAt})
  _resolveTargetGroup(
    EasyOwnerTodayState? easyState,
    EasyReminderLaunchPayload? launch,
    DateTime now,
  ) {
    if (easyState != null) {
      final int? epoch = launch?.plannedEpochSeconds;
      if (epoch != null) {
        for (final EasyTimelineGroup item in easyState.timelineGroups) {
          final int gEpoch = item.plannedAt.millisecondsSinceEpoch ~/ 1000;
          if (gEpoch == epoch) {
            final List<DoseVm> active = item.doses
                .where(
                  (DoseVm d) =>
                      d.status == DoseDisplayStatus.pending ||
                      d.status == DoseDisplayStatus.missed,
                )
                .toList(growable: false);
            if (active.isNotEmpty) {
              return (
                doses: active,
                isSamplePreview: false,
                plannedAt: item.plannedAt,
              );
            }
          }
        }
      }

      if (easyState.nextPendingGroup != null &&
          easyState.nextPendingGroup!.doses.isNotEmpty) {
        return (
          doses: easyState.nextPendingGroup!.doses,
          isSamplePreview: false,
          plannedAt: easyState.nextPendingGroup!.plannedAt,
        );
      }

      if (easyState.missedGroups.isNotEmpty &&
          easyState.missedGroups.first.doses.isNotEmpty) {
        return (
          doses: easyState.missedGroups.first.doses,
          isSamplePreview: false,
          plannedAt: easyState.missedGroups.first.plannedAt,
        );
      }
    }

    final List<DoseVm> sample = _samplePreviewDoses(now);
    return (
      doses: sample,
      isSamplePreview: true,
      plannedAt: sample.first.dose.plannedAt,
    );
  }

  String _slotWord(int slotIndex, AppLocalizations l10n) {
    switch (slotIndex) {
      case 0:
        return l10n.easyReminderSlotMorning;
      case 1:
        return l10n.easyReminderSlotAfternoon;
      case 2:
        return l10n.easyReminderSlotEvening;
      default:
        return l10n.easyReminderSlotNight;
    }
  }

  Future<void> _speakGroup(List<DoseVm> doses) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    final TimeFormatPreference timePref = ref.read(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final String appLangCode = ref.read(appLanguageProvider).code;

    final String text = buildEasyPillsSpeechText(
      nextGroup: doses,
      allDone: doses.isEmpty,
      l10n: l10n,
      timePreference: timePref,
      systemUses24Hour: sys24,
    );
    await ref
        .read(ttsGatewayProvider)
        .speak(text, appLanguageCode: appLangCode);
  }

  Future<void> _syncBackground() async {
    try {
      await ref.read(notificationServiceProvider).reconcileAll();
    } catch (_) {}
    try {
      await HomeWidgetService.syncFromDatabase(
        ref.read(databaseProvider),
        now: ref.read(clockProvider)(),
      );
    } catch (_) {}
  }

  void _closeReminder() {
    unawaited(ref.read(ttsGatewayProvider).stop());
    ref.read(easyReminderLaunchProvider.notifier).clear();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  Future<void> _onTookIt(List<DoseVm> doses, {required bool isSample}) async {
    if (!isSample) {
      final List<int> ids = doses.map((DoseVm d) => d.id).toList();
      if (ids.isNotEmpty) {
        await ref.read(doseRepositoryProvider).markManyTaken(ids);
        unawaited(HapticFeedback.lightImpact());
        if (ref.read(soundEnabledProvider)) {
          unawaited(ref.read(soundServiceProvider).playClack());
        }
        ref.read(easyLastTakenProvider.notifier).recordTaken(ids);
        await _syncBackground();
      }
    }
    if (mounted) {
      _closeReminder();
    }
  }

  Future<void> _onRemindIn10Minutes(
    List<DoseVm> doses, {
    required bool isSample,
  }) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    if (!isSample) {
      final List<int> ids = doses.map((DoseVm d) => d.id).toList();
      if (ids.isNotEmpty) {
        await ref
            .read(doseRepositoryProvider)
            .snoozeManyDoses(ids, duration: ReminderConfig.snoozeDuration);
        await _syncBackground();
      }
    }
    if (!mounted) return;
    setState(() {
      _statusMessage = l10n.easyReminderSnoozedNote;
    });
    _closeReminder();
  }

  Future<void> _onCallHelper(String phone, String fallbackName) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool ok = await callPhoneNumber(
      ref.read(externalLinksGatewayProvider),
      phone,
    );
    if (!ok && mounted) {
      setState(() {
        _statusMessage = l10n.easyCallUnavailable(
          phone.isEmpty ? fallbackName : phone,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final EasyOwnerTodayState? easyState = ref.watch(easyOwnerTodayProvider);
    final EasyReminderLaunchPayload? launch = ref.watch(
      easyReminderLaunchProvider,
    );
    final DateTime now = ref.watch(clockProvider)();
    final TimeFormatPreference timePref = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final int dayStartMinutes = settings?.dayStartMinutes ?? 240;

    final ({List<DoseVm> doses, bool isSamplePreview, DateTime plannedAt})
    resolved = _resolveTargetGroup(easyState, launch, now);

    final int slotIndex = SlotCalculator.slotOf(
      resolved.plannedAt,
      dayStartMinutes: dayStartMinutes,
    );
    final String slotWord = _slotWord(slotIndex, l10n);
    final String timeStr = TimeFormatter.formatTime(
      resolved.plannedAt,
      preference: timePref,
      systemUses24Hour: sys24,
    );

    final String helperName = (settings?.easyHelperName ?? '').trim().isNotEmpty
        ? settings!.easyHelperName!.trim()
        : l10n.easyHelpYourFamily;
    final String helperPhone = (settings?.easyHelperPhone ?? '').trim();

    if (!_autoSpoken && (settings?.easyAutoReadAloud ?? false)) {
      _autoSpoken = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_speakGroup(resolved.doses));
        }
      });
    }

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color.alphaBlend(
                                tokens.soon.withValues(alpha: 0.14),
                                tokens.card,
                              ),
                              border: Border.all(color: tokens.soon, width: 2),
                            ),
                            child: Center(
                              child: AppIcon(
                                AppIconType.bell,
                                size: 44,
                                color: tokens.soon,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.easyReminderSlotTitle(slotWord),
                          textAlign: TextAlign.center,
                          style: AppTypography.serifHeader(
                            tokens,
                          ).copyWith(fontSize: 30, height: 1.15),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          timeStr,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyBold(
                            tokens,
                          ).copyWith(fontSize: 22),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: tokens.card,
                            borderRadius: BorderRadius.circular(
                              tokens.radiusCard,
                            ),
                            border: Border.all(color: tokens.ink, width: 2.5),
                          ),
                          child: EasyPillList(doses: resolved.doses, big: true),
                        ),
                        if (_statusMessage != null) ...<Widget>[
                          const SizedBox(height: 12),
                          Text(
                            _statusMessage!,
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyBold(
                              tokens,
                            ).copyWith(color: tokens.miss),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      EasyActionButton(
                        label: l10n.easyITookIt,
                        minHeight: 72,
                        fontSize: 22,
                        onPressed: () => _onTookIt(
                          resolved.doses,
                          isSample: resolved.isSamplePreview,
                        ),
                      ),
                      const SizedBox(height: 12),
                      EasyActionButton(
                        label: l10n.easyRemindMe10Min,
                        minHeight: 60,
                        style: EasyButtonStyle.soft,
                        onPressed: () => _onRemindIn10Minutes(
                          resolved.doses,
                          isSample: resolved.isSamplePreview,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: EasyActionButton(
                              label: l10n.easyReadAloudShort,
                              minHeight: 56,
                              fontSize: 17,
                              style: EasyButtonStyle.soft,
                              onPressed: () => _speakGroup(resolved.doses),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: EasyActionButton(
                              label: l10n.easyCallHelperButton(helperName),
                              minHeight: 56,
                              fontSize: 17,
                              style: EasyButtonStyle.soft,
                              icon: AppIcon(
                                AppIconType.phone,
                                size: 20,
                                color: tokens.ink,
                              ),
                              onPressed: () =>
                                  _onCallHelper(helperPhone, helperName),
                            ),
                          ),
                        ],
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
}
