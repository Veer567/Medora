import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/slot_calculator.dart';
import '../../../today/application/today_providers.dart';
import '../../../today/application/today_view_model.dart';
import '../../application/insights_providers.dart';
import '../../application/insights_view_model.dart';

/// Opens the day detail bottom sheet for [logicalDate] (Spec §3.21).
/// Used both when tapping any day in the Insights 14-day grid and when tapping
/// "Yesterday" on Today.
Future<void> showDayDetailSheet(
  BuildContext context, {
  required int personId,
  required DateTime logicalDate,
  required DateTime now,
  required UserSetting? settings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => DayDetailSheet(
      personId: personId,
      logicalDate: DateTime(
        logicalDate.year,
        logicalDate.month,
        logicalDate.day,
      ),
      now: now,
      settings: settings,
    ),
  );
}

class DayDetailSheet extends ConsumerWidget {
  const DayDetailSheet({
    super.key,
    required this.personId,
    required this.logicalDate,
    required this.now,
    required this.settings,
  });

  final int personId;
  final DateTime logicalDate;
  final DateTime now;
  final UserSetting? settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final int dayStart =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
    final DateTime todayLogical = SlotCalculator.logicalDateOf(
      now,
      dayStartMinutes: dayStart,
    );
    final String dateKey = SlotCalculator.formatDateKey(logicalDate);
    final int daysAgo = SlotCalculator.calendarDayDiff(
      logicalDate,
      todayLogical,
    );

