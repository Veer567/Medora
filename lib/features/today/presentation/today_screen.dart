import 'dart:async';
import 'dart:math' as math;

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
import '../../../data/home_widget/home_widget_service.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/dose_repository.dart';
import '../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../medicines/presentation/widgets/add_edit_medicine_sheet.dart';
import '../../medicines/presentation/widgets/refill_sheet.dart';
import '../../family/data/family_models.dart';
import '../../family/data/family_repository.dart';
import '../../insights/presentation/widgets/day_detail_sheet.dart';
import '../../people/presentation/people_sheets.dart';
import '../../reminders/presentation/widgets/preview_reminder_banner.dart';
import '../../settings/presentation/widgets/backup_restore_sheets.dart';
import '../../scan/presentation/widgets/scan_sheet.dart';
import '../../week/application/week_providers.dart';
import '../../week/application/week_view_model.dart';
import '../../week/presentation/widgets/week_tray_view.dart';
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
  int _weekAutoFillSeq = 0;

  DoseRepository get _doseRepo => ref.read(doseRepositoryProvider);

  Future<void> _sync() async {
    try {
      await ref.read(notificationServiceProvider).reconcileAll();
    } catch (_) {
      // Reminder sync is best-effort; never block the UI.
    }
    try {
      await HomeWidgetService.syncFromDatabase(
        ref.read(databaseProvider),
        now: ref.read(clockProvider)(),
      );
    } catch (_) {}
    try {
      final AccountSession? session = ref.read(accountSessionProvider).value;
      final List<CareLink> links =
          ref.read(careLinksStreamProvider).value ?? const <CareLink>[];
      final TodayView? view = ref.read(todayViewProvider);
      final int personId = ref.read(selectedPersonProvider);
      final List<Person> persons =
          ref.read(personsStreamProvider).value ?? const <Person>[];
      final bool isOwner = persons
          .where((Person p) => p.id == personId)
          .any((Person p) => p.isOwner);
      if (session != null &&
          isOwner &&
          view != null &&
          links.any((CareLink l) => l.isPatientFor(session.uid))) {
        final List<DoseEvent> doses = view.slots
            .expand((SlotVm s) => s.doses.map((DoseVm d) => d.dose))
            .toList(growable: false);
        final List<Medicine> meds =
            ref.read(todayMedicinesProvider).value ?? const <Medicine>[];
        final UserSetting? settings = ref
            .read(userSettingsStreamProvider)
            .value;
        await ref
            .read(familyGatewayProvider)
            .syncPatientStatus(
              patientUid: session.uid,
              view: view,
              doses: doses,
              medicines: meds,
              now: ref.read(clockProvider)(),
              dayStartMinutes:
                  settings?.dayStartMinutes ??
                  SlotCalculator.defaultDayStartMinutes,
            );
      }
    } catch (_) {
      // Cloud sync is strictly best-effort and never blocks local actions.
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
    if (mounted) {
      _showUndo(doseId, 'taken', personSuffix: personSuffix);
    }
    await _sync();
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
    if (mounted) {
      _showGroupUndo(doseIds, personSuffix: personSuffix);
    }
    await _sync();
  }

  Future<void> _skip(int doseId, {String personSuffix = ''}) async {
    await _doseRepo.markSkipped(doseId);
    if (mounted) {
      _showUndo(doseId, 'skipped', personSuffix: personSuffix);
    }
    await _sync();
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
    final TodayViewMode viewMode = ref.watch(todayViewModeProvider);
    final WeekViewVm? weekView = ref.watch(weekViewProvider);
    final bool reducedMotion = ref.watch(reducedMotionProvider);
    final bool soundEnabled = ref.watch(soundEnabledProvider);
    final bool simpleMode = ref.watch(simpleModeProvider);
    final TimeFormatPreference timeFormat = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool systemUses24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final DateTime now = ref.watch(clockProvider)();
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? <Person>[];
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final List<Medicine> medicines =
        ref.watch(todayMedicinesProvider).value ?? const <Medicine>[];
    final List<Schedule> schedules =
        ref.watch(todaySchedulesProvider).value ?? const <Schedule>[];
    final List<AsNeededLog> prnLogs =
        ref.watch(todayAsNeededLogsProvider).value ?? const <AsNeededLog>[];
    final bool hasAnyTakenDose =
        ref.watch(hasAnyTakenDoseProvider).value ?? false;
    final int dayStartMinutes =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;

    if (view == null || (viewMode == TodayViewMode.week && weekView == null)) {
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

    final bool isWeek = viewMode == TodayViewMode.week;
    final String dateLabel = isWeek
        ? weekView!.weekSubtitle
        : TimeFormatter.formatLongDate(now);
    final String title = isWeek
        ? (isOwner ? "This week's tray" : "${person?.name ?? ''}'s week tray")
        : (isOwner
              ? '${partOfDayGreeting(now, dayStartMinutes: dayStartMinutes)}, $ownerName'
              : '${person?.name ?? ''}\'s tray');

    final String subtitle;
    if (isWeek) {
      subtitle = '';
    } else if (view.pillsLeft > 0) {
      subtitle =
          '${view.pillsLeft} ${view.pillsLeft == 1 ? 'pill' : 'pills'} left in today\'s tray'
          '${view.missedCount > 0 ? ' · ${view.missedCount} missed' : ''}';
    } else if (view.hasAnyDoses) {
      subtitle = 'Today\'s tray is empty. Nicely done.';
    } else {
      subtitle = 'Nothing scheduled yet.';
    }

    final SlotVm selected = view.slots[_selectedSlot];
    final List<Medicine> activePrnMeds = medicines
        .where((Medicine m) => m.status == 'active' && m.isAsNeeded)
        .toList(growable: false);
    final List<_LowMedEntry> lowMeds = _computeLowMeds(
      medicines: medicines,
      schedules: schedules,
      settings: settings,
      now: now,
    );
    final bool showBackupNudge = _shouldShowBackupNudge(
      hasAnyTakenDose: hasAnyTakenDose,
      settings: settings,
      now: now,
    );

    final int pendingWeekFill = ref.watch(weekRefillTriggerProvider);
    if (isWeek && pendingWeekFill > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(weekRefillTriggerProvider.notifier).clear();
        setState(() => _weekAutoFillSeq++);
      });
    }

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
                  dateLabel: dateLabel,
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
                  onAddPerson: () => showAddOrRenamePersonSheet(context, ref),
                ),
                if (!isWeek && showBackupNudge) _backupNudgeCard(context, now),
                if (!isWeek && lowMeds.isNotEmpty)
                  _lowStockCard(
                    context,
                    entries: lowMeds,
                    schedules: schedules,
                    settings: settings,
                    now: now,
                  ),
                DayWeekSegment(
                  selected: viewMode,
                  onSelectMode: (TodayViewMode mode) =>
                      ref.read(todayViewModeProvider.notifier).select(mode),
                  onYesterday: () {
                    final DateTime todayLogical = SlotCalculator.logicalDateOf(
                      now,
                      dayStartMinutes: dayStartMinutes,
                    );
                    final DateTime yesterday = DateTime(
                      todayLogical.year,
                      todayLogical.month,
                      todayLogical.day - 1,
                    );
                    showDayDetailSheet(
                      context,
                      personId: personId,
                      logicalDate: yesterday,
                      now: now,
                      settings: settings,
                    );
                  },
                ),
                if (isWeek) ...<Widget>[
                  WeekTrayView(
                    view: weekView!,
                    reducedMotion: reducedMotion,
                    soundEnabled: soundEnabled,
                    soundService: ref.read(soundServiceProvider),
                    timeFormat: timeFormat,
                    systemUses24Hour: systemUses24Hour,
                    autoFillTrigger: _weekAutoFillSeq,
                    onRefillTray: () async {
                      await ref
                          .read(weekTrayServiceProvider)
                          .refillTray(personId: personId, now: now);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..clearSnackBars()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              'Tray filled for 6 days · refill reminder set for Saturday$personSuffix',
                            ),
                          ),
                        );
                    },
                    onClearTrayDebug: () => ref
                        .read(weekTrayServiceProvider)
                        .clearTrayFill(personId: personId, now: now),
                  ),
                ] else ...<Widget>[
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
                        if (!view.hasAnyDoses && activePrnMeds.isEmpty)
                          _emptyTrayCard(
                            context,
                            name: person?.name ?? ownerName,
                            personId: personId,
                            settings: settings,
                            now: now,
                            dayStartMinutes: dayStartMinutes,
                            timeFormat: timeFormat,
                            systemUses24Hour: systemUses24Hour,
                          ),
                        if (activePrnMeds.isNotEmpty)
                          _asNeededSection(
                            context,
                            prnMeds: activePrnMeds,
                            logs: prnLogs,
                            now: now,
                            dayStartMinutes: dayStartMinutes,
                            timeFormat: timeFormat,
                            systemUses24Hour: systemUses24Hour,
                            personSuffix: personSuffix,
                          ),
                      ],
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

  bool _shouldShowBackupNudge({
    required bool hasAnyTakenDose,
    required UserSetting? settings,
    required DateTime now,
  }) {
    if (!hasAnyTakenDose || settings == null) {
      return false;
    }
    final DateTime? lastBackup = settings.lastBackupDate;
    if (lastBackup != null && now.difference(lastBackup).inDays < 30) {
      return false;
    }
    final DateTime? dismissedAt = settings.backupNudgeDismissedAt;
    if (dismissedAt != null && now.difference(dismissedAt).inDays < 30) {
      return false;
    }
    return true;
  }

  List<_LowMedEntry> _computeLowMeds({
    required List<Medicine> medicines,
    required List<Schedule> schedules,
    required UserSetting? settings,
    required DateTime now,
  }) {
    if (settings != null && !settings.refillAlertsEnabled) {
      return const <_LowMedEntry>[];
    }
    final List<int> thresholds = settings != null
        ? SettingsRepository.parseRefillThresholds(
            settings.refillThresholdsDays,
          )
        : const <int>[5, 2];
    final int defaultMaxDays = thresholds.isEmpty
        ? 5
        : thresholds.reduce(math.max);

    final List<_LowMedEntry> out = <_LowMedEntry>[];
    for (final Medicine m in medicines) {
      if (m.status != 'active') {
        continue;
      }
      final List<Schedule> medScheds = schedules
          .where((Schedule s) => s.medicineId == m.id)
          .toList(growable: false);
      final int? daysLeft = MedicineRepository.computeDaysLeft(m, medScheds);
      final int threshold = m.refillThresholdDays ?? defaultMaxDays;
      final bool isLow =
          m.stockCount <= 0 ||
          (m.isAsNeeded
              ? m.stockCount <= threshold
              : (daysLeft != null && daysLeft <= threshold));
      if (isLow) {
        out.add(
          _LowMedEntry(medicine: m, schedules: medScheds, daysLeft: daysLeft),
        );
      }
    }
    return out;
  }

  Widget _backupNudgeCard(BuildContext context, DateTime now) {
    final tokens = context.tokens;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.soon, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Back up your tray', style: AppTypography.bodyBold(tokens)),
          const SizedBox(height: 4),
          Text(
            'There\'s no account, so a lost or replaced phone means starting over. A backup takes about a minute.',
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: 'Back up now',
                  onPressed: () => showBackupSheet(context, ref, now: now),
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                text: 'Later',
                variant: AppButtonVariant.soft,
                onPressed: () async {
                  await ref
                      .read(settingsRepositoryProvider)
                      .setBackupNudgeDismissedAt(now);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _lowStockCard(
    BuildContext context, {
    required List<_LowMedEntry> entries,
    required List<Schedule> schedules,
    required UserSetting? settings,
    required DateTime now,
  }) {
    final tokens = context.tokens;
    final _LowMedEntry first = entries.first;
    final bool many = entries.length > 1;
    final bool ranOut = !many && first.medicine.stockCount <= 0;

    String leftText(_LowMedEntry e) {
      if (e.medicine.stockCount <= 0) {
        return 'ran out';
      }
      if (e.daysLeft == null) {
        return '${formatAmount(e.medicine.stockCount)} left';
      }
      return 'about ${e.daysLeft} ${e.daysLeft == 1 ? 'day' : 'days'} left';
    }

    final String heading = many
        ? '${entries.length} medicines running low'
        : ranOut
        ? '${first.medicine.name} has run out'
        : '${first.medicine.name} is running low';

    final String body = many
        ? entries
              .map((_LowMedEntry e) => '${e.medicine.name} (${leftText(e)})')
              .join(', ')
        : ranOut
        ? 'You can still log doses, in case the count is off.'
        : '${leftText(first)} at your current doses.';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(
          color: ranOut ? tokens.miss : tokens.soon,
          width: tokens.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            heading,
            style: AppTypography.bodyBold(
              tokens,
            ).copyWith(color: ranOut ? tokens.miss : tokens.ink),
          ),
          const SizedBox(height: 4),
          Text(body, style: AppTypography.small(tokens)),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: many ? 'See them' : 'Refill',
                  onPressed: () {
                    if (many) {
                      context.go('/medicines');
                    } else {
                      showRefillSheet(
                        context,
                        ref,
                        medicine: first.medicine,
                        schedules: first.schedules,
                        settings: settings,
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              AppButton(
                text: 'Later',
                variant: AppButtonVariant.soft,
                onPressed: () async {
                  final MedicineLifecycleService service = ref.read(
                    medicineLifecycleServiceProvider,
                  );
                  for (final _LowMedEntry e in entries) {
                    await service.snoozeRefillTomorrow(e.medicine.id, now: now);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _asNeededSection(
    BuildContext context, {
    required List<Medicine> prnMeds,
    required List<AsNeededLog> logs,
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
    required String personSuffix,
  }) {
    final tokens = context.tokens;
    final String todayKey = SlotCalculator.logicalDateKey(
      now,
      dayStartMinutes: dayStartMinutes,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 4),
          child: Text('As needed', style: AppTypography.serifHeader(tokens)),
        ),
        for (final Medicine m in prnMeds)
          _buildPrnCard(
            context,
            medicine: m,
            logs: logs.where((AsNeededLog l) => l.medicineId == m.id).toList(),
            todayKey: todayKey,
            now: now,
            dayStartMinutes: dayStartMinutes,
            timeFormat: timeFormat,
            systemUses24Hour: systemUses24Hour,
            personSuffix: personSuffix,
          ),
      ],
    );
  }

  Widget _buildPrnCard(
    BuildContext context, {
    required Medicine medicine,
    required List<AsNeededLog> logs,
    required String todayKey,
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
    required String personSuffix,
  }) {
    final tokens = context.tokens;
    final AsNeededLog? lastLog = logs.isNotEmpty ? logs.first : null;
    final int todayCount = logs
        .where((AsNeededLog l) => l.logicalDate == todayKey)
        .length;

    final String doseText =
        '${formatAmount(medicine.doseAmount)} ${unitLabel(medicine.doseAmount, medicine.unit)}';
    final String lastText = lastLog != null
        ? 'last logged ${TimeFormatter.formatTime(lastLog.loggedAt, preference: timeFormat, systemUses24Hour: systemUses24Hour)}'
        : 'not logged yet';
    final String gapText = (medicine.minGapHours ?? 0) > 0
        ? ' · wait ${medicine.minGapHours} h between doses'
        : '';
    final String maxText = medicine.maxDosesPerDay != null
        ? ' · $todayCount of ${medicine.maxDosesPerDay} today'
        : '';

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          colorFromHex(medicine.colorHex).withValues(alpha: 0.14),
          tokens.card,
        ),
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 44,
                height: 32,
                child: Center(
                  child: PillView(
                    color: colorFromHex(medicine.colorHex),
                    shape: PillShape.fromString(medicine.shape),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: medicine.name,
                            style: AppTypography.bodyBold(tokens),
                          ),
                          if (medicine.strength.isNotEmpty)
                            TextSpan(
                              text: ' ${medicine.strength}',
                              style: AppTypography.small(tokens),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$doseText · $lastText$gapText$maxText',
                      style: AppTypography.small(tokens),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppButton(
            text: 'Log a dose',
            isFullWidth: true,
            onPressed: () => _logAsNeeded(
              medicine: medicine,
              todayCount: todayCount,
              lastLog: lastLog,
              now: now,
              dayStartMinutes: dayStartMinutes,
              personSuffix: personSuffix,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logAsNeeded({
    required Medicine medicine,
    required int todayCount,
    required AsNeededLog? lastLog,
    required DateTime now,
    required int dayStartMinutes,
    required String personSuffix,
  }) async {
    final int? maxDaily = medicine.maxDosesPerDay;
    if (maxDaily != null && todayCount >= maxDaily) {
      final bool proceed = await _confirmAsNeededSheet(
        title: 'Daily limit reached',
        body:
            'You\'ve logged $todayCount today. Your limit from the prescription is $maxDaily. Ask your doctor or pharmacist if you are unsure. Log another dose anyway?',
      );
      if (!proceed) return;
    } else if (medicine.minGapHours != null &&
        medicine.minGapHours! > 0 &&
        lastLog != null) {
      final int elapsedMins = now.difference(lastLog.loggedAt).inMinutes;
      if (elapsedMins >= 0 && elapsedMins < medicine.minGapHours! * 60) {
        final String ago = elapsedMins < 60
            ? '$elapsedMins minutes'
            : '${(elapsedMins / 60).floor()} h';
        final bool proceed = await _confirmAsNeededSheet(
          title: 'Log again?',
          body: 'You logged ${medicine.name} $ago ago. Log it again?',
        );
        if (!proceed) return;
      }
    }

    await _doseRepo.logAsNeededDose(
      personId: medicine.personId,
      medicineId: medicine.id,
      amount: medicine.doseAmount,
      loggedAt: now,
      dayStartMinutes: dayStartMinutes,
    );
    unawaited(HapticFeedback.lightImpact());
    await _sync();
    if (!mounted) return;
    final String doseText =
        '${formatAmount(medicine.doseAmount)} ${unitLabel(medicine.doseAmount, medicine.unit)}';
    final String maxStr = maxDaily != null
        ? ' (${todayCount + 1} of $maxDaily today)'
        : '';
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Logged $doseText of ${medicine.name}$maxStr$personSuffix',
          ),
        ),
      );
  }

  Future<bool> _confirmAsNeededSheet({
    required String title,
    required String body,
  }) async {
    final tokens = context.tokens;
    final bool? ok = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (BuildContext ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: AppTypography.serifHeader(tokens)),
            const SizedBox(height: 8),
            Text(body, style: AppTypography.body(tokens)),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Log it',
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
    return ok ?? false;
  }

  Widget _emptyTrayCard(
    BuildContext context, {
    required String name,
    required int personId,
    required UserSetting? settings,
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
  }) {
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
                onPressed: () async {
                  final MedicineSaveResult? res =
                      await showAddEditMedicineSheet(
                        context,
                        ref,
                        personId: personId,
                        settings: settings,
                      );
                  if (res != null && context.mounted) {
                    final String msg = formatSaveMedicineToast(
                      res,
                      now: now,
                      dayStartMinutes: dayStartMinutes,
                      timeFormat: timeFormat,
                      systemUses24Hour: systemUses24Hour,
                    );
                    ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(SnackBar(content: Text(msg)));
                  }
                },
              ),
              AppButton(
                text: 'Scan',
                variant: AppButtonVariant.soft,
                icon: AppIcon(AppIconType.scan, size: 16, color: tokens.ink),
                onPressed: () => showScanSheet(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LowMedEntry {
  const _LowMedEntry({
    required this.medicine,
    required this.schedules,
    required this.daysLeft,
  });

  final Medicine medicine;
  final List<Schedule> schedules;
  final int? daysLeft;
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
