import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../data/database/app_database.dart';
import '../../people/presentation/people_sheets.dart';
import '../../today/application/today_providers.dart';
import '../../today/presentation/widgets/people_row.dart';
import '../application/insights_providers.dart';
import '../application/insights_view_model.dart';
import '../data/doctor_report_service.dart';
import 'widgets/day_detail_sheet.dart';

/// Insights tab: 30-day adherence stats, tappable 14-day 4-slot grid,
/// miss-pattern insight with +15 min follow-up toggle, and on-device 30-day
/// Doctor PDF report export (MEDIREM_SPEC.md §3.4, §3.16, §3.21).
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  bool _exportingPdf = false;
  bool _togglingFollowUp = false;

  Future<void> _turnOnFollowUp(
    BuildContext context, {
    required int personId,
    required InsightPatternVm pattern,
    required DateTime now,
  }) async {
    if (_togglingFollowUp) {
      return;
    }
    setState(() => _togglingFollowUp = true);
    try {
      await ref
          .read(insightsActionServiceProvider)
          .enablePatternFollowUp(
            personId: personId,
            maskBit: pattern.maskBit,
            now: now,
          );
      if (!context.mounted) {
        return;
      }
      final String label = pattern.bucket == MissPatternBucket.after6Pm
          ? 'Evening follow-up reminder is on'
          : pattern.bucket == MissPatternBucket.morning
          ? 'Morning follow-up reminder is on'
          : 'Afternoon follow-up reminder is on';
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(label)));
    } finally {
      if (mounted) {
        setState(() => _togglingFollowUp = false);
      }
    }
  }

  Future<void> _exportReport(
    BuildContext context, {
    required Person person,
    required List<Medicine> medicines,
    required InsightsSummaryVm summary,
    required DateTime now,
    required TimeFormatPreference timeFormat,
    required bool systemUses24Hour,
  }) async {
    if (_exportingPdf) {
      return;
    }
    setState(() => _exportingPdf = true);
    try {
      await ref
          .read(doctorReportServiceProvider)
          .exportAndShare(
            gateway: ref.read(pdfShareGatewayProvider),
            person: person,
            medicines: medicines,
            summary: summary,
            now: now,
            timePreference: timeFormat,
            systemUses24Hour: systemUses24Hour,
          );
    } finally {
      if (mounted) {
        setState(() => _exportingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final int personId = ref.watch(selectedPersonProvider);
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? const <Person>[];
    final List<Medicine> medicines =
        ref.watch(todayMedicinesProvider).value ?? const <Medicine>[];
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final InsightsSummaryVm? summary = ref.watch(insightsSummaryProvider);
    final DateTime now = ref.watch(clockProvider)();
    final TimeFormatPreference timeFormat = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool systemUses24Hour = MediaQuery.alwaysUse24HourFormatOf(context);

    final Person? person = persons
        .where((Person p) => p.id == personId)
        .firstOrNull;
    final String personName = person?.name ?? 'Me';
    final bool isOwner = person?.isOwner ?? true;

    if (summary == null) {
      return Scaffold(
        backgroundColor: tokens.bg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.only(bottom: 28),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Insights', style: AppTypography.title(tokens)),
                      const SizedBox(height: 2),
                      Text(
                        isOwner
                            ? 'Your last 14 days, one tray per day'
                            : 'For $personName · last 14 days',
                        style: AppTypography.body(tokens),
                      ),
                    ],
                  ),
                ),
                PeopleRow(
                  onAddPerson: () => showAddOrRenamePersonSheet(context, ref),
                ),
                if (!summary.hasHistory)
                  _emptyHistoryCard(tokens, personName)
                else ...<Widget>[
                  _statsCard(tokens, summary),
                  _fourteenDayGridCard(
                    context,
                    tokens,
                    summary: summary,
                    personId: personId,
                    now: now,
                    settings: settings,
                  ),
                  if (summary.pattern != null)
                    _patternCard(
                      context,
                      tokens,
                      pattern: summary.pattern!,
                      personId: personId,
                      now: now,
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: AppButton(
                      text: _exportingPdf
                          ? 'Preparing 30-day report...'
                          : 'Export 30-day report for my doctor',
                      variant: AppButtonVariant.soft,
                      isFullWidth: true,
                      icon: AppIcon(
                        AppIconType.doc,
                        size: 18,
                        color: tokens.ink,
                      ),
                      onPressed: (_exportingPdf || person == null)
                          ? null
                          : () => _exportReport(
                              context,
                              person: person,
                              medicines: medicines,
                              summary: summary,
                              now: now,
                              timeFormat: timeFormat,
                              systemUses24Hour: systemUses24Hour,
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

  Widget _emptyHistoryCard(MediRemThemeTokens tokens, String personName) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        children: <Widget>[
          Text(
            'No history yet',
            textAlign: TextAlign.center,
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 6),
          Text(
            "History appears after a few days of logging $personName's doses.",
            textAlign: TextAlign.center,
            style: AppTypography.small(tokens),
          ),
        ],
      ),
    );
  }

  Widget _statsCard(MediRemThemeTokens tokens, InsightsSummaryVm summary) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Semantics(
              label: '${summary.dayStreak} day streak',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      AppIcon(AppIconType.flame, size: 22, color: tokens.soon),
                      const SizedBox(width: 4),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${summary.dayStreak}',
                            style: AppTypography.serifHeader(
                              tokens,
                            ).copyWith(color: tokens.soon),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text('day streak', style: AppTypography.small(tokens)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: '${summary.takenPercent}% doses taken',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${summary.takenPercent}%',
                      style: AppTypography.serifHeader(tokens),
                    ),
                  ),
                  Text('doses taken', style: AppTypography.small(tokens)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: '${summary.missedCount} missed',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${summary.missedCount}',
                      style: AppTypography.serifHeader(tokens),
                    ),
                  ),
                  Text('missed', style: AppTypography.small(tokens)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fourteenDayGridCard(
    BuildContext context,
    MediRemThemeTokens tokens, {
    required InsightsSummaryVm summary,
    required int personId,
    required DateTime now,
    required UserSetting? settings,
  }) {
    final List<InsightDayVm> days = summary.grid14Days;
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Every day is four compartments',
            style: AppTypography.section(tokens),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              for (int i = 0; i < days.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _DayBarColumn(
                    day: days[i],
                    onTap: () => showDayDetailSheet(
                      context,
                      personId: personId,
                      logicalDate: days[i].logicalDate,
                      now: now,
                      settings: settings,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              for (int i = 0; i < days.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        days[i].weekdayInitial,
                        style: AppTypography.micro(tokens),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Top to bottom: morning, afternoon, evening, night. '
            'Filled = taken, outlined = missed, grey = still to come. '
            'Tap a day to see it or fix it.',
            style: AppTypography.small(tokens),
          ),
        ],
      ),
    );
  }

  Widget _patternCard(
    BuildContext context,
    MediRemThemeTokens tokens, {
    required InsightPatternVm pattern,
    required int personId,
    required DateTime now,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.soon, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(pattern.headline, style: AppTypography.section(tokens)),
          const SizedBox(height: 4),
          Text(pattern.body, style: AppTypography.body(tokens)),
          const SizedBox(height: 12),
          if (pattern.isFollowUpEnabled)
            Row(
              children: <Widget>[
                AppIcon(AppIconType.check, size: 16, color: tokens.ok),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '15-minute follow-up reminder is on',
                    style: AppTypography.smallBold(
                      tokens,
                    ).copyWith(color: tokens.ok),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                text: 'Turn on',
                onPressed: _togglingFollowUp
                    ? null
                    : () => _turnOnFollowUp(
                        context,
                        personId: personId,
                        pattern: pattern,
                        now: now,
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayBarColumn extends StatelessWidget {
  const _DayBarColumn({required this.day, required this.onTap});

  final InsightDayVm day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: 'Day ${day.dayNumber14}, tap for details',
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: tokens.tray,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int s = 0; s < 4; s++) ...<Widget>[
                if (s > 0) const SizedBox(height: 3),
                _SlotBar(state: day.slotStates[s]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotBar extends StatelessWidget {
  const _SlotBar({required this.state});

  final SlotHistoryState state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    switch (state) {
      case SlotHistoryState.taken:
        return Container(
          height: 11,
          decoration: BoxDecoration(
            color: tokens.ink,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      case SlotHistoryState.missed:
        return Container(
          height: 11,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: tokens.miss,
              width: tokens.selectedBorderWidth,
            ),
          ),
        );
      case SlotHistoryState.pending:
        return Container(
          height: 11,
          decoration: BoxDecoration(
            color: tokens.line,
            borderRadius: BorderRadius.circular(4),
          ),
        );
    }
  }
}
