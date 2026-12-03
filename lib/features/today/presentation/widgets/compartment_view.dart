import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../application/today_view_model.dart';

/// One tray compartment (spec §3.1 / §3.20 / §3.24):
/// - Open/selected: 1..3 pills stacked with names, or 4+ in a 2-col compact grid
/// - Closed-with-lid, done, or missed states
/// - 550 ms lid-drop on completion and sway on overdue pills.
class CompartmentView extends StatefulWidget {
  const CompartmentView({
    super.key,
    required this.slot,
    required this.selected,
    required this.isCurrent,
    required this.reducedMotion,
    required this.onTap,
    this.timeFormat = TimeFormatPreference.system,
    this.height = 178,
    this.onBecameDone,
  });

  final SlotVm slot;
  final bool selected;
  final bool isCurrent;
  final bool reducedMotion;
  final VoidCallback onTap;
  final TimeFormatPreference timeFormat;
  final double height;

  /// Fired once (post-frame) when this compartment transitions to done.
  final VoidCallback? onBecameDone;

  @override
  State<CompartmentView> createState() => _CompartmentViewState();
}

class _CompartmentViewState extends State<CompartmentView>
    with TickerProviderStateMixin {
  late final AnimationController _lid = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) {
      _sway.repeat();
    }
  }

  @override
  void didUpdateWidget(CompartmentView old) {
    super.didUpdateWidget(old);
    if (widget.reducedMotion != old.reducedMotion) {
      if (widget.reducedMotion) {
        _sway.stop();
      } else if (!_sway.isAnimating) {
        _sway.repeat();
      }
    }
    final bool becameDone = widget.slot.isDone && !old.slot.isDone;
    if (becameDone) {
      if (widget.reducedMotion) {
        _lid.value = 1;
      } else {
        _lid.forward(from: 0);
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onBecameDone?.call();
      });
    } else if (!widget.slot.isDone) {
      _lid.value = 0;
    }
  }

  @override
  void dispose() {
    _lid.dispose();
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final SlotVm slot = widget.slot;
    final bool missed = slot.missedCount > 0;
    final bool done = slot.isDone;
    final bool showLidClosed =
        !done && slot.unresolved.isNotEmpty && !widget.selected;
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);

    final Color borderColor = widget.selected
        ? tokens.ink
        : (missed ? tokens.miss : tokens.line);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: _semantics(slot, missed, done),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.circular(tokens.radiusCompartment),
            border: Border.all(color: borderColor, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: <Widget>[
              Column(
                children: <Widget>[
                  _label(tokens, slot, missed),
                  Expanded(child: _openContents(tokens, slot)),
                ],
              ),
              if (done)
                _lidWidget(
                  tokens,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AppIcon(AppIconType.check, size: 24, color: tokens.ink),
                      const SizedBox(height: 2),
                      Text('done', style: _lidSmall(tokens)),
                    ],
                  ),
                )
              else if (showLidClosed)
                _lidWidget(
                  tokens,
                  animate: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        slot.nextTime != null
                            ? TimeFormatter.formatTime(
                                slot.nextTime!,
                                preference: widget.timeFormat,
                                systemUses24Hour: sys24,
                              )
                            : '',
                        style: AppTypography.bodyBold(tokens),
                      ),
                      Text(
                        missed
                            ? '${slot.missedCount} missed'
                            : '${slot.unresolved.length} '
                                  '${slot.unresolved.length == 1 ? 'pill' : 'pills'}',
                        style: _lidSmall(
                          tokens,
                        ).copyWith(color: missed ? tokens.miss : tokens.ink),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(MediRemThemeTokens tokens, SlotVm slot, bool missed) {
    Widget? tag;
    if (missed) {
      tag = _tag(slot.name, 'Missed', tokens.miss, tokens.on);
    } else if (widget.isCurrent) {
      tag = _tag(slot.name, 'Now', tokens.mark, const Color(0xFF1A1A18));
    }
    return SizedBox(
      height: 30,
      child: Center(
        // scaleDown keeps the name + Now/Missed tag within the 30 dp strip.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child:
              tag ??
              Text(slot.name.toUpperCase(), style: AppTypography.micro(tokens)),
        ),
      ),
    );
  }

  Widget _tag(String name, String label, Color bg, Color fg) {
    final tokens = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(name.toUpperCase(), style: AppTypography.micro(tokens)),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            label,
            style: AppTypography.micro(tokens).copyWith(color: fg),
          ),
        ),
      ],
    );
  }

  Widget _openContents(MediRemThemeTokens tokens, SlotVm slot) {
    final List<DoseVm> pills = slot.unresolved;
    if (pills.isEmpty) {
      return const SizedBox.shrink();
    }
    if (pills.length >= 4) {
      return _compactGrid(tokens, pills);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[for (final DoseVm d in pills) _pill(tokens, d)],
      ),
    );
  }

  /// Spec 3.20: with 4 or more pending pills, switch to a compact 2-column
  /// grid of up to 6 pills with the caption "N pills" (or "N pills (6 shown)").
  Widget _compactGrid(MediRemThemeTokens tokens, List<DoseVm> pills) {
    final List<DoseVm> visible = pills.take(6).toList(growable: false);
    final String caption = pills.length > 6
        ? '${pills.length} pills (6 shown)'
        : '${pills.length} pills';
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < visible.length; i += 2) {
      rows.add(
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _pillGraphic(visible[i]),
            if (i + 1 < visible.length) ...<Widget>[
              const SizedBox(width: 8),
              _pillGraphic(visible[i + 1]),
            ],
          ],
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int r = 0; r < rows.length; r++) ...<Widget>[
                if (r > 0) const SizedBox(height: 8),
                rows[r],
              ],
              const SizedBox(height: 6),
              Text(
                caption,
                textAlign: TextAlign.center,
                style: AppTypography.micro(
                  tokens,
                ).copyWith(color: tokens.ink, letterSpacing: 0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillGraphic(DoseVm d) {
    final Color color = colorFromHex(d.medicine.colorHex);
    final PillShape shape = PillShape.fromString(d.medicine.shape);
    final bool sway = widget.selected && d.isDue && !widget.reducedMotion;

    if (!sway) {
      return PillView(color: color, shape: shape, rotate: true);
    }
    return AnimatedBuilder(
      animation: _sway,
      builder: (BuildContext context, Widget? child) {
        final double phase = math.sin(_sway.value * 2 * math.pi);
        final double deg = -26.5 + 8.5 * phase; // -35..-18
        final double lift = -3 * ((phase + 1) / 2);
        return Transform.translate(
          offset: Offset(0, lift),
          child: Transform.rotate(angle: deg * math.pi / 180, child: child),
        );
      },
      child: PillView(color: color, shape: shape, rotate: false),
    );
  }

  Widget _pill(MediRemThemeTokens tokens, DoseVm d) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _pillGraphic(d),
          const SizedBox(height: 4),
          SizedBox(
            width: 70,
            child: Text(
              d.medicine.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.micro(
                tokens,
              ).copyWith(color: tokens.ink, letterSpacing: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lidWidget(
    MediRemThemeTokens tokens, {
    required Widget child,
    bool animate = true,
  }) {
    final Widget lid = Container(
      decoration: BoxDecoration(
        color: tokens.lid,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(12),
          bottom: Radius.circular(13),
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          // scaleDown keeps lid text within the lid at large text scales.
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
    final Widget positioned = Positioned(
      left: 0,
      right: 0,
      top: 30,
      bottom: 0,
      child: lid,
    );
    if (!animate || widget.reducedMotion) {
      return positioned;
    }
    return AnimatedBuilder(
      animation: _lid,
      builder: (BuildContext context, Widget? child) {
        final double curved = const Cubic(
          0.3,
          1.5,
          0.5,
          1,
        ).transform(_lid.value.clamp(0, 1));
        return Positioned(
          left: 0,
          right: 0,
          top: 30,
          bottom: 0,
          child: FractionalTranslation(
            translation: Offset(0, -1.2 * (1 - curved)),
            child: child,
          ),
        );
      },
      child: lid,
    );
  }

  TextStyle _lidSmall(MediRemThemeTokens tokens) => AppTypography.small(
    tokens,
  ).copyWith(fontWeight: FontWeight.w700, color: tokens.ink);

  String _semantics(SlotVm slot, bool missed, bool done) {
    if (done) {
      return '${slot.name}, done';
    }
    final int n = slot.unresolved.length;
    if (n == 0) {
      return '${slot.name}, empty';
    }
    final String names = slot.unresolved
        .map((DoseVm d) => d.medicine.name)
        .take(3)
        .join(', ');
    final String missedPart = missed ? ', ${slot.missedCount} missed' : '';
    return '${slot.name}, $n ${n == 1 ? 'pill' : 'pills'}$missedPart, $names';
  }
}
