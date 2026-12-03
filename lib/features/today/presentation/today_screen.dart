import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/sound_service.dart';
import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/color_hex.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../reminders/presentation/widgets/preview_reminder_banner.dart';
import '../../shell/presentation/widgets/coming_soon.dart';
import '../application/today_providers.dart';
import '../application/today_view_model.dart';
import 'widgets/day_week_segment.dart';
import 'widgets/dose_card.dart';
import 'widgets/medication_tray.dart';
import 'widgets/people_row.dart';
import 'widgets/taken_earlier_sheet.dart';
import 'widgets/today_header.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  int _selectedSlot = 0;
  int? _lastPersonId;
  bool _slotInitialized = false;
  final Set<int> _fallingIds = <int>{};

  DoseRepository get _doseRepo => ref.read(doseRepositoryProvider);

  Future<void> _sync() async {
    try {
      await ref.read(notificationServiceProvider).reconcileAll();
    } catch (_) {
      // Reminder sync is best-effort; never block the UI.
    }
  }

  void _showUndo(int doseId, String verb, {String personSuffix = ''}) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 4200),
        content: Text('Dose $verb$personSuffix'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await _doseRepo.undoDose(doseId);
            await _sync();
          },
        ),
      ),
    );
  }

  void _showGroupUndo(List<int> doseIds, {String personSuffix = ''}) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 4200),
        content: Text('${doseIds.length} medicines taken$personSuffix'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await _doseRepo.undoManyDoses(doseIds);
            await _sync();
          },
        ),
      ),
    );
  }

  Future<void> _take(int doseId, {String personSuffix = ''}) async {
    await _doseRepo.markTaken(doseId);
    unawaited(HapticFeedback.lightImpact()); // fire-and-forget
    await _sync();
    if (mounted) {
      _showUndo(doseId, 'taken', personSuffix: personSuffix);
    }
  }

  Future<void> _takeGroup(List<int> doseIds, {String personSuffix = ''}) async {
    if (doseIds.isEmpty) {
      return;
    }
    if (!ref.read(reducedMotionProvider)) {
      setState(() => _fallingIds.addAll(doseIds));
      await Future<void>.delayed(const Duration(milliseconds: 380));
      if (!mounted) {
        return;
      }
      setState(() => _fallingIds.removeAll(doseIds));
    }
    await _doseRepo.markManyTaken(doseIds);
    unawaited(HapticFeedback.lightImpact());
    await _sync();
    if (mounted) {
      _showGroupUndo(doseIds, personSuffix: personSuffix);
    }
  }

  Future<void> _skip(int doseId, {String personSuffix = ''}) async {
    await _doseRepo.markSkipped(doseId);
    await _sync();
    if (mounted) {
      _showUndo(doseId, 'skipped', personSuffix: personSuffix);
    }
  }

  Future<void> _snooze(int doseId) async {
    await _doseRepo.snoozeDose(doseId);
    await _sync();
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(
            content: Text('Snoozed. I\'ll remind you in 10 minutes.'),
          ),
        );
    }
  }

  Future<void> _takenEarlier(
    DoseVm vm, {
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
  }) async {
    final DateTime now = ref.read(clockProvider)();
    final DateTime? when = await showTakenEarlierSheet(
      context,
      subjectLabel: vm.medicine.name,
      plannedAt: vm.dose.plannedAt,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timeFormat,
    );
    if (when == null) {
      return;
    }
    await _doseRepo.markTaken(vm.id, takenAt: when);
    await _sync();
  }

  Future<void> _tookGroupEarlier(
    DoseGroupVm group, {
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
  }) async {
    final DateTime now = ref.read(clockProvider)();
    final DateTime? when = await showTakenEarlierSheet(
      context,
      subjectLabel: '${group.doses.length} medicines',
      plannedAt: group.plannedAt,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timeFormat,
      titleText: 'When did you take them?',
    );
    if (when == null) {
      return;
    }
    final List<int> ids = group.unresolvedDoses
        .map((DoseVm d) => d.id)
        .toList(growable: false);
    await _doseRepo.markManyTaken(ids, takenAt: when);
    await _sync();
  }

  Future<void> _changeTime(
    DoseVm vm, {
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
  }) async {
    final DateTime now = ref.read(clockProvider)();
    final DateTime? when = await showTakenEarlierSheet(
      context,
      subjectLabel: vm.medicine.name,
      plannedAt: vm.dose.plannedAt,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timeFormat,
    );
    if (when == null) {
      return;
    }
    await _doseRepo.updateTakenTime(vm.id, when); // no stock change
    await _sync();
  }

  void _onSlotBecameDone(int index) {
    if (ref.read(soundEnabledProvider)) {
      ref.read(soundServiceProvider).playClack();
    }
    final TodayView? v = ref.read(todayViewProvider);
    if (v != null && mounted) {
      setState(() => _selectedSlot = v.firstActiveSlot);
    }
  }

  void _preview(
    TodayView view, {
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
  }) {
    DoseVm? first;
    for (final SlotVm s in view.slots) {
      if (s.unresolved.isNotEmpty) {
        first = s.unresolved.first;
        break;
      }
    }
    final String timeLabel = TimeFormatter.formatTime(
      first?.dose.plannedAt ?? DateTime(2026, 1, 1, 13, 30),
      preference: timeFormat,
      systemUses24Hour: systemUses24Hour,
    );
    final bool rm = ref.read(reducedMotionProvider);
    showPreviewReminder(
      context,
      pillColor: first != null
          ? colorFromHex(first.medicine.colorHex)
          : const Color(0xFF4F7CAC),
      pillShape: first != null
          ? PillShape.fromString(first.medicine.shape)
          : PillShape.capsule,
      title: first != null
          ? '${first.medicine.name} ${first.medicine.strength}'.trim()
          : 'Amlodipine 5 mg',
      subtitle: 'MediRem · now · Your $timeLabel pill',
      reducedMotion: rm,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final int personId = ref.watch(selectedPersonProvider);
    if (_lastPersonId != personId) {
      _lastPersonId = personId;
      _slotInitialized = false;
    }

    final TodayView? view = ref.watch(todayViewProvider);
    final bool reducedMotion = ref.watch(reducedMotionProvider);
    final bool simpleMode = ref.watch(simpleModeProvider);
    final TimeFormatPreference timeFormat = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool systemUses24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final DateTime now = ref.watch(clockProvider)();
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? <Person>[];
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final int dayStartMinutes =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;

    if (view == null) {
      return Scaffold(
        backgroundColor: tokens.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!_slotInitialized) {
      _slotInitialized = true;
      _selectedSlot = view.firstActiveSlot;
    }

    final Person? person =
        persons.where((Person p) => p.id == personId).isNotEmpty
        ? persons.firstWhere((Person p) => p.id == personId)
        : (persons.isNotEmpty ? persons.first : null);
    final bool isOwner = person?.isOwner ?? true;
    final String ownerName = settings?.ownerName ?? person?.name ?? 'Me';
    final String personSuffix = (persons.length > 1 && person != null)
        ? ' (${person.name})'
        : '';
    final String title = isOwner
        ? '${partOfDayGreeting(now, dayStartMinutes: dayStartMinutes)}, $ownerName'
        : '${person?.name ?? ''}\'s tray';

    final String subtitle;
    if (view.pillsLeft > 0) {
      subtitle =
          '${view.pillsLeft} ${view.pillsLeft == 1 ? 'pill' : 'pills'} left in today\'s tray'
          '${view.missedCount > 0 ? ' · ${view.missedCount} missed' : ''}';
    } else if (view.hasAnyDoses) {
      subtitle = 'Today\'s tray is empty. Nicely done.';
    } else {
      subtitle = 'Nothing scheduled yet.';
    }

    final SlotVm selected = view.slots[_selectedSlot];

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: <Widget>[
                TodayHeader(
                  dateLabel: TimeFormatter.formatLongDate(now),
                  title: title,
                  subtitle: subtitle,
                  simpleModeOn: simpleMode,
                  onSettings: () => context.push('/settings'),
                  onPreview: () => _preview(
                    view,
                    timeFormat: timeFormat,
                    systemUses24Hour: systemUses24Hour,
                  ),
                  onToggleSimple: () =>
                      ref.read(simpleModeProvider.notifier).toggle(),
                ),
                PeopleRow(
                  onAddPerson: () => showComingSoon(
                    context,
                    title: 'Add a person',
                    phaseNote: 'Arrives in Phase 5 (People & settings)',
                  ),
                ),
                DayWeekSegment(
                  onYesterday: () => showComingSoon(
                    context,
                    title: 'Yesterday\'s history',
                    phaseNote: 'Arrives in Phase 7 (Insights & history)',
                  ),
                ),
                MedicationTray(
                  view: view,
                  selectedSlot: _selectedSlot,
                  reducedMotion: reducedMotion,
                  timeFormat: timeFormat,
                  onSelect: (int i) => setState(() => _selectedSlot = i),
                  onSlotBecameDone: _onSlotBecameDone,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Row(
                    children: <Widget>[
                      Text(
                        selected.name,
                        style: AppTypography.serifHeader(tokens),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tap a compartment to look inside',
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.small(tokens),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: <Widget>[
                      for (final DoseGroupVm group
                          in selected.groups) ...<Widget>[
                        if (group.isMulti)
                          _DoseGroupHeader(
                            group: group,
                            timeFormat: timeFormat,
                            systemUses24Hour: systemUses24Hour,
                            onTakeAll: () => _takeGroup(
                              group.pendingDoses
                                  .map((DoseVm d) => d.id)
                                  .toList(growable: false),
                              personSuffix: personSuffix,
                            ),
                            onTookAll: () => _tookGroupEarlier(
                              group,
                              dayStartMinutes: dayStartMinutes,
                              timeFormat: timeFormat,
                            ),
                          ),
                        if (group.hasConflictingInstructions &&
                            group.unresolvedDoses.isNotEmpty)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: tokens.line,
                                width: tokens.borderWidth,
                              ),
                            ),
                            child: Text(
                              'These have different instructions. Check each one.',
                              style: AppTypography.small(tokens),
                            ),
                          ),
                        for (final DoseVm vm in group.doses)
                          DoseCard(
                            vm: vm,
                            reducedMotion: reducedMotion,
                            timeFormat: timeFormat,
                            falling: _fallingIds.contains(vm.id),
                            onTake: () =>
                                _take(vm.id, personSuffix: personSuffix),
                            onSnooze: () => _snooze(vm.id),
                            onSkip: () =>
                                _skip(vm.id, personSuffix: personSuffix),
                            onTakenEarlier: () => _takenEarlier(
                              vm,
                              dayStartMinutes: dayStartMinutes,
                              timeFormat: timeFormat,
                            ),
                            onChangeTime: () => _changeTime(
                              vm,
                              dayStartMinutes: dayStartMinutes,
                              timeFormat: timeFormat,
                            ),
                          ),
                      ],
                      if (!view.hasAnyDoses)
                        _emptyTrayCard(context, person?.name ?? ownerName),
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

  Widget _emptyTrayCard(BuildContext context, String name) {
    final tokens = context.tokens;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'Nothing in $name\'s tray yet',
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 4),
          Text(
            'Add a medicine by hand or scan a prescription.',
            textAlign: TextAlign.center,
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              AppButton(
                text: 'Add a medicine',
                onPressed: () => showComingSoon(
                  context,
                  title: 'Add a medicine',
                  phaseNote: 'Arrives in Phase 5 (Medicines)',
                ),
              ),
              AppButton(
                text: 'Scan',
                variant: AppButtonVariant.soft,
                icon: AppIcon(AppIconType.scan, size: 16, color: tokens.ink),
                onPressed: () => showComingSoon(
                  context,
                  title: 'Scan a prescription',
                  phaseNote: 'Arrives in Phase 9 (Scan to add)',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DoseGroupHeader extends StatelessWidget {
  const _DoseGroupHeader({
    required this.group,
    required this.timeFormat,
    required this.systemUses24Hour,
    required this.onTakeAll,
    required this.onTookAll,
  });

  final DoseGroupVm group;
  final TimeFormatPreference timeFormat;
  final bool systemUses24Hour;
  final VoidCallback onTakeAll;
  final VoidCallback onTookAll;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final String timeLabel = TimeFormatter.formatTime(
      group.plannedAt,
      preference: timeFormat,
      systemUses24Hour: systemUses24Hour,
    );
    final bool showTakeAll =
        group.pendingDoses.length >= 2 && group.missedDoses.isEmpty;
    final bool showTookAll = group.missedDoses.length >= 2;
    final double scale = MediaQuery.textScalerOf(context).scale(1.0);

    final Widget title = Text(
      '$timeLabel · ${group.doses.length} medicines',
      style: AppTypography.bodyBold(tokens),
    );

    final Widget? action = showTakeAll
        ? AppButton(text: 'Take all', onPressed: onTakeAll)
        : (showTookAll
              ? AppButton(
                  text: 'I took them all',
                  variant: AppButtonVariant.soft,
                  onPressed: onTookAll,
                )
              : null);

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: action == null
          ? Align(alignment: Alignment.centerLeft, child: title)
          : (scale >= 1.6
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      title,
                      const SizedBox(height: 8),
                      Align(alignment: Alignment.centerLeft, child: action),
                    ],
                  )
                : Row(
                    children: <Widget>[
                      Expanded(child: title),
                      const SizedBox(width: 12),
                      action,
                    ],
                  )),
    );
  }
}
