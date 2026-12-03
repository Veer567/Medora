import 'package:flutter/material.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../application/today_view_model.dart';

/// A single dose card on Today (spec §3.1 / §3.13 / §3.20), tinted by the
/// medicine's colour. Plays the 380 ms "pill falls" animation on Taken or
/// when triggered simultaneously by a group Take all.
class DoseCard extends StatefulWidget {
  const DoseCard({
    super.key,
    required this.vm,
    required this.reducedMotion,
    required this.onTake,
    required this.onSnooze,
    required this.onSkip,
    required this.onTakenEarlier,
    required this.onChangeTime,
    this.timeFormat = TimeFormatPreference.system,
    this.falling = false,
  });

  final DoseVm vm;
  final bool reducedMotion;
  final TimeFormatPreference timeFormat;

  /// When true, triggers the 380 ms pill-fall visual (used for group Take all).
  final bool falling;

  /// Commit a "taken now". Awaited after the fall animation finishes.
  final Future<void> Function() onTake;
  final VoidCallback onSnooze;
  final VoidCallback onSkip;

  /// Pending "Taken earlier…" link and missed "I took it" button.
  final VoidCallback onTakenEarlier;

  /// Taken "Change time" link.
  final VoidCallback onChangeTime;

  @override
  State<DoseCard> createState() => _DoseCardState();
}

class _DoseCardState extends State<DoseCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  bool _committing = false;

  @override
  void didUpdateWidget(DoseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.falling && !oldWidget.falling && !widget.reducedMotion) {
      _fall.forward(from: 0);
    } else if (!widget.falling && oldWidget.falling && !_committing) {
      _fall.reset();
    }
  }

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  Future<void> _handleTake() async {
    if (_committing) {
      return;
    }
    _committing = true;
    if (!widget.reducedMotion) {
      await _fall.forward(from: 0);
    }
    await widget.onTake();
    if (mounted) {
      _fall.reset();
    }
    _committing = false;
  }

  String _fmt(BuildContext context, DateTime dt) {
    return TimeFormatter.formatTime(
      dt,
      preference: widget.timeFormat,
      systemUses24Hour: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final DoseVm vm = widget.vm;
    final Color color = colorFromHex(vm.medicine.colorHex);
    final bool missed = vm.status == DoseDisplayStatus.missed;
    final bool taken = vm.status == DoseDisplayStatus.taken;
    final bool skipped = vm.status == DoseDisplayStatus.skipped;

    final AppCardBorderType border = missed
        ? AppCardBorderType.alert
        : AppCardBorderType.standard;

    final String subtitleTime = _fmt(context, vm.dose.plannedAt);
    final String amount =
        '${formatAmount(vm.dose.amount)} ${unitLabel(vm.dose.amount, vm.medicine.unit)}';
    final String note = vm.medicine.instructions.trim();
    final String snoozed = vm.dose.snoozedUntil != null
        ? ' · snoozed until ${_fmt(context, vm.dose.snoozedUntil!)}'
        : '';
    final String subtitle =
        '$subtitleTime · $amount${note.isEmpty ? '' : ' · $note'}$snoozed';

    return Semantics(
      container: true,
      label: _semanticLabel(context, vm),
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Opacity(
          opacity: taken || skipped ? 0.72 : 1.0,
          child: AppCard(
            borderType: border,
            tintColor: missed ? null : color,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SizedBox(
                      width: 50,
                      child: Center(child: _animatedSwatch(color, vm)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text.rich(
                            TextSpan(
                              text: vm.medicine.name,
                              style: AppTypography.bodyBold(tokens),
                              children: <InlineSpan>[
                                TextSpan(
                                  text: '  ${vm.medicine.strength}',
                                  style: AppTypography.small(tokens),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(subtitle, style: AppTypography.small(tokens)),
                        ],
                      ),
                    ),
                  ],
                ),
                if (missed) ..._missed(context, tokens),
                if (vm.status == DoseDisplayStatus.pending) ..._pending(tokens),
                if (taken) ..._taken(context, tokens, vm),
                if (skipped) ...<Widget>[
                  const SizedBox(height: 8),
                  Text('Skipped', style: AppTypography.small(tokens)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _animatedSwatch(Color color, DoseVm vm) {
    final Widget swatch = PillView.swatch(
      color: color,
      shape: PillShape.fromString(vm.medicine.shape),
    );
    if (widget.reducedMotion) {
      return swatch;
    }
    return AnimatedBuilder(
      animation: _fall,
      builder: (BuildContext context, Widget? child) {
        final double t = _fall.value;
        return Opacity(
          opacity: 1 - t,
          child: Transform.translate(
            offset: Offset(0, 46 * t),
            child: Transform.scale(scale: 1 - 0.5 * t, child: child),
          ),
        );
      },
      child: swatch,
    );
  }

  List<Widget> _pending(MediRemThemeTokens tokens) {
    return <Widget>[
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          AppButton(text: 'Taken', onPressed: _handleTake),
          if (widget.vm.isDue)
            AppButton(
              text: 'Snooze 10m',
              variant: AppButtonVariant.soft,
              onPressed: widget.onSnooze,
            ),
        ],
      ),
      _link('Taken earlier…', widget.onTakenEarlier),
    ];
  }

  List<Widget> _missed(BuildContext context, MediRemThemeTokens tokens) {
    return <Widget>[
      const SizedBox(height: 8),
      Row(
        children: <Widget>[
          AppIcon(AppIconType.alert, size: 16, color: tokens.miss),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Missed at ${_fmt(context, widget.vm.dose.plannedAt)}',
              style: AppTypography.small(
                tokens,
              ).copyWith(color: tokens.miss, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          AppButton(text: 'I took it', onPressed: widget.onTakenEarlier),
          AppButton(
            text: 'Skip',
            variant: AppButtonVariant.soft,
            onPressed: widget.onSkip,
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'Not sure what to do about a missed dose? Ask your pharmacist or doctor.',
        style: AppTypography.small(tokens),
      ),
    ];
  }

  List<Widget> _taken(
    BuildContext context,
    MediRemThemeTokens tokens,
    DoseVm vm,
  ) {
    final String when = vm.dose.takenAt != null
        ? ' ${_fmt(context, vm.dose.takenAt!)}'
        : '';
    final String late = vm.lateMinutes != null
        ? ' · ${lateLabel(vm.lateMinutes!)}'
        : '';
    return <Widget>[
      const SizedBox(height: 10),
      Row(
        children: <Widget>[
          AppIcon(AppIconType.check, size: 16, color: tokens.ok),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Taken$when$late',
              style: AppTypography.small(
                tokens,
              ).copyWith(color: tokens.ok, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      _link('Change time', widget.onChangeTime),
    ];
  }

  Widget _link(String text, VoidCallback onTap) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: text,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: AppTypography.small(tokens).copyWith(
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  String _semanticLabel(BuildContext context, DoseVm vm) {
    final String name = '${vm.medicine.name} ${vm.medicine.strength}'.trim();
    switch (vm.status) {
      case DoseDisplayStatus.missed:
        return '$name, missed at ${_fmt(context, vm.dose.plannedAt)}';
      case DoseDisplayStatus.taken:
        return '$name, taken';
      case DoseDisplayStatus.skipped:
        return '$name, skipped';
      case DoseDisplayStatus.pending:
        return '$name, due ${_fmt(context, vm.dose.plannedAt)}';
    }
  }
}
