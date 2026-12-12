import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/sound_service.dart';
import '../../../core/formatting/time_formatter.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../data/database/app_database.dart';
import '../../../data/home_widget/home_widget_service.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../today/application/today_providers.dart';
import '../../today/application/today_view_model.dart';
import '../application/easy_mode_providers.dart';
import 'widgets/easy_pill_list.dart';

/// Simplified Easy mode Today screen (MEDIREM_SPEC.md §3.27).
class EasyHomeScreen extends ConsumerStatefulWidget {
  const EasyHomeScreen({super.key});

  @override
  ConsumerState<EasyHomeScreen> createState() => _EasyHomeScreenState();
}

class _EasyHomeScreenState extends ConsumerState<EasyHomeScreen> {
  String? _inlineNotice;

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

  Future<void> _takeNow(DoseGroupVm group) async {
    final List<int> ids = group.doses.map((DoseVm d) => d.id).toList();
    if (ids.isEmpty) return;
    await ref.read(doseRepositoryProvider).markManyTaken(ids);
    unawaited(HapticFeedback.lightImpact());
    if (ref.read(soundEnabledProvider)) {
      unawaited(ref.read(soundServiceProvider).playClack());
    }
    ref.read(easyLastTakenProvider.notifier).recordTaken(ids);
    if (mounted && _inlineNotice != null) {
      setState(() => _inlineNotice = null);
    }
    await _syncBackground();
  }

  Future<void> _undoLastTaken(List<int> ids) async {
    if (ids.isEmpty) return;
    await ref.read(doseRepositoryProvider).undoManyDoses(ids);
    ref.read(easyLastTakenProvider.notifier).clear();
    await _syncBackground();
  }

  Future<void> _confirmMissedTaken(DoseGroupVm group) async {
    final List<int> ids = group.doses.map((DoseVm d) => d.id).toList();
    if (ids.isEmpty) return;
    // Spec §3.27: "Yes, I took them" logs at the planned time.
    await ref
        .read(doseRepositoryProvider)
        .markManyTaken(ids, takenAt: group.plannedAt);
    unawaited(HapticFeedback.lightImpact());
    ref.read(easyLastTakenProvider.notifier).recordTaken(ids);
    await _syncBackground();
  }

  Future<void> _skipMissed(DoseGroupVm group) async {
    final List<int> ids = group.doses.map((DoseVm d) => d.id).toList();
    if (ids.isEmpty) return;
    await ref.read(doseRepositoryProvider).markManySkipped(ids);
    ref.read(easyLastTakenProvider.notifier).clear();
    await _syncBackground();
  }

  Future<void> _callHelper(String phone) async {
    final AppLocalizations l10n = pharmacyL10n(context);
    final bool ok = await callPhoneNumber(
      ref.read(externalLinksGatewayProvider),
      phone,
    );
    if (!ok && mounted) {
      setState(() {
        _inlineNotice = l10n.easyCallUnavailable(
          phone.isEmpty ? l10n.easyHelpYourFamily : phone,
        );
      });
    }
  }

