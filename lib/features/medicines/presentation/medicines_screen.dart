import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/color_hex.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../people/presentation/people_sheets.dart';
import '../../today/application/today_providers.dart';
import '../../today/application/today_view_model.dart';
import '../../today/presentation/widgets/people_row.dart';
import '../data/indian_medicine_catalog.dart';
import 'widgets/add_edit_medicine_sheet.dart';
import 'widgets/medicine_info_sheet.dart';
import 'widgets/refill_sheet.dart';

/// Medicines list tab (MEDIREM_SPEC.md §3.3, §3.14, §3.23).
class MedicinesScreen extends ConsumerStatefulWidget {
  const MedicinesScreen({super.key});

  @override
  ConsumerState<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends ConsumerState<MedicinesScreen> {
  final Set<int> _expandedIds = <int>{};

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final int personId = ref.watch(selectedPersonProvider);
    final List<Medicine>? meds = ref.watch(todayMedicinesProvider).value;
    final List<Schedule> schedules =
        ref.watch(todaySchedulesProvider).value ?? const <Schedule>[];
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? const <Person>[];
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final DateTime now = ref.watch(clockProvider)();
    final TimeFormatPreference timeFormat = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final int dayStartMinutes =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
    final List<IndianMedicineEntry> catalogEntries =
        ref.watch(indianMedicineListProvider).value ??
        const <IndianMedicineEntry>[];

    if (meds == null) {
      return Scaffold(
        backgroundColor: tokens.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final Person? person = persons
        .where((Person p) => p.id == personId)
        .firstOrNull;
    final List<Medicine> visible =
        meds.where((Medicine m) => m.status != 'archived').toList()
          ..sort((Medicine a, Medicine b) {
            final int af = a.status == 'finished' ? 1 : 0;
            final int bf = b.status == 'finished' ? 1 : 0;
            if (af != bf) return af.compareTo(bf);
            return a.id.compareTo(b.id);
          });

    final int activeCount = visible
        .where((Medicine m) => m.status == 'active')
        .length;

    final List<int> defaultThresholds = settings != null
        ? SettingsRepository.parseRefillThresholds(
            settings.refillThresholdsDays,
          )
        : const <int>[5, 2];
    final int defaultWarnDays = defaultThresholds.isEmpty
        ? 5
        : defaultThresholds.reduce(math.max);

    bool shownFinishedHeader = false;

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
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Medicines',
                              style: AppTypography.title(tokens),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$activeCount active. Tap one to read it in plain words.',
                              style: AppTypography.body(tokens),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Medicine info guide',
                        child: InkWell(
                          onTap: () => showMedicineInfoSheet(context),
                          borderRadius: BorderRadius.circular(
                            tokens.radiusButton,
                          ),
                          child: Container(
                            width: 44,
                            height: 44,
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
                              AppIconType.doc,
                              size: 18,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: 'Add a medicine',
                        child: InkWell(
                          onTap: () => _openAddSheet(
                            personId: personId,
                            settings: settings,
                            now: now,
                            dayStartMinutes: dayStartMinutes,
                            timeFormat: timeFormat,
                            systemUses24Hour: sys24,
                          ),
                          borderRadius: BorderRadius.circular(
                            tokens.radiusButton,
                          ),
                          child: Container(
                            width: 44,
                            height: 44,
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
                              AppIconType.plus,
                              size: 20,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PeopleRow(
                  onAddPerson: () => showAddOrRenamePersonSheet(context, ref),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: visible.isEmpty
                      ? _emptyCard(
                          context,
                          personName:
                              person?.name ?? settings?.ownerName ?? 'your',
                          personId: personId,
                          settings: settings,
                          now: now,
                          dayStartMinutes: dayStartMinutes,
                          timeFormat: timeFormat,
                          systemUses24Hour: sys24,
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final Medicine m in visible) ...<Widget>[
                              if (m.status == 'finished' &&
                                  !shownFinishedHeader) ...<Widget>[
                                (() {
                                  shownFinishedHeader = true;
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      top: 22,
                                      left: 4,
                                    ),
                                    child: Text(
                                      'Finished',
                                      style: AppTypography.serifHeader(tokens),
                                    ),
                                  );
                                })(),
                              ],
                              _medicineCard(
                                context,
                                medicine: m,
                                schedules: schedules
                                    .where((Schedule s) => s.medicineId == m.id)
                                    .toList(growable: false),
                                settings: settings,
                                catalogEntries: catalogEntries,
                                defaultWarnDays: defaultWarnDays,
                                now: now,
                                dayStartMinutes: dayStartMinutes,
                                timeFormat: timeFormat,
                                systemUses24Hour: sys24,
                              ),
                            ],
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

  Future<void> _openAddSheet({
    required int personId,
    Medicine? editing,
    Schedule? schedule,
    required UserSetting? settings,
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
  }) async {
    final MedicineSaveResult? res = await showAddEditMedicineSheet(
      context,
      ref,
      personId: personId,
      editing: editing,
      existingSchedule: schedule,
      settings: settings,
    );
    if (res != null && mounted) {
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
  }

  Widget _emptyCard(
    BuildContext context, {
    required String personName,
    required int personId,
    required UserSetting? settings,
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
  }) {
    final tokens = context.tokens;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'Nothing in $personName\'s list yet',
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + or add a medicine to track your tray and stock.',
            textAlign: TextAlign.center,
            style: AppTypography.small(tokens),
          ),
          const SizedBox(height: 14),
          AppButton(
            text: 'Add a medicine',
            onPressed: () => _openAddSheet(
              personId: personId,
              settings: settings,
              now: now,
              dayStartMinutes: dayStartMinutes,
              timeFormat: timeFormat,
              systemUses24Hour: systemUses24Hour,
            ),
          ),
        ],
      ),
    );
  }

  Widget _medicineCard(
    BuildContext context, {
    required Medicine medicine,
    required List<Schedule> schedules,
    required UserSetting? settings,
    required List<IndianMedicineEntry> catalogEntries,
    required int defaultWarnDays,
    required DateTime now,
    required int dayStartMinutes,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
  }) {
    final tokens = context.tokens;
    final bool expanded = _expandedIds.contains(medicine.id);
    final int? daysLeft = MedicineRepository.computeDaysLeft(
      medicine,
      schedules,
    );
    final int threshold = medicine.refillThresholdDays ?? defaultWarnDays;
    final bool isLow = medicine.isAsNeeded
        ? medicine.stockCount <= threshold
        : (daysLeft != null && daysLeft <= threshold);

    final StatusTag tag;
    if (medicine.status == 'paused') {
      final String untilStr = medicine.pausedUntil != null
          ? ' until ${DateFormat('d MMM').format(medicine.pausedUntil!)}'
          : '';
      tag = StatusTag.warn('Paused$untilStr');
    } else if (medicine.status == 'finished') {
      tag = const StatusTag('Finished');
    } else if (medicine.stockCount <= 0) {
      tag = const StatusTag.alert('Ran out');
    } else if (isLow) {
      tag = const StatusTag.warn('Low');
    } else {
      tag = const StatusTag.ok('OK');
    }

    final int pillCount = math.min(
      math.max(0, medicine.stockCount.floor()),
      14,
    );
    final int overflow = math.max(0, medicine.stockCount.floor() - 14);
    final String schedLabel = _scheduleSummary(medicine, schedules);
    final String doseStr =
        '${formatAmount(medicine.doseAmount)} ${unitLabel(medicine.doseAmount, medicine.unit)}';
    final String stockLine =
        '${formatAmount(medicine.stockCount)} ${unitLabel(2, medicine.unit)} left'
        '${daysLeft == null ? '' : ' · about $daysLeft ${daysLeft == 1 ? 'day' : 'days'}'}';

    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(
          color: expanded ? tokens.ink : tokens.line,
          width: expanded ? tokens.selectedBorderWidth : tokens.borderWidth,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() {
          if (expanded) {
            _expandedIds.remove(medicine.id);
          } else {
            _expandedIds.add(medicine.id);
          }
        }),
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 44,
                    height: 36,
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
                          '$schedLabel · $doseStr',
                          style: AppTypography.small(tokens),
                        ),
                        Text(stockLine, style: AppTypography.small(tokens)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  tag,
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < pillCount; i++)
                    PillView.mini(
                      color: colorFromHex(medicine.colorHex),
                      shape: PillShape.fromString(medicine.shape),
                    ),
                  if (overflow > 0)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        '+$overflow',
                        style: AppTypography.smallBold(tokens),
                      ),
                    ),
                ],
              ),
              if (expanded) ...<Widget>[
                const SizedBox(height: 12),
                Divider(height: 1, color: tokens.line),
                const SizedBox(height: 12),
                ..._buildExpandedDetails(
                  context,
                  tokens: tokens,
                  medicine: medicine,
                  catalogEntries: catalogEntries,
                ),
                if ((isLow || medicine.stockCount <= 0) &&
                    medicine.status == 'active') ...<Widget>[
                  const SizedBox(height: 10),
                  AppButton(
                    text: 'Refill',
                    onPressed: () => showRefillSheet(
                      context,
                      ref,
                      medicine: medicine,
                      schedules: schedules,
                      settings: settings,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    if (medicine.status == 'finished')
                      AppButton(
                        text: 'Restart',
                        variant: AppButtonVariant.soft,
                        onPressed: () => ref
                            .read(medicineLifecycleServiceProvider)
                            .resumeMedicine(medicine.id, now: now),
                      )
                    else ...<Widget>[
                      AppButton(
                        text: 'Edit',
                        variant: AppButtonVariant.soft,
                        onPressed: () => _openAddSheet(
                          personId: medicine.personId,
                          editing: medicine,
                          schedule: schedules.firstOrNull,
                          settings: settings,
                          now: now,
                          dayStartMinutes: dayStartMinutes,
                          timeFormat: timeFormat,
                          systemUses24Hour: systemUses24Hour,
                        ),
                      ),
                      if (medicine.status == 'paused')
                        AppButton(
                          text: 'Resume',
                          variant: AppButtonVariant.soft,
                          onPressed: () => ref
                              .read(medicineLifecycleServiceProvider)
                              .resumeMedicine(medicine.id, now: now),
                        )
                      else ...<Widget>[
                        AppButton(
                          text: 'Pause',
                          variant: AppButtonVariant.soft,
                          onPressed: () => _showPauseSheet(medicine, now: now),
                        ),
                        AppButton(
                          text: 'Finish',
                          variant: AppButtonVariant.soft,
                          onPressed: () => _confirmFinish(medicine, now: now),
                        ),
                      ],
                    ],
                    AppButton(
                      text: 'Delete',
                      variant: AppButtonVariant.soft,
                      onPressed: () => _confirmArchive(medicine, now: now),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildExpandedDetails(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required Medicine medicine,
    required List<IndianMedicineEntry> catalogEntries,
  }) {
    final IndianMedicineEntry? match = IndianMedicineCatalog.matchFromEntries(
      catalogEntries,
      medicine.name,
      genericFallback: medicine.genericName,
    );
    final String displayGeneric =
        (medicine.genericName.isNotEmpty &&
            medicine.genericName.toLowerCase() != medicine.name.toLowerCase())
        ? medicine.genericName
        : (match?.genericName ?? medicine.name);
    final String summary = match != null
        ? match.summary
        : (medicine.instructions.isNotEmpty
              ? medicine.instructions
              : 'Scheduled reminder — check label or ask your pharmacist if unsure.');

    return <Widget>[
      Text.rich(
        TextSpan(
          style: AppTypography.small(tokens),
          children: <InlineSpan>[
            TextSpan(text: 'Generic: ', style: AppTypography.smallBold(tokens)),
            TextSpan(text: displayGeneric),
          ],
        ),
      ),
      const SizedBox(height: 4),
      Text(summary, style: AppTypography.small(tokens)),
      if (match != null && medicine.instructions.isNotEmpty) ...<Widget>[
        const SizedBox(height: 4),
        Text(
          'Your note: ${medicine.instructions}',
          style: AppTypography.small(tokens),
        ),
      ],
      const SizedBox(height: 6),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          const StatusTag(IndianMedicineEntry.informationalTag),
          InkWell(
            onTap: () =>
                showMedicineInfoSheet(context, initialQuery: medicine.name),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Look up in offline guide',
                style: AppTypography.smallBold(tokens).copyWith(
                  color: tokens.mute,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  String _scheduleSummary(Medicine medicine, List<Schedule> schedules) {
    if (medicine.isAsNeeded) {
      return 'As needed';
    }
    final Schedule? s = schedules.firstOrNull;
    if (s == null) {
      return 'Every day';
    }
    switch (s.ruleType) {
      case 'weekdays':
        final int mask = s.weekdaysMask ?? 127;
        final List<String> names = <String>[];
        for (int i = 0; i < 7; i++) {
          if ((mask & (1 << i)) != 0) {
            names.add(kWeekdayShort[i]);
          }
        }
        return names.isEmpty ? 'Some days' : names.join(', ');
      case 'everyNDays':
        return 'Every ${s.everyN ?? 2} days';
      case 'courseDays':
        return 'For ${s.courseDays ?? 5} days';
      case 'daily':
      default:
        return 'Every day';
    }
  }

  Future<void> _showPauseSheet(
    Medicine medicine, {
    required DateTime now,
  }) async {
    final tokens = context.tokens;
    bool untilDate = false;
    DateTime pickedDate = DateTime(now.year, now.month, now.day + 7);

    final bool? confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (BuildContext ctx) => StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Pause ${medicine.name}',
                style: AppTypography.serifHeader(tokens),
              ),
              const SizedBox(height: 6),
              Text(
                'No reminders, and it leaves your tray until you resume. Your history is kept.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('Until I resume'),
                    selected: !untilDate,
                    onSelected: (_) => setSheetState(() => untilDate = false),
                  ),
                  ChoiceChip(
                    label: const Text('Until a date'),
                    selected: untilDate,
                    onSelected: (_) => setSheetState(() => untilDate = true),
                  ),
                ],
              ),
              if (untilDate) ...<Widget>[
                const SizedBox(height: 10),
                AppButton(
                  text: 'Resume on ${TimeFormatter.formatLongDate(pickedDate)}',
                  variant: AppButtonVariant.soft,
                  isFullWidth: true,
                  onPressed: () async {
                    final DateTime? chosen = await showDatePicker(
                      context: ctx,
                      initialDate: pickedDate,
                      firstDate: DateTime(now.year, now.month, now.day + 1),
                      lastDate: DateTime(now.year + 2, now.month, now.day),
                    );
                    if (chosen != null) {
                      setSheetState(() => pickedDate = chosen);
                    }
                  },
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      text: 'Pause',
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
      ),
    );

    if (confirmed == true) {
      await ref
          .read(medicineLifecycleServiceProvider)
          .pauseMedicine(
            medicine.id,
            until: untilDate ? pickedDate : null,
            now: now,
          );
    }
  }

  Future<void> _confirmFinish(
    Medicine medicine, {
    required DateTime now,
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
            Text(
              'Finish ${medicine.name}?',
              style: AppTypography.serifHeader(tokens),
            ),
            const SizedBox(height: 8),
            Text(
              'Reminders stop and your history stays intact. You can restart it anytime from Finished.',
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Finish course',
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

    if (ok == true) {
      await ref
          .read(medicineLifecycleServiceProvider)
          .finishMedicine(medicine.id, now: now);
    }
  }

  Future<void> _confirmArchive(
    Medicine medicine, {
    required DateTime now,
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
            Text(
              'Delete ${medicine.name}?',
              style: AppTypography.serifHeader(tokens),
            ),
            const SizedBox(height: 8),
            Text(
              'It leaves your tray and reminders stop. Your history is kept, and you can restore it or delete it forever from Settings.',
              style: AppTypography.body(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Delete',
                    variant: AppButtonVariant.danger,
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

    if (ok == true) {
      await ref
          .read(medicineLifecycleServiceProvider)
          .archiveMedicine(medicine.id, now: now);
    }
  }
}
