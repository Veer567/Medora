import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../data/database/app_database.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/medicine_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import 'widgets/exact_alarm_banner.dart';
import 'widgets/preview_reminder_banner.dart';
import 'widgets/timezone_change_sheet.dart';

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen>
    with WidgetsBindingObserver {
  bool? _notificationsGranted;
  bool? _exactAllowed;
  String? _statusMessage;
  int? _scheduledCount;
  bool _runsOutSoon = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshStatus());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check after returning from a system settings page.
    if (state == AppLifecycleState.resumed) {
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    final service = ref.read(notificationServiceProvider);
    final bool exact = await service.canScheduleExact();
    final bool notifs = await service.areNotificationsEnabled();
    if (!mounted) {
      return;
    }
    setState(() {
      _exactAllowed = exact;
      _notificationsGranted = notifs;
    });
  }

  Future<void> _requestNotifications() async {
    final service = ref.read(notificationServiceProvider);
    final bool granted = await service.requestPermissions();
    if (!mounted) {
      return;
    }
    setState(() {
      _notificationsGranted = granted;
      _statusMessage = granted
          ? 'Notifications allowed.'
          : 'Notifications are blocked. Enable them in system settings.';
    });
  }

  Future<void> _reconcile() async {
    final service = ref.read(notificationServiceProvider);
    final ReminderReconcileResult result = await service.reconcileAll();
    if (!mounted) {
      return;
    }
    setState(() {
      _scheduledCount = result.scheduledCount;
      _runsOutSoon = result.runsOutSoon;
      _statusMessage = 'Scheduled ${result.scheduledCount} reminder(s).';
    });
  }

  Future<void> _preview() async {
    final medRepo = ref.read(medicineRepositoryProvider);
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    final List<Medicine> meds = await medRepo.getActiveMedicines(personId: 1);
    if (!mounted) {
      return;
    }
    final Medicine? med = meds.isNotEmpty ? meds.first : null;
    final Color color = med != null
        ? _parseHex(med.colorHex)
        : const Color(0xFF4F7CAC);
    final PillShape shape = med != null
        ? PillShape.fromString(med.shape)
        : PillShape.capsule;
    final String title = med != null
        ? buildReminderTitle(med)
        : 'Amlodipine 5 mg';
    final String previewTime = TimeFormatter.formatHm(
      settings.defaultAfternoonTime,
      preference: TimeFormatPreference.fromStorage(settings.timeFormat),
      systemUses24Hour: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    await showPreviewReminder(
      context,
      pillColor: color,
      pillShape: shape,
      title: title,
      subtitle: 'Medora · now · Your $previewTime pill',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bool exactDenied = _exactAllowed == false;

    return Scaffold(
      backgroundColor: tokens.bg,
      appBar: AppBar(
        title: Text('Reminders', style: AppTypography.serifHeader(tokens)),
        backgroundColor: tokens.card,
        elevation: 0,
        iconTheme: IconThemeData(color: tokens.ink),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (_statusMessage != null) ...<Widget>[
            Text(
              _statusMessage!,
              style: AppTypography.small(tokens).copyWith(color: tokens.ok),
            ),
            const SizedBox(height: 12),
          ],

          // Notifications permission
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppIcon(AppIconType.bell, size: 18, color: tokens.ink),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Notifications',
                        style: AppTypography.bodyBold(tokens),
                      ),
                    ),
                    if (_notificationsGranted == true)
                      const StatusTag.ok('ON')
                    else if (_notificationsGranted == false)
                      const StatusTag.alert('OFF'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Allow notifications so reminders can appear.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Allow notifications',
                  onPressed: _requestNotifications,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Exact alarms
          if (exactDenied)
            ExactAlarmBanner(
              onAllow: () => ref
                  .read(notificationServiceProvider)
                  .requestExactAlarmsPermission(),
            )
          else
            AppCard(
              child: Row(
                children: <Widget>[
                  AppIcon(AppIconType.check, size: 18, color: tokens.ok),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Exact alarms allowed — reminders fire on time.',
                      style: AppTypography.body(tokens),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),

          // Schedule status + runs-out-soon warning
          AppCard(
            borderType: _runsOutSoon
                ? AppCardBorderType.warn
                : AppCardBorderType.standard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Scheduled reminders',
                  style: AppTypography.bodyBold(tokens),
                ),
                const SizedBox(height: 4),
                Text(
                  _scheduledCount == null
                      ? 'Tap refresh to sync reminders with your schedule.'
                      : '$_scheduledCount reminder(s) scheduled.',
                  style: AppTypography.small(tokens),
                ),
                if (_runsOutSoon) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    'Reminders run out within 3 days. Open the app to top them up.',
                    style: AppTypography.small(
                      tokens,
                    ).copyWith(color: tokens.soon),
                  ),
                ],
                const SizedBox(height: 12),
                AppButton(
                  text: 'Refresh reminders',
                  variant: AppButtonVariant.soft,
                  onPressed: _reconcile,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Battery optimisation helper
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Keep reminders reliable',
                  style: AppTypography.bodyBold(tokens),
                ),
                const SizedBox(height: 4),
                Text(
                  'Some phones (Xiaomi, Oppo, Realme, Samsung) stop background '
                  'apps aggressively, which can delay or drop reminders. If '
                  'reminders are unreliable, set Medora battery usage to '
                  '"Unrestricted" (or "No restrictions") and enable Autostart.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Open battery settings',
                  variant: AppButtonVariant.soft,
                  onPressed: () => AppSettings.openAppSettings(
                    type: AppSettingsType.batteryOptimization,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Do Not Disturb explainer (Spec 3.22)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Do Not Disturb', style: AppTypography.bodyBold(tokens)),
                const SizedBox(height: 4),
                Text(
                  'Medora reminders follow your phone\'s Do Not Disturb rules. '
                  'To hear them while it is on, allow Medora in your Do Not '
                  'Disturb exceptions in system notification settings.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Notification settings',
                  variant: AppButtonVariant.soft,
                  onPressed: () => AppSettings.openAppSettings(
                    type: AppSettingsType.notification,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Preview reminder
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Preview a reminder',
                  style: AppTypography.bodyBold(tokens),
                ),
                const SizedBox(height: 4),
                Text(
                  'See how an in-app reminder looks and behaves.',
                  style: AppTypography.small(tokens),
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Preview reminder',
                  variant: AppButtonVariant.soft,
                  onPressed: _preview,
                ),
              ],
            ),
          ),

          // Dev-only tools
          if (kDebugMode) ...<Widget>[
            const SizedBox(height: 24),
            Text('Developer tools', style: AppTypography.section(tokens)),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AppButton(
                    text: 'Fire test reminder in 10s',
                    onPressed: () async {
                      await ref
                          .read(notificationServiceProvider)
                          .showTestReminderIn10s();
                      if (!mounted) {
                        return;
                      }
                      setState(() {
                        _statusMessage =
                            'Test reminder scheduled. Close the app now to '
                            'verify it fires while terminated.';
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    text: 'List scheduled notifications',
                    variant: AppButtonVariant.soft,
                    onPressed: () async {
                      final list = await ref
                          .read(notificationServiceProvider)
                          .listScheduled();
                      if (!mounted) {
                        return;
                      }
                      setState(() {
                        _statusMessage =
                            '${list.length} scheduled: '
                            '${list.map((e) => e.id).join(", ")}';
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  AppButton(
                    text: 'Preview timezone change sheet',
                    variant: AppButtonVariant.soft,
                    onPressed: () async {
                      await showTimeZoneChangeSheet(
                        context,
                        homeZoneId: 'Asia/Kolkata',
                        newZoneId: 'Europe/London',
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _parseHex(String hex) {
    String h = hex.replaceAll('#', '').trim();
    if (h.length == 6) {
      h = 'FF$h';
    }
    final int? value = int.tryParse(h, radix: 16);
    return value == null ? const Color(0xFF4F7CAC) : Color(value);
  }
}
