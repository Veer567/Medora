import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/formatting/time_formatter.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../core/widgets/status_tag.dart';
import '../../../data/database/app_database.dart';
import '../../../data/dev/demo_seed.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/data_management_repository.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../../data/security/app_lock_service.dart';
import '../../people/presentation/people_sheets.dart';
import '../../reminders/presentation/widgets/preview_reminder_banner.dart';
import '../../shell/presentation/widgets/coming_soon.dart';
import '../../today/application/today_providers.dart';
import 'widgets/backup_restore_sheets.dart';
import 'widgets/legal_and_info_sheets.dart';
import 'widgets/report_problem_sheet.dart';

/// Full-screen Settings page (MEDIREM_SPEC.md §3.11, §3.14–3.25).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.includeDeveloperInDebug = true});

  /// Allows widget tests to assert behaviour with Developer UI disabled even
  /// under `flutter test` (`kDebugMode == true`). In release builds, `kDebugMode`
  /// is compile-time false, stripping the Developer section completely.
  final bool includeDeveloperInDebug;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  bool _nameSynced = false;
  bool _notifAllowed = true;
  bool _exactAllowed = true;
  String _versionLabel = 'MediRem 2.0.0 (1)';

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final NotificationService notif = ref.read(notificationServiceProvider);
      final bool n = await notif.areNotificationsEnabled();
      final bool e = await notif.canScheduleExact();
      if (mounted) {
        setState(() {
          _notifAllowed = n;
          _exactAllowed = e;
        });
      }
    } catch (_) {}

    try {
      final PackageInfo pkg = await PackageInfo.fromPlatform();
      if (mounted && pkg.version.isNotEmpty) {
        setState(() {
          _versionLabel = 'MediRem ${pkg.version} (${pkg.buildNumber})';
        });
      }
    } catch (_) {}
  }

  Future<void> _reconcileQuietly() async {
    try {
      await ref.read(notificationServiceProvider).reconcileAll();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final UserSetting? settings = ref.watch(userSettingsStreamProvider).value;
    final List<Person> persons =
        ref.watch(personsStreamProvider).value ?? const <Person>[];
    final ThemeMode themeMode = ref.watch(themeModeProvider);
    final TimeFormatPreference timeFormat = ref.watch(
      timeFormatPreferenceProvider,
    );
    final bool simpleMode = ref.watch(simpleModeProvider);
    final bool sys24 = MediaQuery.alwaysUse24HourFormatOf(context);
    final DateTime now = ref.watch(clockProvider)();

    if (!_nameSynced && settings != null) {
      _nameSynced = true;
      _nameCtrl.text = settings.ownerName;
    }

    final int dayStartMinutes =
        settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;
    final List<String> slotTimes = <String>[
      settings?.defaultMorningTime ?? '08:00',
      settings?.defaultAfternoonTime ?? '13:30',
      settings?.defaultEveningTime ?? '20:00',
      settings?.defaultNightTime ?? '21:30',
    ];
    final int grace = settings?.graceWindowMinutes ?? 60;
    final int repeatCount = settings?.repeatCount ?? 2;
    final int repeatInterval = settings?.repeatIntervalMinutes ?? 10;
    final String sound = settings?.reminderSound ?? 'chime';
    final bool vibrate = settings?.vibrateEnabled ?? true;
    final bool refillEnabled = settings?.refillAlertsEnabled ?? true;
    final List<int> warnDays = SettingsRepository.parseRefillThresholds(
      settings?.refillThresholdsDays ?? '[5,2]',
    );
    final String refillAtHm = settings?.refillAlertTime ?? '09:00';
    final String tzMode = settings?.tzChangeMode ?? 'ask';
    final bool hideNames = settings?.lockScreenPrivacy ?? true;
    final bool appLock = settings?.appLockEnabled ?? false;
    final int lockDelay = settings?.appLockDelaySeconds ?? 0;
    final bool lidSound = settings?.soundEnabled ?? true;
    final bool reducedMotion = settings?.reducedMotion ?? false;

    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: <Widget>[
                // Top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: <Widget>[
                      Semantics(
                        button: true,
                        label: 'Back',
                        child: InkWell(
                          onTap: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/today');
                            }
                          },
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
                              AppIconType.back,
                              color: tokens.ink,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Settings',
                        style: AppTypography.serifHeader(
                          tokens,
                        ).copyWith(fontSize: 22),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    children: <Widget>[
                      // 1. Account card (top) - Guest state only in Phase 5
                      _card(
                        context,
                        children: <Widget>[
                          Text(
                            'You\'re using MediRem as a guest',
                            style: AppTypography.bodyBold(tokens),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Everything works without an account. Sign in only if you want to link family.',
                            style: AppTypography.small(tokens),
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            text: 'Sign in with Google',
                            isFullWidth: true,
                            onPressed: () => showComingSoon(
                              context,
                              title: 'Sign in with Google',
                              phaseNote:
                                  'Arrives in Phase 10 (Firebase & family mode)',
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text('Your name', style: AppTypography.small(tokens)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _nameCtrl,
                            maxLength: PersonRepository.maxNameLength,
                            textCapitalization: TextCapitalization.words,
                            style: AppTypography.body(tokens),
                            decoration: InputDecoration(
                              hintText: 'Your name',
                              counterText: '',
                              filled: true,
                              fillColor: tokens.bg,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  tokens.radiusCompartment,
                                ),
                              ),
                            ),
                            onSubmitted: (String value) {
                              unawaited(
                                ref
                                    .read(settingsRepositoryProvider)
                                    .setOwnerName(value),
                              );
                            },
                            onChanged: (String value) {
                              final String clean =
                                  PersonRepository.sanitizeName(value);
                              if (clean.isNotEmpty) {
                                unawaited(
                                  ref
                                      .read(settingsRepositoryProvider)
                                      .setOwnerName(clean),
                                );
                              }
                            },
                          ),
                        ],
                      ),

                      // 2. People on this phone
                      _sectionLabel(context, 'People on this phone'),
                      _card(
                        context,
                        children: <Widget>[
                          for (int i = 0; i < persons.length; i++) ...<Widget>[
                            if (i > 0) Divider(height: 1, color: tokens.line),
                            _personRow(context, persons[i]),
                          ],
                          if (persons.length <
                              PersonRepository.maxPersons) ...<Widget>[
                            const SizedBox(height: 8),
                            AppButton(
                              text: '+ Add a person',
                              variant: AppButtonVariant.soft,
                              isFullWidth: true,
                              onPressed: () =>
                                  showAddOrRenamePersonSheet(context, ref),
                            ),
                          ],
                        ],
                      ),

                      // 3. Reminders
                      _sectionLabel(context, 'Reminders'),
                      _card(
                        context,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              'Slot times quick-start new medicines. Changing them does not move existing medicines.',
                              style: AppTypography.small(tokens),
                            ),
                          ),
                          for (int i = 0; i < 4; i++) ...<Widget>[
                            if (i > 0) Divider(height: 1, color: tokens.line),
                            _stepperRow(
                              context,
                              title: const <String>[
                                'Morning',
                                'Afternoon',
                                'Evening',
                                'Night',
                              ][i],
                              valueText: _fmtHm(
                                slotTimes[i],
                                now: now,
                                timeFormat: timeFormat,
                                sys24: sys24,
                              ),
                              onMinus: () async {
                                final int cur =
                                    SlotCalculator.parseHmToMinutes(
                                      slotTimes[i],
                                    ) ??
                                    480;
                                await ref
                                    .read(settingsRepositoryProvider)
                                    .setDefaultSlotTime(i, (cur - 30) % 1440);
                              },
                              onPlus: () async {
                                final int cur =
                                    SlotCalculator.parseHmToMinutes(
                                      slotTimes[i],
                                    ) ??
                                    480;
                                await ref
                                    .read(settingsRepositoryProvider)
                                    .setDefaultSlotTime(i, (cur + 30) % 1440);
                              },
                            ),
                          ],
                          Divider(height: 1, color: tokens.line),
                          _stepperRow(
                            context,
                            title: 'Your day starts at',
                            subtitle:
                                'Doses after midnight count for the day before',
                            valueText: _fmtMinutes(
                              dayStartMinutes,
                              now: now,
                              timeFormat: timeFormat,
                              sys24: sys24,
                            ),
                            onMinus: dayStartMinutes > 120
                                ? () async {
                                    await ref
                                        .read(settingsRepositoryProvider)
                                        .setDayStartMinutes(
                                          dayStartMinutes - 30,
                                        );
                                    await _reconcileQuietly();
                                  }
                                : null,
                            onPlus: dayStartMinutes < 360
                                ? () async {
                                    await ref
                                        .read(settingsRepositoryProvider)
                                        .setDayStartMinutes(
                                          dayStartMinutes + 30,
                                        );
                                    await _reconcileQuietly();
                                  }
                                : null,
                          ),
                          Divider(height: 1, color: tokens.line),
                          _stepperRow(
                            context,
                            title: 'Count as missed after',
                            valueText: '$grace min',
                            onMinus: grace > 15
                                ? () => ref
                                      .read(settingsRepositoryProvider)
                                      .setGraceWindowMinutes(grace - 15)
                                : null,
                            onPlus: grace < 240
                                ? () => ref
                                      .read(settingsRepositoryProvider)
                                      .setGraceWindowMinutes(grace + 15)
                                : null,
                          ),
                          Divider(height: 1, color: tokens.line),
                          _statusRow(
                            context,
                            title: 'Notifications',
                            status: _notifAllowed
                                ? const StatusTag.ok('Allowed')
                                : const StatusTag.alert('Off'),
                            actionLabel: _notifAllowed ? null : 'Fix',
                            onAction: () => AppSettings.openAppSettings(
                              type: AppSettingsType.notification,
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _statusRow(
                            context,
                            title: 'Alarms & reminders',
                            subtitle: 'Needed to ring on time',
                            status: _exactAllowed
                                ? const StatusTag.ok('Allowed')
                                : const StatusTag.warn('Inexact'),
                            actionLabel: 'Fix',
                            onAction: () async {
                              try {
                                await ref
                                    .read(notificationServiceProvider)
                                    .requestExactAlarmsPermission();
                              } catch (_) {
                                await AppSettings.openAppSettings(
                                  type: AppSettingsType.notification,
                                );
                              }
                            },
                          ),
                          Divider(height: 1, color: tokens.line),
                          _stepperRow(
                            context,
                            title: 'Remind me again',
                            subtitle:
                                'If you don\'t answer. Stops as soon as you do.',
                            valueText: repeatCount == 0
                                ? 'Off'
                                : '$repeatCount×',
                            onMinus: repeatCount > 0
                                ? () async {
                                    await ref
                                        .read(settingsRepositoryProvider)
                                        .setRepeatConfig(
                                          repeatCount: repeatCount - 1,
                                        );
                                    await _reconcileQuietly();
                                  }
                                : null,
                            onPlus: repeatCount < 3
                                ? () async {
                                    await ref
                                        .read(settingsRepositoryProvider)
                                        .setRepeatConfig(
                                          repeatCount: repeatCount + 1,
                                        );
                                    await _reconcileQuietly();
                                  }
                                : null,
                          ),
                          if (repeatCount > 0) ...<Widget>[
                            Divider(height: 1, color: tokens.line),
                            _stepperRow(
                              context,
                              title: 'Wait between reminders',
                              valueText: '$repeatInterval min',
                              onMinus: repeatInterval > 5
                                  ? () async {
                                      await ref
                                          .read(settingsRepositoryProvider)
                                          .setRepeatConfig(
                                            intervalMinutes: repeatInterval - 5,
                                          );
                                      await _reconcileQuietly();
                                    }
                                  : null,
                              onPlus: repeatInterval < 30
                                  ? () async {
                                      await ref
                                          .read(settingsRepositoryProvider)
                                          .setRepeatConfig(
                                            intervalMinutes: repeatInterval + 5,
                                          );
                                      await _reconcileQuietly();
                                    }
                                  : null,
                            ),
                          ],
                          Divider(height: 1, color: tokens.line),
                          _segmentRow(
                            context,
                            title: 'Reminder sound',
                            options: const <(String, String)>[
                              ('chime', 'Chime'),
                              ('bell', 'Bell'),
                              ('soft', 'Soft'),
                            ],
                            current: sound,
                            onSelect: (String v) async {
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .setReminderSound(v);
                              await _reconcileQuietly();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context)
                                  ..clearSnackBars()
                                  ..showSnackBar(
                                    SnackBar(
                                      content: Text('Reminder sound: $v'),
                                    ),
                                  );
                              }
                            },
                          ),
                          Divider(height: 1, color: tokens.line),
                          _switchRow(
                            context,
                            title: 'Vibrate',
                            value: vibrate,
                            onChanged: (bool v) async {
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .setVibrateEnabled(v);
                              await _reconcileQuietly();
                            },
                          ),
                          Divider(height: 1, color: tokens.line),
                          _switchRow(
                            context,
                            title: 'Refill alerts',
                            value: refillEnabled,
                            onChanged: (bool v) async {
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .setRefillAlertsConfig(enabled: v);
                              await _reconcileQuietly();
                            },
                          ),
                          if (refillEnabled) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Warn me when about this many days are left:',
                                    style: AppTypography.small(tokens),
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: <Widget>[
                                      for (final int d in const <int>[
                                        10,
                                        7,
                                        5,
                                        3,
                                        2,
                                        1,
                                      ])
                                        InkWell(
                                          onTap: () async {
                                            final List<int> next =
                                                List<int>.from(warnDays);
                                            if (next.contains(d)) {
                                              if (next.length <= 1) {
                                                ScaffoldMessenger.of(context)
                                                  ..clearSnackBars()
                                                  ..showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Keep at least one',
                                                      ),
                                                    ),
                                                  );
                                                return;
                                              }
                                              next.remove(d);
                                            } else {
                                              next.add(d);
                                            }
                                            await ref
                                                .read(
                                                  settingsRepositoryProvider,
                                                )
                                                .setRefillAlertsConfig(
                                                  thresholdsDays: next,
                                                );
                                            await _reconcileQuietly();
                                          },
                                          borderRadius: BorderRadius.circular(
                                            tokens.radiusButton,
                                          ),
                                          child: Container(
                                            constraints: const BoxConstraints(
                                              minWidth: 46,
                                              minHeight: 44,
                                            ),
                                            alignment: Alignment.center,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              color: tokens.bg,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    tokens.radiusButton,
                                                  ),
                                              border: Border.all(
                                                color: warnDays.contains(d)
                                                    ? tokens.ink
                                                    : tokens.line,
                                                width: warnDays.contains(d)
                                                    ? tokens.selectedBorderWidth
                                                    : tokens.borderWidth,
                                              ),
                                            ),
                                            child: Text(
                                              '$d',
                                              style: AppTypography.smallBold(
                                                tokens,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Divider(height: 1, color: tokens.line),
                            _stepperRow(
                              context,
                              title: 'Tell me at',
                              valueText: _fmtHm(
                                refillAtHm,
                                now: now,
                                timeFormat: timeFormat,
                                sys24: sys24,
                              ),
                              onMinus: () async {
                                final int cur =
                                    SlotCalculator.parseHmToMinutes(
                                      refillAtHm,
                                    ) ??
                                    540;
                                final int next = (cur - 30).clamp(360, 1260);
                                final String hm =
                                    '${(next ~/ 60).toString().padLeft(2, '0')}:${(next % 60).toString().padLeft(2, '0')}';
                                await ref
                                    .read(settingsRepositoryProvider)
                                    .setRefillAlertsConfig(alertTimeHm: hm);
                                await _reconcileQuietly();
                              },
                              onPlus: () async {
                                final int cur =
                                    SlotCalculator.parseHmToMinutes(
                                      refillAtHm,
                                    ) ??
                                    540;
                                final int next = (cur + 30).clamp(360, 1260);
                                final String hm =
                                    '${(next ~/ 60).toString().padLeft(2, '0')}:${(next % 60).toString().padLeft(2, '0')}';
                                await ref
                                    .read(settingsRepositoryProvider)
                                    .setRefillAlertsConfig(alertTimeHm: hm);
                                await _reconcileQuietly();
                              },
                            ),
                          ],
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'My pharmacy',
                            subtitle:
                                settings?.myPharmacyName ?? 'Not saved yet',
                            onTap: () =>
                                showMyPharmacySheet(context, ref, settings),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Preview a refill alert',
                            onTap: () => showPreviewReminder(
                              context,
                              pillColor: tokens.soon,
                              pillShape: PillShape.capsule,
                              title: 'Amlodipine: about 4 days left',
                              subtitle:
                                  'MediRem · ${_fmtHm(refillAtHm, now: now, timeFormat: timeFormat, sys24: sys24)} · Refill',
                              reducedMotion: reducedMotion,
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _segmentRow(
                            context,
                            title: 'If my time zone changes',
                            options: const <(String, String)>[
                              ('ask', 'Ask me'),
                              ('follow', 'Follow phone'),
                              ('home', 'Keep home'),
                            ],
                            current: tzMode,
                            onSelect: (String v) async {
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .setTzChangeMode(v);
                              await _reconcileQuietly();
                            },
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Keep reminders reliable',
                            subtitle:
                                'Battery settings for Xiaomi, Oppo, Samsung',
                            onTap: () => showBatteryReliabilitySheet(context),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Do Not Disturb',
                            subtitle: 'How reminders behave',
                            onTap: () => showDndGuideSheet(context),
                          ),
                        ],
                      ),

                      // 4. Privacy and security
                      _sectionLabel(context, 'Privacy and security'),
                      _card(
                        context,
                        children: <Widget>[
                          _switchRow(
                            context,
                            title: 'Hide names on the lock screen',
                            value: hideNames,
                            onChanged: (bool v) async {
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .setLockScreenPrivacy(v);
                              await _reconcileQuietly();
                            },
                          ),
                          Divider(height: 1, color: tokens.line),
                          _switchRow(
                            context,
                            title: 'App lock',
                            value: appLock,
                            onChanged: (bool next) async {
                              if (next) {
                                final AppLockController lock = ref.read(
                                  appLockControllerProvider,
                                );
                                final bool supported = await lock
                                    .canProtectDevice();
                                if (!supported) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context)
                                      ..clearSnackBars()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Set up a screen lock or biometric on this phone first.',
                                          ),
                                        ),
                                      );
                                  }
                                  return;
                                }
                                final bool verified = await lock
                                    .authenticateToEnable();
                                if (!verified) return;
                              }
                              await ref
                                  .read(settingsRepositoryProvider)
                                  .setAppLockEnabled(next);
                            },
                          ),
                          if (appLock) ...<Widget>[
                            Divider(height: 1, color: tokens.line),
                            _segmentRow(
                              context,
                              title: 'Lock delay after leaving',
                              options: const <(String, String)>[
                                ('0', 'Immediately'),
                                ('60', '1 min'),
                                ('300', '5 min'),
                              ],
                              current: '$lockDelay',
                              onSelect: (String v) {
                                final int sec = int.tryParse(v) ?? 0;
                                unawaited(
                                  ref
                                      .read(settingsRepositoryProvider)
                                      .setAppLockDelaySeconds(sec),
                                );
                              },
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'One app lock covers everyone on this phone. When names are hidden, a locked phone shows "MediRem: time for a dose".',
                              style: AppTypography.small(tokens),
                            ),
                          ),
                        ],
                      ),

                      // 5. Backup and data
                      _sectionLabel(context, 'Backup and data'),
                      _card(
                        context,
                        children: <Widget>[
                          Text(
                            'No account and no cloud copy. Last backup: ${settings?.lastBackupDate != null ? TimeFormatter.formatLongDate(settings!.lastBackupDate!) : 'never'}',
                            style: AppTypography.small(tokens),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: AppButton(
                                  text: 'Back up now',
                                  variant: AppButtonVariant.soft,
                                  onPressed: () =>
                                      showBackupSheet(context, ref, now: now),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: AppButton(
                                  text: 'Restore',
                                  variant: AppButtonVariant.soft,
                                  onPressed: () =>
                                      showRestoreSheet(context, ref, now: now),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Deleted medicines',
                            onTap: () =>
                                showDeletedMedicinesSheet(context, ref),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Export my data',
                            onTap: () => confirmAndExportPlainData(
                              context,
                              ref,
                              now: now,
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Delete all data on this phone',
                            isDanger: true,
                            onTap: () =>
                                showDeleteAllDataConfirmSheet(context, ref),
                          ),
                        ],
                      ),

                      // 6. Appearance
                      _sectionLabel(context, 'Appearance'),
                      _card(
                        context,
                        children: <Widget>[
                          _segmentRow(
                            context,
                            title: 'Theme',
                            options: const <(String, String)>[
                              ('system', 'System'),
                              ('light', 'Light'),
                              ('dark', 'Dark'),
                            ],
                            current: ThemeModeNotifier.toStorage(themeMode),
                            onSelect: (String v) => ref
                                .read(themeModeProvider.notifier)
                                .setMode(ThemeModeNotifier.fromStorage(v)),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _segmentRow(
                            context,
                            title: 'Time format',
                            options: const <(String, String)>[
                              ('system', 'System'),
                              ('12h', '12-hour'),
                              ('24h', '24-hour'),
                            ],
                            current: timeFormat.storageValue,
                            onSelect: (String v) => ref
                                .read(settingsRepositoryProvider)
                                .setTimeFormat(
                                  TimeFormatPreference.fromStorage(v),
                                ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _switchRow(
                            context,
                            title: 'Larger text',
                            value: simpleMode,
                            onChanged: (bool v) => ref
                                .read(simpleModeProvider.notifier)
                                .setEnabled(v),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _switchRow(
                            context,
                            title: 'Lid sound',
                            value: lidSound,
                            onChanged: (bool v) => ref
                                .read(settingsRepositoryProvider)
                                .setSoundEnabled(v),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _switchRow(
                            context,
                            title: 'Reduce motion',
                            value: reducedMotion,
                            onChanged: (bool v) => ref
                                .read(settingsRepositoryProvider)
                                .setReducedMotion(v),
                          ),
                        ],
                      ),

                      // 7. Help and support
                      _sectionLabel(context, 'Help and support'),
                      _card(
                        context,
                        children: <Widget>[
                          _navRow(
                            context,
                            title: 'Help and FAQ',
                            onTap: () => showSettingsInfoSheet(
                              context,
                              title: 'Help and FAQ',
                              body:
                                  '• Open a compartment lid to view that time slot.\n'
                                  '• Missed doses keep their planned time; tap "I took it" to log the actual time.\n'
                                  '• Your tray stays encrypted on this phone. Create a passphrase backup regularly.',
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Report a problem',
                            onTap: () => showReportProblemSheet(context, ref),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Send feedback',
                            onTap: () async {
                              await composeEmail(
                                links: ref.read(externalLinksGatewayProvider),
                                toEmail: AppConstants.supportEmail,
                                subject: 'MediRem feedback',
                                body: '',
                              );
                            },
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Rate MediRem',
                            onTap: () => showSettingsInfoSheet(
                              context,
                              title: 'Rate MediRem',
                              body:
                                  'Store listing links open once MediRem is published on Google Play and the App Store.',
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Share the app',
                            onTap: () => SharePlus.instance.share(
                              ShareParams(
                                text:
                                    'Try MediRem — a quiet, private pill-box reminder on your phone.',
                              ),
                            ),
                          ),
                        ],
                      ),

                      // 8. About
                      _sectionLabel(context, 'About'),
                      _card(
                        context,
                        children: <Widget>[
                          _navRow(
                            context,
                            title: 'About MediRem',
                            onTap: () => showSettingsInfoSheet(
                              context,
                              title: 'About MediRem',
                              body:
                                  'MediRem is a pill organizer for your pocket: open the right compartment, take your pills, close the lid. Your data stays on your phone, encrypted, unless you choose to back it up or link family.\n\n$_versionLabel',
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Medical disclaimer',
                            onTap: () => showSettingsInfoSheet(
                              context,
                              title: 'Medical disclaimer',
                              body: kMedicalDisclaimerText,
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Privacy policy',
                            onTap: () => showSettingsInfoSheet(
                              context,
                              title: 'Privacy policy (draft)',
                              body:
                                  'MediRem keeps your medicines, schedules, and dose history encrypted on your phone. Nothing is sent to third-party analytics or advertisers. Hosted policy URL and legal review will be finalized before store release.',
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Terms of use',
                            onTap: () => showSettingsInfoSheet(
                              context,
                              title: 'Terms of use (draft)',
                              body:
                                  '$kMedicalDisclaimerText\n\nHosted terms URL and legal review will be finalized before store release.',
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Open-source licences',
                            onTap: () => showLicensePage(
                              context: context,
                              applicationName: AppConstants.appDisplayName,
                              applicationVersion: _versionLabel,
                            ),
                          ),
                          Divider(height: 1, color: tokens.line),
                          _navRow(
                            context,
                            title: 'Replay welcome',
                            onTap: () => context.push('/onboarding?replay=1'),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 2),
                            child: Text(
                              _versionLabel,
                              style: AppTypography.small(tokens),
                            ),
                          ),
                        ],
                      ),

                      // 9. Developer (compiled out of release builds)
                      if (kDebugMode && widget.includeDeveloperInDebug)
                        ..._buildDeveloperSection(context, now),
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

  List<Widget> _buildDeveloperSection(BuildContext context, DateTime now) {
    final tokens = context.tokens;
    return <Widget>[
      _sectionLabel(context, 'Developer (debug builds only)'),
      _card(
        context,
        children: <Widget>[
          _navRow(
            context,
            title: 'Load sample data',
            onTap: () async {
              final AppDatabase db = ref.read(databaseProvider);
              await DemoSeed.seedDemoData(db, includeHistory: true);
              await _reconcileQuietly();
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    const SnackBar(content: Text('Loaded sample data')),
                  );
              }
            },
          ),
          Divider(height: 1, color: tokens.line),
          _navRow(
            context,
            title: 'Clear sample data',
            onTap: () async {
              try {
                await ref.read(notificationServiceProvider).cancelAll();
              } catch (_) {}
              await ref.read(dataManagementRepositoryProvider).deleteAllData();
              await ref.read(settingsRepositoryProvider).getSettings();
              final AppDatabase db = ref.read(databaseProvider);
              final List<Person> ps = await db.select(db.persons).get();
              if (ps.isEmpty) {
                await db
                    .into(db.persons)
                    .insert(
                      PersonsCompanion.insert(
                        name: 'Me',
                        isOwner: const Value<bool>(true),
                      ),
                    );
              }
              await ref
                  .read(settingsRepositoryProvider)
                  .setOnboardingCompleted(true);
              ref.read(selectedPersonProvider.notifier).select(1);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                  ..clearSnackBars()
                  ..showSnackBar(
                    const SnackBar(content: Text('Cleared sample data')),
                  );
              }
            },
          ),
          Divider(height: 1, color: tokens.line),
          _navRow(
            context,
            title: 'Open Dev data viewer',
            onTap: () => context.push('/dev-data'),
          ),
        ],
      ),
    ];
  }

  Widget _sectionLabel(BuildContext context, String label) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 6),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.micro(tokens).copyWith(fontSize: 11.5),
      ),
    );
  }

  Widget _card(BuildContext context, {required List<Widget> children}) {
    final tokens = context.tokens;
    return Material(
      color: tokens.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        side: BorderSide(color: tokens.line, width: tokens.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }

  Widget _personRow(BuildContext context, Person person) {
    final tokens = context.tokens;
    final String initial = person.name.isEmpty
        ? '?'
        : person.name[0].toUpperCase();
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tokens.tray,
              border: Border.all(color: tokens.line, width: 1.5),
            ),
            child: Text(initial, style: AppTypography.smallBold(tokens)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(person.name, style: AppTypography.bodyBold(tokens)),
          ),
          AppButton(
            text: 'Rename',
            variant: AppButtonVariant.soft,
            onPressed: () =>
                showAddOrRenamePersonSheet(context, ref, editing: person),
          ),
          if (!person.isOwner) ...<Widget>[
            const SizedBox(width: 6),
            AppButton(
              text: 'Remove',
              variant: AppButtonVariant.danger,
              onPressed: () =>
                  showRemovePersonConfirmSheet(context, ref, person),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stepperRow(
    BuildContext context, {
    required String title,
    String? subtitle,
    required String valueText,
    VoidCallback? onMinus,
    VoidCallback? onPlus,
  }) {
    final tokens = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTypography.body(tokens)),
                if (subtitle != null)
                  Text(subtitle, style: AppTypography.small(tokens)),
              ],
            ),
          ),
          _stepBtn(context, 'Decrease $title', '−', onMinus),
          SizedBox(
            width: 82,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valueText,
                textAlign: TextAlign.center,
                style: AppTypography.bodyBold(tokens),
              ),
            ),
          ),
          _stepBtn(context, 'Increase $title', '+', onPlus),
        ],
      ),
    );
  }

  Widget _stepBtn(
    BuildContext context,
    String label,
    String text,
    VoidCallback? onTap,
  ) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.circular(tokens.radiusButton),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Text(text, style: AppTypography.section(tokens)),
        ),
      ),
    );
  }

  Widget _statusRow(
    BuildContext context, {
    required String title,
    String? subtitle,
    required Widget status,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final tokens = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppTypography.body(tokens)),
                if (subtitle != null)
                  Text(subtitle, style: AppTypography.small(tokens)),
              ],
            ),
          ),
          status,
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(width: 8),
            AppButton(
              text: actionLabel,
              variant: AppButtonVariant.soft,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }

  Widget _switchRow(
    BuildContext context, {
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final tokens = context.tokens;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Semantics(
        toggled: value,
        label: title,
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title, style: AppTypography.body(tokens)),
          value: value,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _segmentRow(
    BuildContext context, {
    required String title,
    required List<(String, String)> options,
    required String current,
    required ValueChanged<String> onSelect,
  }) {
    final tokens = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.body(tokens)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: tokens.bg,
              borderRadius: BorderRadius.circular(tokens.radiusButton),
              border: Border.all(color: tokens.line, width: tokens.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                for (final (String key, String label) in options)
                  Expanded(
                    child: InkWell(
                      onTap: () => onSelect(key),
                      borderRadius: BorderRadius.circular(tokens.radiusButton),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 40),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: current == key
                              ? tokens.ink
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(
                            tokens.radiusButton,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              label,
                              style: AppTypography.smallBold(tokens).copyWith(
                                color: current == key ? tokens.on : tokens.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navRow(
    BuildContext context, {
    required String title,
    String? subtitle,
    bool isDanger = false,
    required VoidCallback onTap,
  }) {
    final tokens = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    title,
                    style: AppTypography.body(
                      tokens,
                    ).copyWith(color: isDanger ? tokens.miss : tokens.ink),
                  ),
                  if (subtitle != null)
                    Text(subtitle, style: AppTypography.small(tokens)),
                ],
              ),
            ),
            AppIcon(
              AppIconType.chevron,
              color: isDanger ? tokens.miss : tokens.mute,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  String _fmtHm(
    String hm, {
    required DateTime now,
    required TimeFormatPreference timeFormat,
    required bool sys24,
  }) {
    final int mins = SlotCalculator.parseHmToMinutes(hm) ?? 480;
    return _fmtMinutes(mins, now: now, timeFormat: timeFormat, sys24: sys24);
  }

  String _fmtMinutes(
    int mins, {
    required DateTime now,
    required TimeFormatPreference timeFormat,
    required bool sys24,
  }) {
    final DateTime dt = DateTime(
      now.year,
      now.month,
      now.day,
      mins ~/ 60,
      mins % 60,
    );
    return TimeFormatter.formatTime(
      dt,
      preference: timeFormat,
      systemUses24Hour: sys24,
    );
  }
}
