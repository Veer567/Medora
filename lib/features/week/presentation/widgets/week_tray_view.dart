import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../../../../core/audio/sound_service.dart';
import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../application/week_view_model.dart';

/// 7 days × 4 slots mini-compartment tray + weekly "Refill tray" ritual card
/// (MEDIREM_SPEC.md §3.2 & §2 Motion).
class WeekTrayView extends StatefulWidget {
  const WeekTrayView({
    super.key,
    required this.view,
    required this.reducedMotion,
    required this.soundEnabled,
    required this.soundService,
    required this.timeFormat,
    required this.systemUses24Hour,
    required this.onRefillTray,
    this.onClearTrayDebug,
    this.autoFillTrigger = 0,
  });

  final WeekViewVm view;
  final bool reducedMotion;
  final bool soundEnabled;
  final SoundService soundService;
  final TimeFormatPreference timeFormat;
  final bool systemUses24Hour;
  final Future<void> Function() onRefillTray;
  final Future<void> Function()? onClearTrayDebug;
  final int autoFillTrigger;

  @override
  State<WeekTrayView> createState() => _WeekTrayViewState();
}

class _WeekTrayViewState extends State<WeekTrayView>
    with SingleTickerProviderStateMixin {
  static const List<String> _slotShortLabels = <String>[
    'AM',
    'NOON',
    'EVE',
    'NIGHT',
  ];

  // Max cell delay: (6*4 + 3) * 45ms = 1215ms, plus 450ms drop = 1665ms.
  static const int _totalAnimMs = 1665;
  static const Cubic _dropCurve = Cubic(0.3, 1.4, 0.5, 1.0);

  late final AnimationController _dropController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _totalAnimMs),
  );
  Timer? _clackTimer;
  bool _animateFutureDrops = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoFillTrigger > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_handleRefill());
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant WeekTrayView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.autoFillTrigger > oldWidget.autoFillTrigger &&
        widget.autoFillTrigger > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_handleRefill());
        }
      });
    }
  }

  @override
  void dispose() {
    _clackTimer?.cancel();
    _dropController.dispose();
    super.dispose();
  }

  Future<void> _handleRefill() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    unawaited(HapticFeedback.lightImpact());

    if (!widget.reducedMotion && widget.soundEnabled) {
      _clackTimer?.cancel();
      _clackTimer = Timer(
        const Duration(milliseconds: 120),
        () => unawaited(widget.soundService.playClack()),
      );
    } else if (widget.reducedMotion && widget.soundEnabled) {
      unawaited(widget.soundService.playClack());
    }

    try {
      await widget.onRefillTray();
      if (!mounted) {
        return;
      }
      if (widget.reducedMotion) {
        _animateFutureDrops = false;
        _dropController.value = 1.0;
      } else {
        _animateFutureDrops = true;
        _dropController.forward(from: 0.0);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final WeekViewVm view = widget.view;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        RepaintBoundary(
          child: Container(
            margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: tokens.tray,
              borderRadius: BorderRadius.circular(tokens.radiusTray),
              border: Border.all(color: tokens.line, width: tokens.borderWidth),
            ),
            child: Column(
              children: <Widget>[
                _buildDayHeaders(tokens, view.days),
                const SizedBox(height: 5),
                for (int slotIndex = 0; slotIndex < 4; slotIndex++) ...<Widget>[
                  if (slotIndex > 0) const SizedBox(height: 5),
                  _buildSlotRow(tokens, view.days, slotIndex),
                ],
              ],
            ),
          ),
        ),
        _buildStatusCard(context, tokens, view),
      ],
    );
  }

  Widget _buildDayHeaders(MediRemThemeTokens tokens, List<WeekDayVm> days) {
    return Row(
      children: <Widget>[
        const SizedBox(width: 36),
        for (int i = 0; i < days.length; i++) ...<Widget>[
          const SizedBox(width: 4),
          Expanded(
            child: Semantics(
              label:
                  '${days[i].weekdayLabel} ${days[i].dayNumber}'
                  '${days[i].isToday ? ', today' : ''}',
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      days[i].weekdayLabel,
                      style: AppTypography.micro(tokens).copyWith(
                        letterSpacing: 0.2,
                        color: days[i].isToday ? tokens.ink : tokens.mute,
                      ),
                    ),
                    Text(
                      days[i].dayNumber,
                      style: AppTypography.micro(tokens).copyWith(
                        letterSpacing: 0.1,
                        color: days[i].isToday ? tokens.ink : tokens.mute,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSlotRow(
    MediRemThemeTokens tokens,
    List<WeekDayVm> days,
    int slotIndex,
  ) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 36,
          height: 48,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _slotShortLabels[slotIndex],
                style: AppTypography.micro(tokens).copyWith(letterSpacing: 0.3),
              ),
            ),
          ),
        ),
        for (int d = 0; d < days.length; d++) ...<Widget>[
          const SizedBox(width: 4),
          Expanded(
            child: _WeekGridCell(
              cell: days[d].slots[slotIndex],
              day: days[d],
              slotName: _slotShortLabels[slotIndex],
              animateDrop: _animateFutureDrops && d > 0 && days[d].isFilled,
              controller: _dropController,
              dropCurve: _dropCurve,
              totalAnimMs: _totalAnimMs,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    MediRemThemeTokens tokens,
    WeekViewVm view,
  ) {
    final bool filled = view.isTrayFilled;
    final int emptyDays = view.emptyDaysCount;
    final String heading = filled
        ? 'Tray filled for 6 days'
        : '$emptyDays ${emptyDays == 1 ? 'day' : 'days'} still empty';

    final DateTime? remAt = view.nextRefillReminderAt;
    final String reminderClock = remAt == null
        ? ''
        : ' (${TimeFormatter.formatTime(remAt, preference: widget.timeFormat, systemUses24Hour: widget.systemUses24Hour)})';
    final String body = filled
        ? "Next refill: Saturday evening$reminderClock. I'll remind you."
        : 'Fill it once, then just take pills all week. Same as the box on your shelf.';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(heading, style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 4),
          Text(body, style: AppTypography.small(tokens)),
          const SizedBox(height: 12),
          if (!filled)
            AppButton(
              text: 'Refill tray',
              onPressed: _busy ? null : _handleRefill,
            )
          else if (kDebugMode && widget.onClearTrayDebug != null)
            AppButton(
              text: 'Reset week (debug)',
              variant: AppButtonVariant.soft,
              onPressed: _busy
                  ? null
                  : () async {
                      _animateFutureDrops = false;
                      await widget.onClearTrayDebug!();
                    },
            ),
        ],
      ),
    );
  }
}

class _WeekGridCell extends StatelessWidget {
  const _WeekGridCell({
    required this.cell,
    required this.day,
    required this.slotName,
    required this.animateDrop,
    required this.controller,
    required this.dropCurve,
    required this.totalAnimMs,
  });

  final WeekCellVm cell;
  final WeekDayVm day;
  final String slotName;
  final bool animateDrop;
  final AnimationController controller;
  final Curve dropCurve;
  final int totalAnimMs;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final String semanticState;
    if (cell.isDone) {
      semanticState = 'done';
    } else if (!cell.isFilled) {
      semanticState = 'empty, not filled';
    } else if (cell.pills.isEmpty) {
      semanticState = 'no medicines';
    } else {
      final int n = cell.pills.length;
      semanticState = '$n ${n == 1 ? 'pill' : 'pills'}';
    }

    return Semantics(
      label: '${day.weekdayLabel} ${day.dayNumber} $slotName: $semanticState',
      child: Container(
        height: 48,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cell.isDone ? tokens.lid : tokens.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: Center(child: _buildInner(tokens)),
      ),
    );
  }

  Widget _buildInner(MediRemThemeTokens tokens) {
    if (cell.isDone) {
      return AppIcon(AppIconType.check, size: 16, color: tokens.ink);
    }
    if (cell.pills.isEmpty) {
      return const SizedBox.shrink();
    }

    final Widget pillsWidget = _MiniCellPills(pills: cell.pills);
    if (!animateDrop) {
      return pillsWidget;
    }

    final double start = (cell.staggerIndex * 45) / totalAnimMs;
    final double end = ((cell.staggerIndex * 45) + 450) / totalAnimMs;
    final CurvedAnimation curved = CurvedAnimation(
      parent: controller,
      curve: Interval(
        start.clamp(0.0, 0.95),
        end.clamp(0.05, 1.0),
        curve: dropCurve,
      ),
    );

    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? child) {
        final double t = curved.value;
        final double dy = -34.0 * (1.0 - t);
        final double opacity = t.clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
      child: pillsWidget,
    );
  }
}

class _MiniCellPills extends StatelessWidget {
  const _MiniCellPills({required this.pills});

  final List<WeekPillVm> pills;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    Widget content;
    if (pills.length == 1) {
      content = PillView(
        color: pills.first.color,
        shape: pills.first.shape,
        scale: 0.7,
      );
    } else if (pills.length == 2) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          PillView(color: pills[0].color, shape: pills[0].shape, scale: 0.44),
          PillView(color: pills[1].color, shape: pills[1].shape, scale: 0.44),
        ],
      );
    } else {
      final int visibleCount = pills.length > 4 ? 3 : pills.length;
      content = Wrap(
        spacing: 2,
        runSpacing: 2,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          for (int i = 0; i < visibleCount; i++)
            PillView(color: pills[i].color, shape: pills[i].shape, scale: 0.36),
          if (pills.length > 4)
            Text('+${pills.length - 3}', style: AppTypography.micro(tokens)),
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.all(2),
      child: FittedBox(fit: BoxFit.scaleDown, child: content),
    );
  }
}
