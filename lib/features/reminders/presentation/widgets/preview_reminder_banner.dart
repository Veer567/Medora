import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/pill_view.dart';

/// The in-app "preview reminder" banner (MEDIREM_SPEC.md 3.8), styled after the
/// demo `.notif`: flat card surface, 1.5 dp line border, and the ONE sanctioned
/// drop shadow in the whole app (design rule 4 allows a shadow only here).
///
/// This is the pure visual card. Use [showPreviewReminder] to present it with
/// the slide-in animation and 9 s auto-dismiss.
class PreviewReminderBanner extends StatelessWidget {
  const PreviewReminderBanner({
    super.key,
    required this.pillColor,
    required this.pillShape,
    required this.title,
    required this.subtitle,
    this.onTaken,
    this.onSnooze,
    this.onSkip,
  });

  final Color pillColor;
  final PillShape pillShape;
  final String title;
  final String subtitle;
  final VoidCallback? onTaken;
  final VoidCallback? onSnooze;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
        // The only drop shadow in the app, matching the demo notification.
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 44,
                child: Center(
                  child: PillView(color: pillColor, shape: pillShape),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(title, style: AppTypography.bodyBold(tokens)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.small(tokens)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Natural-width buttons in one row, matching the demo .notif actions.
          Row(
            children: <Widget>[
              Semantics(
                button: true,
                label: 'Mark taken',
                child: AppButton(text: 'Taken', onPressed: onTaken),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Snooze 10 minutes',
                child: AppButton(
                  text: 'Snooze',
                  variant: AppButtonVariant.soft,
                  onPressed: onSnooze,
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Skip dose',
                child: AppButton(
                  text: 'Skip',
                  variant: AppButtonVariant.soft,
                  onPressed: onSkip,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Presents [PreviewReminderBanner] as a top overlay that slides in and
/// auto-dismisses after 9 s (spec 3.8). When [reducedMotion] is true the banner
/// appears and disappears instantly (design rule 5).
Future<void> showPreviewReminder(
  BuildContext context, {
  required Color pillColor,
  required PillShape pillShape,
  required String title,
  required String subtitle,
  bool reducedMotion = false,
}) async {
  final OverlayState overlay = Overlay.of(context, rootOverlay: true);
  late OverlayEntry entry;
  final GlobalKey<_PreviewReminderHostState> hostKey =
      GlobalKey<_PreviewReminderHostState>();

  entry = OverlayEntry(
    builder: (BuildContext ctx) => _PreviewReminderHost(
      key: hostKey,
      reducedMotion: reducedMotion,
      child: PreviewReminderBanner(
        pillColor: pillColor,
        pillShape: pillShape,
        title: title,
        subtitle: subtitle,
        onTaken: () => hostKey.currentState?.dismiss(),
        onSnooze: () => hostKey.currentState?.dismiss(),
        onSkip: () => hostKey.currentState?.dismiss(),
      ),
    ),
  );
  overlay.insert(entry);
  // Remove when the host finishes its exit animation + auto-dismiss window.
  await (hostKey.currentState?.whenDone ?? Future<void>.value());
  entry.remove();
}

class _PreviewReminderHost extends StatefulWidget {
  const _PreviewReminderHost({
    super.key,
    required this.child,
    required this.reducedMotion,
  });

  final Widget child;
  final bool reducedMotion;

  @override
  State<_PreviewReminderHost> createState() => _PreviewReminderHostState();
}

class _PreviewReminderHostState extends State<_PreviewReminderHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 450),
  );
  late final Animation<Offset> _offset =
      Tween<Offset>(begin: const Offset(0, -1.6), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Cubic(0.3, 1.2, 0.4, 1),
        ),
      );

  bool _done = false;
  final List<void Function()> _doneListeners = <void Function()>[];

  Future<void> get whenDone {
    if (_done) {
      return Future<void>.value();
    }
    final Completer<void> completer = Completer<void>();
    _doneListeners.add(completer.complete);
    return completer.future;
  }

  @override
  void initState() {
    super.initState();
    _controller.forward();
    // Auto-dismiss after 9 seconds (spec 3.8).
    Future<void>.delayed(const Duration(seconds: 9), () {
      if (mounted && !_done) {
        dismiss();
      }
    });
  }

  Future<void> dismiss() async {
    if (_done) {
      return;
    }
    await _controller.reverse();
    _done = true;
    for (final void Function() cb in _doneListeners) {
      cb();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData mq = MediaQuery.of(context);
    return Positioned(
      top: mq.padding.top + 10,
      left: 12,
      right: 12,
      child: SlideTransition(
        position: _offset,
        child: Align(child: widget.child),
      ),
    );
  }
}