    final List<DoseEvent>? dayDoses = ref
        .watch(logicalDayDosesProvider((personId: personId, dateKey: dateKey)))
        .value;
    final List<Medicine> medicines =
        ref.watch(todayMedicinesProvider).value ?? const <Medicine>[];
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? const <Person>[];
    final TimeFormatPreference timePref = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);

    final Person? person = persons
        .where((Person p) => p.id == personId)
        .firstOrNull;
    final Map<int, Medicine> medById = <int, Medicine>{
      for (final Medicine m in medicines) m.id: m,
    };

    final InsightDayVm dayVm = buildSingleDayVm(
      logicalDate: logicalDate,
      logicalDateKey: dateKey,
      dayNumber14: daysAgo < 14 ? 14 - daysAgo : 0,
      daysAgo: daysAgo,
      dayDoses: dayDoses ?? const <DoseEvent>[],
      medById: medById,
      settings: settings,
      now: now,
    );

    final String dateHeading = TimeFormatter.formatLongDate(logicalDate);
    final String relativeSubtitle = daysAgo == 0
        ? 'Today, so far'
        : daysAgo == 1
        ? 'Yesterday'
        : '$daysAgo days ago';

    return Container(
      decoration: BoxDecoration(
        color: tokens.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (BuildContext ctx, ScrollController controller) {
            return ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              children: <Widget>[
                Text(dateHeading, style: AppTypography.serifHeader(tokens)),
                const SizedBox(height: 2),
                Text(
                  person != null
                      ? '$relativeSubtitle · ${person.name}'
                      : relativeSubtitle,
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 10),
                if (dayDoses == null)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...<Widget>[
                  for (int s = 0; s < 4; s++)
                    _SlotDetailCard(
                      slotName: SlotCalculator.slotNames[s],
                      items: dayVm.slotDoses[s],
                      canEdit: dayVm.canEditForgottenDoses,
                      timePref: timePref,
                      sys24: sys24,
                      onFixMissed: (InsightDoseItem item) => _pickAndSaveTime(
                        context,
                        ref,
                        item: item,
                        isNewTake: true,
                        dayStartMinutes: dayStart,
                        timePref: timePref,
                      ),
                      onFixAllMissedInSlot: (List<InsightDoseItem> missed) =>
                          _pickAndSaveSlotTime(
                            context,
                            ref,
                            slotName: SlotCalculator.slotNames[s],
                            missedItems: missed,
                            dayStartMinutes: dayStart,
                            timePref: timePref,
                          ),
                      onEditTakenTime: (InsightDoseItem item) =>
                          _pickAndSaveTime(
                            context,
                            ref,
                            item: item,
                            isNewTake: false,
                            dayStartMinutes: dayStart,
                            timePref: timePref,
                          ),
                    ),
                ],
                const SizedBox(height: 16),
                AppButton(
                  text: 'Done',
                  variant: AppButtonVariant.soft,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickAndSaveTime(
    BuildContext context,
    WidgetRef ref, {
    required InsightDoseItem item,
    required bool isNewTake,
    required int dayStartMinutes,
    required TimeFormatPreference timePref,
  }) async {
    final DateTime initial = item.dose.takenAt ?? item.dose.plannedAt;
    final DateTime? picked = await _showHistoricalTimeDialog(
      context,
      heading: 'When did you take it?',
      subtitle:
          '${item.medicine.name} on ${TimeFormatter.formatLongDate(logicalDate)}',
      logicalDate: logicalDate,
      initialTime: initial,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timePref,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    final InsightsActionService svc = ref.read(insightsActionServiceProvider);
    if (isNewTake) {
      await svc.logForgottenDose(
        doseId: item.dose.id,
        takenAt: picked,
        now: now,
      );
    } else {
      await svc.editTakenDoseTime(doseId: item.dose.id, takenAt: picked);
    }
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.medicine.name} logged and marked edited'),
        ),
      );
  }

  Future<void> _pickAndSaveSlotTime(
    BuildContext context,
    WidgetRef ref, {
    required String slotName,
    required List<InsightDoseItem> missedItems,
    required int dayStartMinutes,
    required TimeFormatPreference timePref,
  }) async {
    final DateTime? picked = await _showHistoricalTimeDialog(
      context,
      heading: 'When did you take it?',
      subtitle: '$slotName on ${TimeFormatter.formatLongDate(logicalDate)}',
      logicalDate: logicalDate,
      initialTime: missedItems.first.dose.plannedAt,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timePref,
    );
    if (picked == null || !context.mounted) {
      return;
    }
    await ref
        .read(insightsActionServiceProvider)
        .logForgottenDoses(
          doseIds: missedItems.map((InsightDoseItem i) => i.dose.id).toList(),
          takenAt: picked,
          now: now,
        );
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Logged and marked edited')));
  }
}

class _SlotDetailCard extends StatelessWidget {
  const _SlotDetailCard({
    required this.slotName,
    required this.items,
    required this.canEdit,
    required this.timePref,
    required this.sys24,
    required this.onFixMissed,
    required this.onFixAllMissedInSlot,
    required this.onEditTakenTime,
  });

  final String slotName;
  final List<InsightDoseItem> items;
  final bool canEdit;
  final TimeFormatPreference timePref;
  final bool sys24;
  final ValueChanged<InsightDoseItem> onFixMissed;
  final ValueChanged<List<InsightDoseItem>> onFixAllMissedInSlot;
  final ValueChanged<InsightDoseItem> onEditTakenTime;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final List<InsightDoseItem> missed = items
        .where(
          (InsightDoseItem i) => i.effectiveStatus == DoseDisplayStatus.missed,
        )
        .toList(growable: false);
    final List<InsightDoseItem> pending = items
        .where(
          (InsightDoseItem i) => i.effectiveStatus == DoseDisplayStatus.pending,
        )
        .toList(growable: false);
    final List<InsightDoseItem> taken = items
        .where(
          (InsightDoseItem i) => i.effectiveStatus == DoseDisplayStatus.taken,
        )
        .toList(growable: false);

    final Widget slotBadge;
    if (items.isEmpty) {
      slotBadge = const StatusTag('Nothing scheduled');
    } else if (missed.isNotEmpty) {
      slotBadge = Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(AppIconType.alert, size: 14, color: tokens.miss),
          const SizedBox(width: 4),
          const StatusTag.alert('Missed'),
        ],
      );
    } else if (pending.isNotEmpty) {
      slotBadge = const StatusTag('Still to come');
    } else if (taken.isNotEmpty) {
      final bool anyEdited = taken.any((InsightDoseItem i) => i.dose.isEdited);
      final DateTime? firstTakenAt = taken.first.dose.takenAt;
      final String timeStr = firstTakenAt == null
          ? ''
          : ' ${TimeFormatter.formatTime(firstTakenAt, preference: timePref, systemUses24Hour: sys24)}';
      final String tagLabel = 'Taken$timeStr${anyEdited ? ' · edited' : ''}';
      slotBadge = Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppIcon(AppIconType.check, size: 14, color: tokens.ok),
          const SizedBox(width: 4),
          Flexible(child: StatusTag.ok(tagLabel)),
        ],
      );
    } else {
      slotBadge = const StatusTag('Skipped');
    }

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(slotName, style: AppTypography.section(tokens)),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: slotBadge,
                ),
              ),
            ],
          ),
          if (items.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            for (final InsightDoseItem item in items)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _DoseLine(
                  item: item,
                  timePref: timePref,
                  sys24: sys24,
                  canEdit: canEdit,
                  onFixMissed: () => onFixMissed(item),
                  onEditTakenTime: () => onEditTakenTime(item),
                ),
              ),
          ],
          if (missed.length > 1)
            canEdit
                ? Semantics(
                    button: true,
                    label: 'I did take all missed doses in $slotName. Log it',
                    child: InkWell(
                      onTap: () => onFixAllMissedInSlot(missed),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'I did take them. Log all...',
                          style: AppTypography.smallBold(tokens).copyWith(
                            decoration: TextDecoration.underline,
                            color: tokens.mute,
                          ),
                        ),
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      "Older than 7 days, so it can't be changed.",
                      style: AppTypography.small(tokens),
                    ),
                  ),
          if (missed.length == 1 && !canEdit)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                "Older than 7 days, so it can't be changed.",
                style: AppTypography.small(tokens),
              ),
            ),
        ],
      ),
    );
  }
}