  String _greeting(DateTime now, AppLocalizations l10n, int dayStartMinutes) {
    final int mins = now.hour * 60 + now.minute;
    if (mins < dayStartMinutes) return l10n.easyGreetingEvening;
    if (now.hour < 12) return l10n.easyGreetingMorning;
    if (now.hour < 17) return l10n.easyGreetingAfternoon;
    return l10n.easyGreetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    final AppLocalizations l10n = pharmacyL10n(context);
    final EasyOwnerTodayState? easyState = ref.watch(easyOwnerTodayProvider);
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final DateTime now = ref.watch(clockProvider)();
    final TimeFormatPreference timePref = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final int dayStartMinutes = settings?.dayStartMinutes ?? 240;

    final String helperName = (settings?.easyHelperName ?? '').trim().isNotEmpty
        ? settings!.easyHelperName!.trim()
        : l10n.easyHelpYourFamily;
    final String helperPhone = (settings?.easyHelperPhone ?? '').trim();

    String fmtTime(DateTime dt) => TimeFormatter.formatTime(
      dt,
      preference: timePref,
      systemUses24Hour: sys24,
    );

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        bottom: false,
        child: easyState == null
            ? const SizedBox.shrink()
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: <Widget>[
                  Text(
                    TimeFormatter.formatLongDate(now),
                    style: AppTypography.body(
                      tokens,
                    ).copyWith(fontSize: 17, color: tokens.mute),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _greeting(now, l10n, dayStartMinutes),
                    style: AppTypography.serifHeader(
                      tokens,
                    ).copyWith(fontSize: 32, height: 1.15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fmtTime(now),
                    style: AppTypography.bodyBold(
                      tokens,
                    ).copyWith(fontSize: 22),
                  ),
                  if (_inlineNotice != null) ...<Widget>[
                    const SizedBox(height: 14),
                    _EasyBorderedCard(
                      borderColor: tokens.miss,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            _inlineNotice!,
                            style: AppTypography.bodyBold(tokens),
                          ),
                          const SizedBox(height: 10),
                          EasyActionButton(
                            label: l10n.actionDismiss,
                            minHeight: 56,
                            style: EasyButtonStyle.soft,
                            onPressed: () =>
                                setState(() => _inlineNotice = null),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // (c) Persistent green "Taken. Well done!" card with Undo.
                  if (easyState.showTakenWellDone) ...<Widget>[
                    const SizedBox(height: 16),
                    _EasyBorderedCard(
                      borderColor: tokens.ok,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              AppIcon(
                                AppIconType.check,
                                size: 28,
                                color: tokens.ok,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.easyTakenWellDone,
                                  style: AppTypography.bodyBold(
                                    tokens,
                                  ).copyWith(fontSize: 23, color: tokens.ok),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          EasyActionButton(
                            label: l10n.easyOopsUndo,
                            minHeight: 58,
                            style: EasyButtonStyle.soft,
                            onPressed: () =>
                                _undoLastTaken(easyState.lastTakenDoseIds),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // (b) Missed-pills card(s) past the grace window.
                  for (final DoseGroupVm missed
                      in easyState.missedGroups) ...<Widget>[
                    const SizedBox(height: 16),
                    _EasyBorderedCard(
                      borderColor: tokens.soon,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: AppIcon(
                                  AppIconType.alert,
                                  size: 26,
                                  color: tokens.soon,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.easyMissedTitle(
                                    fmtTime(missed.plannedAt),
                                  ),
                                  style: AppTypography.bodyBold(
                                    tokens,
                                  ).copyWith(fontSize: 21, height: 1.2),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          EasyPillList(doses: missed.doses),
                          const SizedBox(height: 10),
                          Text(
                            l10n.easyMissedQuestion,
                            style: AppTypography.body(
                              tokens,
                            ).copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 12),
                          EasyActionButton(
                            label: l10n.easyYesITookThem,
                            minHeight: 60,
                            onPressed: () => _confirmMissedTaken(missed),
                          ),
                          const SizedBox(height: 10),
                          EasyActionButton(
                            label: l10n.easyNoSkipThem,
                            minHeight: 58,
                            style: EasyButtonStyle.soft,
                            onPressed: () => _skipMissed(missed),
                          ),
                          const SizedBox(height: 8),
                          Semantics(
                            button: true,
                            label: l10n.easyNotSureCall(helperName),
                            child: InkWell(
                              onTap: () => _callHelper(helperPhone),
                              borderRadius: BorderRadius.circular(
                                tokens.radiusCompartment,
                              ),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 56,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      l10n.easyNotSureCall(helperName),
                                      style: AppTypography.bodyBold(tokens)
                                          .copyWith(
                                            fontSize: 17,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // (a) Take now / Next at / All done for today card.
                  if (easyState.nextPendingGroup != null) ...<Widget>[
                    const SizedBox(height: 16),
                    _EasyBorderedCard(
                      borderColor: tokens.ink,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            easyState.isNextDue
                                ? l10n.easyTakeNow
                                : l10n.easyNextAt(
                                    fmtTime(
                                      easyState.nextPendingGroup!.plannedAt,
                                    ),
                                  ),
                            style: AppTypography.bodyBold(
                              tokens,
                            ).copyWith(fontSize: 24),
                          ),
                          const SizedBox(height: 12),
                          EasyPillList(
                            doses: easyState.nextPendingGroup!.doses,
                            big: true,
                          ),
                          const SizedBox(height: 16),
                          if (easyState.isNextDue)
                            EasyActionButton(
                              label: l10n.easyITookIt,
                              minHeight: 72,
                              fontSize: 22,
                              onPressed: () =>
                                  _takeNow(easyState.nextPendingGroup!),
                            )
                          else
                            Text(
                              l10n.easyWillRemindAt(
                                fmtTime(easyState.nextPendingGroup!.plannedAt),
                              ),
                              style: AppTypography.body(
                                tokens,
                              ).copyWith(fontSize: 18, color: tokens.mute),
                            ),
                        ],
                      ),
                    ),
                  ] else if (easyState.missedGroups.isEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    _EasyBorderedCard(
                      borderColor: tokens.line,
                      child: Row(
                        children: <Widget>[
                          AppIcon(
                            AppIconType.check,
                            size: 28,
                            color: tokens.ok,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.easyAllDoneToday,
                              style: AppTypography.bodyBold(
                                tokens,
                              ).copyWith(fontSize: 22),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // (d) Plain Today list.
                  if (easyState.timelineGroups.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    Text(
                      l10n.easyTodayListHeading,
                      style: AppTypography.serifHeader(
                        tokens,
                      ).copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 10),
                    for (final EasyTimelineGroup item
                        in easyState.timelineGroups) ...<Widget>[
                      _EasyTimelineTile(
                        item: item,
                        timeLabel: fmtTime(item.plannedAt),
                        l10n: l10n,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ],
              ),
      ),
    );
  }
}

class _EasyBorderedCard extends StatelessWidget {
  const _EasyBorderedCard({required this.borderColor, required this.child});

  final Color borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: borderColor, width: 3.0),
      ),
      child: child,
    );
  }
}

class _EasyTimelineTile extends StatelessWidget {
  const _EasyTimelineTile({
    required this.item,
    required this.timeLabel,
    required this.l10n,
  });

  final EasyTimelineGroup item;
  final String timeLabel;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final MediRemThemeTokens tokens = context.tokens;

    final Widget trailing;
    final String semanticsStatus;
    switch (item.status) {
      case EasyTimelineStatus.taken:
        semanticsStatus = l10n.easyTimelineDone;
        trailing = Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(AppIconType.check, size: 22, color: tokens.ok),
            const SizedBox(width: 4),
            Text(
              l10n.easyTimelineDone,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(color: tokens.ok, fontSize: 15),
            ),
          ],
        );
        break;
      case EasyTimelineStatus.missed:
        semanticsStatus = l10n.easyTimelineMissed;
        trailing = Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppIcon(AppIconType.alert, size: 22, color: tokens.miss),
            const SizedBox(width: 4),
            Text(
              l10n.easyTimelineMissed,
              style: AppTypography.smallBold(
                tokens,
              ).copyWith(color: tokens.miss, fontSize: 15),
            ),
          ],
        );
        break;
      case EasyTimelineStatus.done:
        semanticsStatus = l10n.easyTimelineDone;
        trailing = Text(
          l10n.easyTimelineDone,
          style: AppTypography.small(tokens).copyWith(fontSize: 15),
        );
        break;
      case EasyTimelineStatus.later:
        semanticsStatus = l10n.easyTimelineLater;
        trailing = Text(
          l10n.easyTimelineLater,
          style: AppTypography.small(tokens).copyWith(fontSize: 15),
        );
        break;
    }

    return Semantics(
      label: '$timeLabel, ${item.medicineNames}, $semanticsStatus',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: tokens.card,
          borderRadius: BorderRadius.circular(tokens.radiusCard),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    timeLabel,
                    style: AppTypography.bodyBold(
                      tokens,
                    ).copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.medicineNames,
                    style: AppTypography.body(
                      tokens,
                    ).copyWith(fontSize: 17, color: tokens.mute),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}