class _DoseLine extends StatelessWidget {
  const _DoseLine({
    required this.item,
    required this.timePref,
    required this.sys24,
    required this.canEdit,
    required this.onFixMissed,
    required this.onEditTakenTime,
  });

  final InsightDoseItem item;
  final TimeFormatPreference timePref;
  final bool sys24;
  final bool canEdit;
  final VoidCallback onFixMissed;
  final VoidCallback onEditTakenTime;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final String planned = TimeFormatter.formatTime(
      item.dose.plannedAt,
      preference: timePref,
      systemUses24Hour: sys24,
    );
    final String amt =
        '${formatAmount(item.dose.amount)} ${unitLabel(item.dose.amount, item.medicine.unit)}';

    String detail = 'Planned $planned · $amt';
    if (item.effectiveStatus == DoseDisplayStatus.taken &&
        item.dose.takenAt != null) {
      final String actual = TimeFormatter.formatTime(
        item.dose.takenAt!,
        preference: timePref,
        systemUses24Hour: sys24,
      );
      detail = '$detail · Taken $actual';
      if (item.lateMinutes != null) {
        detail = '$detail (${item.lateMinutes} min late)';
      }
      if (item.dose.isEdited) {
        detail = '$detail · edited';
      }
    } else if (item.effectiveStatus == DoseDisplayStatus.missed) {
      detail = '$detail · Missed';
    } else if (item.effectiveStatus == DoseDisplayStatus.skipped) {
      detail = '$detail · Skipped';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '${item.medicine.name} ${item.medicine.strength}'.trim(),
          style: AppTypography.bodyBold(tokens),
        ),
        Text(detail, style: AppTypography.small(tokens)),
        if (item.effectiveStatus == DoseDisplayStatus.missed && canEdit)
          Semantics(
            button: true,
            label: 'I did take ${item.medicine.name}. Log it',
            child: InkWell(
              onTap: onFixMissed,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.centerLeft,
                child: Text(
                  'I did take it. Log it...',
                  style: AppTypography.smallBold(tokens).copyWith(
                    decoration: TextDecoration.underline,
                    color: tokens.mute,
                  ),
                ),
              ),
            ),
          )
        else if (item.effectiveStatus == DoseDisplayStatus.taken && canEdit)
          Semantics(
            button: true,
            label: 'Change taken time for ${item.medicine.name}',
            child: InkWell(
              onTap: onEditTakenTime,
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.centerLeft,
                child: Text(
                  'Change time',
                  style: AppTypography.smallBold(tokens).copyWith(
                    decoration: TextDecoration.underline,
                    color: tokens.mute,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

Future<DateTime?> _showHistoricalTimeDialog(
  BuildContext context, {
  required String heading,
  required String subtitle,
  required DateTime logicalDate,
  required DateTime initialTime,
  required DateTime now,
  required int dayStartMinutes,
  required TimeFormatPreference timeFormat,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _HistoricalTimePickerSheet(
      heading: heading,
      subtitle: subtitle,
      logicalDate: logicalDate,
      initialTime: initialTime,
      now: now,
      dayStartMinutes: dayStartMinutes,
      timeFormat: timeFormat,
    ),
  );
}

class _HistoricalTimePickerSheet extends StatefulWidget {
  const _HistoricalTimePickerSheet({
    required this.heading,
    required this.subtitle,
    required this.logicalDate,
    required this.initialTime,
    required this.now,
    required this.dayStartMinutes,
    required this.timeFormat,
  });

  final String heading;
  final String subtitle;
  final DateTime logicalDate;
  final DateTime initialTime;
  final DateTime now;
  final int dayStartMinutes;
  final TimeFormatPreference timeFormat;

  @override
  State<_HistoricalTimePickerSheet> createState() =>
      _HistoricalTimePickerSheetState();
}

class _HistoricalTimePickerSheetState
    extends State<_HistoricalTimePickerSheet> {
  late DateTime _selected = widget.initialTime.isAfter(widget.now)
      ? widget.now
      : widget.initialTime;
  String? _error;

  Future<void> _pick() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selected),
    );
    if (picked == null) {
      return;
    }
    final DateTime candidate = SlotCalculator.resolvePlannedDateTime(
      widget.logicalDate,
      picked.hour,
      picked.minute,
      dayStartMinutes: widget.dayStartMinutes,
    );
    if (candidate.isAfter(widget.now)) {
      setState(() => _error = "That time hasn't happened yet.");
      return;
    }
    setState(() {
      _selected = candidate;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final String formatted = TimeFormatter.formatTime(
      _selected,
      preference: widget.timeFormat,
      systemUses24Hour: sys24,
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: tokens.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(widget.heading, style: AppTypography.serifHeader(tokens)),
            const SizedBox(height: 4),
            Text(widget.subtitle, style: AppTypography.small(tokens)),
            const SizedBox(height: 14),
            Semantics(
              button: true,
              label: 'Time taken $formatted',
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _pick,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: tokens.line,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Text(formatted, style: AppTypography.bodyBold(tokens)),
                      const Spacer(),
                      Text('Change', style: AppTypography.smallBold(tokens)),
                    ],
                  ),
                ),
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: AppTypography.smallBold(
                  tokens,
                ).copyWith(color: tokens.miss),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'It is saved as taken and marked "edited". Your planned time is kept.',
              style: AppTypography.small(tokens),
            ),
            const SizedBox(height: 16),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: 'Save',
                    onPressed: _selected.isAfter(widget.now)
                        ? null
                        : () => Navigator.of(context).pop(_selected),
                  ),
                ),
                const SizedBox(width: 10),
                AppButton(
                  text: 'Cancel',
                  variant: AppButtonVariant.soft,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
