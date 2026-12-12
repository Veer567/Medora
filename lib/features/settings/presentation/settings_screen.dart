import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/audio/sound_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/formatting/time_formatter.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/platform/external_links.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/medirem_theme_tokens.dart';
import '../../../core/theme/theme_mode_provider.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../../data/dev/demo_seed.dart';
import '../../../data/notifications/notification_service.dart';
import '../../../data/repositories/data_management_repository.dart';
import '../../../data/repositories/person_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../../data/security/app_lock_service.dart';
import '../../family/presentation/widgets/account_sheets.dart';
import '../../people/presentation/people_sheets.dart';
import '../../pharmacies/presentation/widgets/nearby_pharmacies_l10n.dart';
import '../../pharmacies/presentation/widgets/pharmacy_sheet.dart';
import '../../reminders/presentation/widgets/preview_reminder_banner.dart';
import '../../reminders/presentation/widgets/timezone_change_sheet.dart';
import '../../today/application/today_providers.dart';
import 'widgets/backup_restore_sheets.dart';
import 'widgets/legal_and_info_sheets.dart';
import 'widgets/report_problem_sheet.dart';

final batteryWarningDismissedProvider =
    NotifierProvider<BatteryWarningDismissedNotifier, bool>(
      BatteryWarningDismissedNotifier.new,
    );

class BatteryWarningDismissedNotifier extends Notifier<bool> {
  static const String _storageKey = 'medora_battery_warning_dismissed_v1';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  bool _loaded = false;

  @override
  bool build() {
    if (!_loaded) {
      _loaded = true;
      unawaited(_restore());
    }
    return false;
  }

  Future<void> _restore() async {
    try {
      final String? saved = await _storage.read(key: _storageKey);
      if (saved == '1' && !state) {
        state = true;
      }
    } catch (_) {}
  }

  Future<void> dismiss() async {
    state = true;
    try {
      await _storage.write(key: _storageKey, value: '1');
    } catch (_) {}
  }
}

class ReminderHealthStatus {
  const ReminderHealthStatus({
    this.notificationsAllowed = true,
    this.exactAlarmsAllowed = true,
    this.batteryUnrestricted = true,
  });

  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;
  final bool batteryUnrestricted;

  bool get hasIssue =>
      !notificationsAllowed || !exactAlarmsAllowed || !batteryUnrestricted;
}

typedef ReminderHealthChecker = Future<ReminderHealthStatus> Function();

final reminderHealthCheckerProvider = Provider<ReminderHealthChecker>((
  Ref ref,
) {
  final NotificationService notif = ref.watch(notificationServiceProvider);
  const MethodChannel channel = MethodChannel('com.vir.medirem/platform_info');
  return () async {
    bool n = true;
    bool e = true;
    bool b = true;
    try {
      n = await notif.areNotificationsEnabled();
      e = await notif.canScheduleExact();
    } catch (_) {}
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        b =
            await channel.invokeMethod<bool>(
              'isIgnoringBatteryOptimizations',
            ) ??
            true;
      } catch (_) {}
    }
    return ReminderHealthStatus(
      notificationsAllowed: n,
      exactAlarmsAllowed: e,
      batteryUnrestricted: b,
    );
  };
});

enum _SettingsPage {
  home,
  easy,
  people,
  reminders,
  refills,
  privacy,
  backup,
  appearance,
  help,
}

/// Full-screen Settings hub and sub-pages (MEDIREM_SPEC.md §3.11, §3.14–3.25).
///
/// The home view stays intentionally short: guest/account card, a conditional
/// red "Fix" card only when reminder permissions are at risk, and 7 summary
/// rows that open focused full-screen sub-pages.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.includeDeveloperInDebug = true});

  /// Allows widget tests to assert behaviour with Developer UI disabled even
  /// under `flutter test` (`kDebugMode == true`). In release builds, `kDebugMode`
  /// is compile-time false, stripping the Developer section completely.
  final bool includeDeveloperInDebug;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen>
    with WidgetsBindingObserver {
  final TextEditingController _nameCtrl = TextEditingController();
  bool _nameSynced = false;
  bool _notifAllowed = true;
  bool _exactAllowed = true;
  bool _batteryUnrestricted = true;
  String _versionLabel = 'Medora 2.0.0 (1)';
  String _shortVersionLabel = 'Version 2.0.0';

  _SettingsPage _page = _SettingsPage.home;
  bool _advancedExpanded = false;
  int _versionTapCount = 0;
  bool _developerUnlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check notifications, exact alarms, and battery settings when returning
    // from Android/iOS system settings so resolved warnings disappear at once.
    if (state == AppLifecycleState.resumed) {
      unawaited(_loadStatus());
    }
  }

  Future<void> _loadStatus() async {
    try {
      final ReminderHealthStatus status = await ref.read(
        reminderHealthCheckerProvider,
      )();
      if (mounted) {
        setState(() {
          _notifAllowed = status.notificationsAllowed;
          _exactAllowed = status.exactAlarmsAllowed;
          _batteryUnrestricted = status.batteryUnrestricted;
        });
      }
    } catch (_) {}

    try {
      final PackageInfo pkg = await PackageInfo.fromPlatform();
      if (mounted && pkg.version.isNotEmpty) {
        final String versionStr = pkg.version;
        setState(() {
          _versionLabel = 'Medora $versionStr (${pkg.buildNumber})';
          _shortVersionLabel = versionStr;
        });
      }
    } catch (_) {
      _shortVersionLabel = '2.0.0';
    }
  }

  Future<void> _reconcileQuietly() async {
    try {
      await ref.read(notificationServiceProvider).reconcileAll();
    } catch (_) {}
  }

  void _openSubPage(_SettingsPage target) {
    setState(() {
      _page = target;
    });
  }

  void _handleBack(BuildContext context) {
    if (_page != _SettingsPage.home) {
      setState(() {
        _page = _SettingsPage.home;
      });
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/today');
    }
  }

  String _pageTitle(BuildContext context, _SettingsPage page) {
    final AppLocalizations l10n = pharmacyL10n(context);
    switch (page) {
      case _SettingsPage.home:
        return l10n.settingsTitle;
      case _SettingsPage.easy:
        return l10n.easyModeTitle;
      case _SettingsPage.people:
        return l10n.settingsPeople;
      case _SettingsPage.reminders:
        return l10n.settingsReminders;
      case _SettingsPage.refills:
        return l10n.settingsRefills;
      case _SettingsPage.privacy:
        return l10n.settingsPrivacy;
      case _SettingsPage.backup:
        return l10n.settingsBackup;
      case _SettingsPage.appearance:
        return l10n.settingsAppearance;
      case _SettingsPage.help:
        return l10n.settingsHelp;
    }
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

    final Widget pageBody = switch (_page) {
      _SettingsPage.home => _buildHomePage(
        context,
        tokens: tokens,
        settings: settings,
        persons: persons,
        slotTimes: slotTimes,
        refillEnabled: refillEnabled,
        warnDays: warnDays,
        hideNames: hideNames,
        appLock: appLock,
        themeMode: themeMode,
        timeFormat: timeFormat,
        now: now,
        sys24: sys24,
      ),
      _SettingsPage.easy => _buildEasyPage(context, tokens, settings),
      _SettingsPage.people => _buildPeoplePage(context, tokens, persons),
      _SettingsPage.reminders => _buildRemindersPage(
        context,
        tokens: tokens,
        slotTimes: slotTimes,
        grace: grace,
        dayStartMinutes: dayStartMinutes,
        repeatCount: repeatCount,
        repeatInterval: repeatInterval,
        sound: sound,
        vibrate: vibrate,
        tzMode: tzMode,
        timeFormat: timeFormat,
        now: now,
        sys24: sys24,
      ),
      _SettingsPage.refills => _buildRefillsPage(
        context,
        tokens: tokens,
        settings: settings,
        refillEnabled: refillEnabled,
        warnDays: warnDays,
        refillAtHm: refillAtHm,
        timeFormat: timeFormat,
        now: now,
        sys24: sys24,
      ),
      _SettingsPage.privacy => _buildPrivacyPage(
        context,
        tokens: tokens,
        hideNames: hideNames,
        appLock: appLock,
        lockDelay: lockDelay,
      ),
      _SettingsPage.backup => _buildBackupPage(
        context,
        tokens: tokens,
        settings: settings,
        now: now,
      ),
      _SettingsPage.appearance => _buildAppearancePage(
        context,
        tokens: tokens,
        themeMode: themeMode,
        timeFormat: timeFormat,
        simpleMode: simpleMode,
        lidSound: lidSound,
        reducedMotion: reducedMotion,
      ),
      _SettingsPage.help => _buildHelpPage(
        context,
        tokens: tokens,
        now: now,
        refillAtHm: refillAtHm,
        timeFormat: timeFormat,
        sys24: sys24,
        reducedMotion: reducedMotion,
      ),
    };

    return PopScope(
      canPop: _page == _SettingsPage.home,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop && _page != _SettingsPage.home) {
          setState(() {
            _page = _SettingsPage.home;
          });
        }
      },
      child: Scaffold(
        backgroundColor: tokens.bg,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Row(
                      children: <Widget>[
                        Semantics(
                          button: true,
                          label: pharmacyL10n(context).actionBack,
                          child: InkWell(
                            onTap: () => _handleBack(context),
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
                        Expanded(
                          child: Text(
                            _pageTitle(context, _page),
                            style: AppTypography.serifHeader(
                              tokens,
                            ).copyWith(fontSize: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      key: ValueKey<_SettingsPage>(_page),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                      children: <Widget>[pageBody],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomePage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required UserSetting? settings,
    required List<Person> persons,
    required List<String> slotTimes,
    required bool refillEnabled,
    required List<int> warnDays,
    required bool hideNames,
    required bool appLock,
    required ThemeMode themeMode,
    required TimeFormatPreference timeFormat,
    required DateTime now,
    required bool sys24,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    final String peopleSummary = persons.isEmpty
        ? l10n.personMe
        : persons.map((Person p) => p.name).join(', ');
    final String remindersSummary = slotTimes
        .map(
          (String hm) =>
              _fmtHm(hm, now: now, timeFormat: timeFormat, sys24: sys24),
        )
        .join(' · ');
    final String refillsSummary = _refillsSummary(
      l10n,
      refillEnabled,
      warnDays,
    );
    final String privacySummary =
        '${hideNames ? l10n.namesHiddenLock : l10n.namesShownLock}'
        '${appLock ? ' · ${l10n.appLockOnSummary}' : ''}';
    final String backupSummary = l10n.lastBackupSummary(
      settings?.lastBackupDate != null
          ? TimeFormatter.formatLongDate(settings!.lastBackupDate!)
          : l10n.neverLabel,
    );
    final String appearanceSummary = l10n.appearanceSummaryText(
      _themeLabel(l10n, themeMode),
      _timeFormatLabel(l10n, timeFormat),
    );
    final bool batteryDismissed = ref.watch(batteryWarningDismissedProvider);
    final bool showBatteryWarning = !_batteryUnrestricted && !batteryDismissed;
    final bool needsReminderFix =
        !_notifAllowed || !_exactAllowed || showBatteryWarning;
    final String cleanShortVersion = _shortVersionLabel.startsWith('Version ')
        ? _shortVersionLabel.substring('Version '.length)
        : _shortVersionLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // 1. Account card (top) - Guest or Signed-in state (Spec §3.11 & §3.17)
        _card(
          context,
          children: <Widget>[
            const SettingsAccountSection(),
            const SizedBox(height: 14),
            Text(l10n.settingsYourName, style: AppTypography.small(tokens)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtrl,
              maxLength: PersonRepository.maxNameLength,
              textCapitalization: TextCapitalization.words,
              style: AppTypography.body(tokens),
              decoration: InputDecoration(
                hintText: l10n.settingsYourName,
                counterText: '',
                filled: true,
                fillColor: tokens.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(tokens.radiusCompartment),
                ),
              ),
              onSubmitted: (String value) {
                unawaited(
                  ref.read(settingsRepositoryProvider).setOwnerName(value),
                );
              },
              onChanged: (String value) {
                final String clean = PersonRepository.sanitizeName(value);
                if (clean.isNotEmpty) {
                  unawaited(
                    ref.read(settingsRepositoryProvider).setOwnerName(clean),
                  );
                }
              },
            ),
          ],
        ),

        // 2. Conditional Fix card — shown ONLY when something is wrong
        if (needsReminderFix) ...<Widget>[
          const SizedBox(height: 14),
          _alertCard(
            context,
            tokens: tokens,
            l10n: l10n,
            notifAllowed: _notifAllowed,
            exactAllowed: _exactAllowed,
            batteryUnrestricted: _batteryUnrestricted,
          ),
        ],

        // 3. Short home list (Easy mode + 7 summary rows)
        const SizedBox(height: 14),
        _card(
          context,
          children: <Widget>[
            _navRow(
              context,
              title: l10n.easyModeTitle,
              subtitle: (settings?.easyModeEnabled ?? false)
                  ? l10n.easyModeOnLabel
                  : l10n.easyModeOffLabel,
              onTap: () => _openSubPage(_SettingsPage.easy),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsPeople,
              subtitle: peopleSummary,
              onTap: () => _openSubPage(_SettingsPage.people),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsReminders,
              subtitle: remindersSummary,
              onTap: () => _openSubPage(_SettingsPage.reminders),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsRefills,
              subtitle: refillsSummary,
              onTap: () => _openSubPage(_SettingsPage.refills),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsPrivacy,
              subtitle: privacySummary,
              onTap: () => _openSubPage(_SettingsPage.privacy),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsBackup,
              subtitle: backupSummary,
              onTap: () => _openSubPage(_SettingsPage.backup),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsAppearance,
              subtitle: appearanceSummary,
              onTap: () => _openSubPage(_SettingsPage.appearance),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.settingsHelp,
              subtitle: l10n.versionShort(cleanShortVersion),
              onTap: () => _openSubPage(_SettingsPage.help),
            ),
          ],
        ),
      ],
    );
  }

  Widget _alertCard(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required AppLocalizations l10n,
    required bool notifAllowed,
    required bool exactAllowed,
    required bool batteryUnrestricted,
  }) {
    final bool onlyBatteryIssue =
        notifAllowed && exactAllowed && !batteryUnrestricted;
    final String reason = !notifAllowed
        ? l10n.alertNotifsOff
        : !exactAllowed
        ? l10n.alertExactOff
        : l10n.alertBatterySaving;
    return Material(
      color: tokens.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        side: BorderSide(color: tokens.miss, width: tokens.borderWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                AppIcon(AppIconType.alert, size: 18, color: tokens.miss),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.remindersMayBeLate,
                    style: AppTypography.bodyBold(tokens),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(reason, style: AppTypography.small(tokens)),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: l10n.actionFix,
                    isFullWidth: true,
                    onPressed: () async {
                      if (!notifAllowed) {
                        await AppSettings.openAppSettings(
                          type: AppSettingsType.notification,
                        );
                      } else if (!exactAllowed) {
                        try {
                          await ref
                              .read(notificationServiceProvider)
                              .requestExactAlarmsPermission();
                        } catch (_) {
                          await AppSettings.openAppSettings(
                            type: AppSettingsType.notification,
                          );
                        }
                      } else {
                        if (context.mounted) {
                          await showBatteryReliabilitySheet(context);
                        }
                      }
                      await _loadStatus();
                    },
                  ),
                ),
                if (onlyBatteryIssue) ...<Widget>[
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppButton(
                      text: l10n.actionDismiss,
                      variant: AppButtonVariant.soft,
                      isFullWidth: true,
                      onPressed: () => ref
                          .read(batteryWarningDismissedProvider.notifier)
                          .dismiss(),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEasyPage(
    BuildContext context,
    MediRemThemeTokens tokens,
    UserSetting? settings,
  ) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return _card(
      context,
      children: <Widget>[
        Text(l10n.easyModeIntroTitle, style: AppTypography.bodyBold(tokens)),
        const SizedBox(height: 6),
        Text(l10n.easyModeIntroBody, style: AppTypography.small(tokens)),
        const SizedBox(height: 14),
        AppButton(
          text: l10n.easyModeSetupButton,
          isFullWidth: true,
          onPressed: () => context.push('/easy-setup'),
        ),
      ],
    );
  }

  Widget _buildPeoplePage(
    BuildContext context,
    MediRemThemeTokens tokens,
    List<Person> persons,
  ) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return _card(
      context,
      children: <Widget>[
        for (int i = 0; i < persons.length; i++) ...<Widget>[
          if (i > 0) Divider(height: 1, color: tokens.line),
          _personRow(context, persons[i]),
        ],
        if (persons.length < PersonRepository.maxPersons) ...<Widget>[
          const SizedBox(height: 8),
          AppButton(
            text: l10n.addPersonButton,
            variant: AppButtonVariant.soft,
            isFullWidth: true,
            onPressed: () => showAddOrRenamePersonSheet(context, ref),
          ),
        ],
      ],
    );
  }

  Widget _buildRemindersPage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required List<String> slotTimes,
    required int grace,
    required int dayStartMinutes,
    required int repeatCount,
    required int repeatInterval,
    required String sound,
    required bool vibrate,
    required String tzMode,
    required TimeFormatPreference timeFormat,
    required DateTime now,
    required bool sys24,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    final List<String> slotLabels = <String>[
      l10n.slotMorning,
      l10n.slotAfternoon,
      l10n.slotEvening,
      l10n.slotNight,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _card(
          context,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                l10n.slotTimesHelp,
                style: AppTypography.small(tokens),
              ),
            ),
            for (int i = 0; i < 4; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: tokens.line),
              _stepperRow(
                context,
                title: slotLabels[i],
                valueText: _fmtHm(
                  slotTimes[i],
                  now: now,
                  timeFormat: timeFormat,
                  sys24: sys24,
                ),
                onMinus: () async {
                  final int cur =
                      SlotCalculator.parseHmToMinutes(slotTimes[i]) ?? 480;
                  await ref
                      .read(settingsRepositoryProvider)
                      .setDefaultSlotTime(i, (cur - 30) % 1440);
                },
                onPlus: () async {
                  final int cur =
                      SlotCalculator.parseHmToMinutes(slotTimes[i]) ?? 480;
                  await ref
                      .read(settingsRepositoryProvider)
                      .setDefaultSlotTime(i, (cur + 30) % 1440);
                },
              ),
            ],
          ],
        ),
        if (!_advancedExpanded) ...<Widget>[
          const SizedBox(height: 14),
          _card(
            context,
            children: <Widget>[
              _navRow(
                context,
                title: l10n.advancedTitle,
                subtitle: l10n.advancedSubtitle,
                onTap: () => setState(() => _advancedExpanded = true),
              ),
            ],
          ),
        ] else ...<Widget>[
          _sectionLabel(context, l10n.advancedTitle),
          _card(
            context,
            children: <Widget>[
              _stepperRow(
                context,
                title: l10n.countMissedAfter,
                valueText: l10n.minutesShort(grace),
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
              _stepperRow(
                context,
                title: l10n.dayStartsAt,
                subtitle: l10n.dayStartsSubtitle,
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
                            .setDayStartMinutes(dayStartMinutes - 30);
                        await _reconcileQuietly();
                      }
                    : null,
                onPlus: dayStartMinutes < 360
                    ? () async {
                        await ref
                            .read(settingsRepositoryProvider)
                            .setDayStartMinutes(dayStartMinutes + 30);
                        await _reconcileQuietly();
                      }
                    : null,
              ),
              Divider(height: 1, color: tokens.line),
              _stepperRow(
                context,
                title: l10n.remindAgainTitle,
                subtitle: l10n.remindAgainSubtitle,
                valueText: repeatCount == 0 ? l10n.offLabel : '$repeatCount×',
                onMinus: repeatCount > 0
                    ? () async {
                        await ref
                            .read(settingsRepositoryProvider)
                            .setRepeatConfig(repeatCount: repeatCount - 1);
                        await _reconcileQuietly();
                      }
                    : null,
                onPlus: repeatCount < 3
                    ? () async {
                        await ref
                            .read(settingsRepositoryProvider)
                            .setRepeatConfig(repeatCount: repeatCount + 1);
                        await _reconcileQuietly();
                      }
                    : null,
              ),
              if (repeatCount > 0) ...<Widget>[
                Divider(height: 1, color: tokens.line),
                _stepperRow(
                  context,
                  title: l10n.waitBetweenReminders,
                  valueText: l10n.minutesShort(repeatInterval),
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
                title: l10n.reminderSoundTitle,
                options: <(String, String)>[
                  ('chime', l10n.soundChime),
                  ('bell', l10n.soundBell),
                  ('soft', l10n.soundSoft),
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
                          content: Text('${l10n.reminderSoundTitle}: $v'),
                        ),
                      );
                  }
                },
              ),
              Divider(height: 1, color: tokens.line),
              _switchRow(
                context,
                title: l10n.vibrateTitle,
                value: vibrate,
                onChanged: (bool v) async {
                  await ref
                      .read(settingsRepositoryProvider)
                      .setVibrateEnabled(v);
                  await _reconcileQuietly();
                },
              ),
              Divider(height: 1, color: tokens.line),
              _segmentRow(
                context,
                title: l10n.tzChangeTitle,
                options: <(String, String)>[
                  ('ask', l10n.tzAsk),
                  ('follow', l10n.tzFollow),
                  ('home', l10n.tzHome),
                ],
                current: tzMode,
                onSelect: (String v) async {
                  await ref.read(settingsRepositoryProvider).setTzChangeMode(v);
                  await _reconcileQuietly();
                },
              ),
              Divider(height: 1, color: tokens.line),
              _navRow(
                context,
                title: l10n.batteryReliableTitle,
                subtitle: l10n.batteryReliableSubtitle,
                onTap: () => showBatteryReliabilitySheet(context),
              ),
              Divider(height: 1, color: tokens.line),
              _navRow(
                context,
                title: l10n.dndTitle,
                subtitle: l10n.dndSubtitle,
                onTap: () => showDndGuideSheet(context),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  label: l10n.hideAdvanced,
                  child: InkWell(
                    onTap: () => setState(() => _advancedExpanded = false),
                    borderRadius: BorderRadius.circular(tokens.radiusButton),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        l10n.hideAdvanced,
                        style: AppTypography.smallBold(tokens).copyWith(
                          color: tokens.mute,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildRefillsPage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required UserSetting? settings,
    required bool refillEnabled,
    required List<int> warnDays,
    required String refillAtHm,
    required TimeFormatPreference timeFormat,
    required DateTime now,
    required bool sys24,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return _card(
      context,
      children: <Widget>[
        _switchRow(
          context,
          title: l10n.refillAlertsTitle,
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
                Text(l10n.warnMeDaysLabel, style: AppTypography.small(tokens)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final int d in const <int>[10, 7, 5, 3, 2, 1])
                      InkWell(
                        onTap: () async {
                          final List<int> next = List<int>.from(warnDays);
                          if (next.contains(d)) {
                            if (next.length <= 1) {
                              ScaffoldMessenger.of(context)
                                ..clearSnackBars()
                                ..showSnackBar(
                                  SnackBar(content: Text(l10n.keepAtLeastOne)),
                                );
                              return;
                            }
                            next.remove(d);
                          } else {
                            next.add(d);
                          }
                          await ref
                              .read(settingsRepositoryProvider)
                              .setRefillAlertsConfig(thresholdsDays: next);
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
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: tokens.bg,
                            borderRadius: BorderRadius.circular(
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
                            style: AppTypography.smallBold(tokens),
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
            title: l10n.tellMeAt,
            valueText: _fmtHm(
              refillAtHm,
              now: now,
              timeFormat: timeFormat,
              sys24: sys24,
            ),
            onMinus: () async {
              final int cur =
                  SlotCalculator.parseHmToMinutes(refillAtHm) ?? 540;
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
                  SlotCalculator.parseHmToMinutes(refillAtHm) ?? 540;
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
          title: l10n.myPharmacyTitle,
          subtitle: settings?.myPharmacyName ?? l10n.notSavedYet,
          onTap: () => showMyPharmacySheet(context, ref, settings),
        ),
        Divider(height: 1, color: tokens.line),
        _navRow(
          context,
          title: l10n.findNearbyRowTitle,
          subtitle: l10n.findNearbyRowSubtitle,
          onTap: () => showNearbyPharmaciesSheet(context),
        ),
      ],
    );
  }

  Widget _buildPrivacyPage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required bool hideNames,
    required bool appLock,
    required int lockDelay,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return _card(
      context,
      children: <Widget>[
        _switchRow(
          context,
          title: l10n.hideNamesLockTitle,
          value: hideNames,
          onChanged: (bool v) async {
            await ref.read(settingsRepositoryProvider).setLockScreenPrivacy(v);
            await _reconcileQuietly();
          },
        ),
        Divider(height: 1, color: tokens.line),
        _switchRow(
          context,
          title: l10n.appLockTitle,
          value: appLock,
          onChanged: (bool next) async {
            if (next) {
              final AppLockController lock = ref.read(
                appLockControllerProvider,
              );
              final bool supported = await lock.canProtectDevice();
              if (!supported) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                    ..clearSnackBars()
                    ..showSnackBar(
                      SnackBar(content: Text(l10n.appLockNeedScreenLock)),
                    );
                }
                return;
              }
              final bool verified = await lock.authenticateToEnable();
              if (!verified) return;
            }
            await ref.read(settingsRepositoryProvider).setAppLockEnabled(next);
          },
        ),
        Divider(height: 1, color: tokens.line),
        _switchRow(
          context,
          title: l10n.scanAskBeforeUploadTitle,
          subtitle: l10n.scanAskBeforeUploadSubtitle,
          value:
              ref
                  .watch(userSettingsStreamProvider)
                  .value
                  ?.scanAskBeforeUpload ??
              true,
          onChanged: (bool next) {
            unawaited(
              ref.read(settingsRepositoryProvider).setScanAskBeforeUpload(next),
            );
          },
        ),
        if (appLock) ...<Widget>[
          Divider(height: 1, color: tokens.line),
          _segmentRow(
            context,
            title: l10n.lockDelayTitle,
            options: <(String, String)>[
              ('0', l10n.lockDelayImmediate),
              ('60', l10n.lockDelay1Min),
              ('300', l10n.lockDelay5Min),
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
            l10n.privacyFooterNote,
            style: AppTypography.small(tokens),
          ),
        ),
      ],
    );
  }

  Widget _buildBackupPage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required UserSetting? settings,
    required DateTime now,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _card(
          context,
          children: <Widget>[
            Text(
              l10n.backupLead(
                settings?.lastBackupDate != null
                    ? TimeFormatter.formatLongDate(settings!.lastBackupDate!)
                    : l10n.neverLabel,
              ),
              style: AppTypography.small(tokens),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: AppButton(
                    text: l10n.backUpNow,
                    variant: AppButtonVariant.soft,
                    onPressed: () => showBackupSheet(context, ref, now: now),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: l10n.restoreAction,
                    variant: AppButtonVariant.soft,
                    onPressed: () => showRestoreSheet(context, ref, now: now),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        _card(
          context,
          children: <Widget>[
            _navRow(
              context,
              title: l10n.deletedMedicinesTitle,
              onTap: () => showDeletedMedicinesSheet(context, ref),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.exportMyDataTitle,
              onTap: () => confirmAndExportPlainData(context, ref, now: now),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.deleteAllDataTitle,
              isDanger: true,
              onTap: () => showDeleteAllDataConfirmSheet(context, ref),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppearancePage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required ThemeMode themeMode,
    required TimeFormatPreference timeFormat,
    required bool simpleMode,
    required bool lidSound,
    required bool reducedMotion,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return _card(
      context,
      children: <Widget>[
        _segmentRow(
          context,
          title: l10n.themeTitle,
          options: <(String, String)>[
            ('system', l10n.themeSystem),
            ('light', l10n.themeLight),
            ('dark', l10n.themeDark),
          ],
          current: ThemeModeNotifier.toStorage(themeMode),
          onSelect: (String v) => ref
              .read(themeModeProvider.notifier)
              .setMode(ThemeModeNotifier.fromStorage(v)),
        ),
        Divider(height: 1, color: tokens.line),
        _segmentRow(
          context,
          title: l10n.timeFormatTitle,
          options: <(String, String)>[
            ('system', l10n.timeFormatSystem),
            ('12h', l10n.timeFormat12h),
            ('24h', l10n.timeFormat24h),
          ],
          current: timeFormat.storageValue,
          onSelect: (String v) => ref
              .read(settingsRepositoryProvider)
              .setTimeFormat(TimeFormatPreference.fromStorage(v)),
        ),
        Divider(height: 1, color: tokens.line),
        _segmentRow(
          context,
          title: l10n.languageLabel,
          options: <(String, String)>[
            ('system', l10n.languageShortSystem),
            ('en', l10n.languageShortEnglish),
            ('hi', l10n.languageShortHindi),
            ('gu', l10n.languageShortGujarati),
          ],
          current: ref.watch(appLanguageProvider).code,
          onSelect: (String v) => ref
              .read(appLanguageProvider.notifier)
              .select(AppLanguage.fromCode(v)),
        ),
        Divider(height: 1, color: tokens.line),
        _switchRow(
          context,
          title: l10n.largerTextTitle,
          value: simpleMode,
          onChanged: (bool v) =>
              ref.read(simpleModeProvider.notifier).setEnabled(v),
        ),
        Divider(height: 1, color: tokens.line),
        _switchRow(
          context,
          title: l10n.lidSoundTitle,
          value: lidSound,
          onChanged: (bool v) {
            unawaited(ref.read(settingsRepositoryProvider).setSoundEnabled(v));
            if (v) {
              unawaited(ref.read(soundServiceProvider).playClack());
            }
          },
        ),
        Divider(height: 1, color: tokens.line),
        _switchRow(
          context,
          title: l10n.reduceMotionTitle,
          value: reducedMotion,
          onChanged: (bool v) =>
              ref.read(settingsRepositoryProvider).setReducedMotion(v),
        ),
      ],
    );
  }

  Widget _buildHelpPage(
    BuildContext context, {
    required MediRemThemeTokens tokens,
    required DateTime now,
    required String refillAtHm,
    required TimeFormatPreference timeFormat,
    required bool sys24,
    required bool reducedMotion,
  }) {
    final AppLocalizations l10n = pharmacyL10n(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _card(
          context,
          children: <Widget>[
            _navRow(
              context,
              title: l10n.helpFaqTitle,
              onTap: () => showSettingsInfoSheet(
                context,
                title: l10n.helpFaqTitle,
                body:
                    '• Open a compartment lid to view that time slot.\n'
                    '• Missed doses keep their planned time; tap "I took it" to log the actual time.\n'
                    '• Your tray stays encrypted on this phone. Create a passphrase backup regularly.',
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.reportProblemTitle,
              onTap: () => showReportProblemSheet(context, ref),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.sendFeedbackTitle,
              onTap: () async {
                await composeEmail(
                  links: ref.read(externalLinksGatewayProvider),
                  toEmail: AppConstants.supportEmail,
                  subject: 'Medora feedback',
                  body: '',
                );
              },
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.rateMedoraTitle,
              onTap: () => showSettingsInfoSheet(
                context,
                title: l10n.rateMedoraTitle,
                body:
                    'Store listing links open once Medora is published on Google Play and the App Store.',
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.shareAppTitle,
              onTap: () => SharePlus.instance.share(
                ShareParams(
                  text:
                      'Try Medora — a quiet, private pill-box reminder on your phone.',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _card(
          context,
          children: <Widget>[
            _navRow(
              context,
              title: l10n.aboutMedoraTitle,
              onTap: () => showSettingsInfoSheet(
                context,
                title: l10n.aboutMedoraTitle,
                body:
                    'Medora is a pill organizer for your pocket: open the right compartment, take your pills, close the lid. Your data stays on your phone, encrypted, unless you choose to back it up or link family.\n\n$_versionLabel',
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.medicalDisclaimerTitle,
              onTap: () => showSettingsInfoSheet(
                context,
                title: l10n.medicalDisclaimerTitle,
                body: kMedicalDisclaimerText,
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.privacyPolicyTitle,
              onTap: () => showSettingsInfoSheet(
                context,
                title: '${l10n.privacyPolicyTitle} (draft)',
                body:
                    'Medora keeps your medicines, schedules, and dose history encrypted on your phone. Nothing is sent to third-party analytics or advertisers. Hosted policy URL and legal review will be finalized before store release.',
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.termsOfUseTitle,
              onTap: () => showSettingsInfoSheet(
                context,
                title: '${l10n.termsOfUseTitle} (draft)',
                body:
                    '$kMedicalDisclaimerText\n\nHosted terms URL and legal review will be finalized before store release.',
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.openSourceLicencesTitle,
              onTap: () => showLicensePage(
                context: context,
                applicationName: AppConstants.appDisplayName,
                applicationVersion: _versionLabel,
              ),
            ),
            Divider(height: 1, color: tokens.line),
            _navRow(
              context,
              title: l10n.replayWelcomeTitle,
              onTap: () => context.push('/onboarding?replay=1'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Semantics(
            button: true,
            label: _versionLabel,
            child: InkWell(
              onTap: () => _handleVersionTap(context),
              borderRadius: BorderRadius.circular(tokens.radiusButton),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _versionLabel,
                  style: AppTypography.small(
                    tokens,
                  ).copyWith(color: tokens.mute),
                ),
              ),
            ),
          ),
        ),
        if (kDebugMode && widget.includeDeveloperInDebug && _developerUnlocked)
          ..._buildDeveloperSection(
            context,
            now: now,
            refillAtHm: refillAtHm,
            timeFormat: timeFormat,
            sys24: sys24,
            reducedMotion: reducedMotion,
          ),
      ],
    );
  }

  void _handleVersionTap(BuildContext context) {
    if (!(kDebugMode && widget.includeDeveloperInDebug)) {
      return;
    }
    setState(() {
      _versionTapCount++;
    });
    if (_versionTapCount >= 7 && !_developerUnlocked) {
      setState(() {
        _developerUnlocked = true;
      });
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Developer options are on')),
        );
    } else if (!_developerUnlocked && _versionTapCount >= 4) {
      final int remaining = 7 - _versionTapCount;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('$remaining more taps')));
    }
  }

  List<Widget> _buildDeveloperSection(
    BuildContext context, {
    required DateTime now,
    required String refillAtHm,
    required TimeFormatPreference timeFormat,
    required bool sys24,
    required bool reducedMotion,
  }) {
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
          Divider(height: 1, color: tokens.line),
          _navRow(
            context,
            title: 'Preview a reminder',
            onTap: () => showPreviewReminder(
              context,
              pillColor: tokens.ok,
              pillShape: PillShape.capsule,
              title: 'Amlodipine 5 mg',
              subtitle:
                  'Medora · ${_fmtHm('13:30', now: now, timeFormat: timeFormat, sys24: sys24)} · Your pill',
              reducedMotion: reducedMotion,
            ),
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
                  'Medora · ${_fmtHm(refillAtHm, now: now, timeFormat: timeFormat, sys24: sys24)} · Refill',
              reducedMotion: reducedMotion,
            ),
          ),
          Divider(height: 1, color: tokens.line),
          _navRow(
            context,
            title: 'Preview a time zone change',
            onTap: () => showTimeZoneChangeSheet(
              context,
              homeZoneId: 'Asia/Kolkata',
              newZoneId: 'Europe/London',
              timePreference: timeFormat,
            ),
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

  Widget _switchRow(
    BuildContext context, {
    required String title,
    String? subtitle,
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
          subtitle: subtitle != null
              ? Text(subtitle, style: AppTypography.small(tokens))
              : null,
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

  String _refillsSummary(
    AppLocalizations l10n,
    bool enabled,
    List<int> warnDays,
  ) {
    if (!enabled) return l10n.refillsAlertsOff;
    if (warnDays.isEmpty) return l10n.refillsAlertsOn;
    if (warnDays.length == 1) {
      final int d = warnDays.first;
      return d == 1 ? l10n.refillsAlertsAtOneDay : l10n.refillsAlertsAt('$d');
    }
    if (warnDays.length == 2) {
      return l10n.refillsAlertsAtPair(warnDays[0], warnDays[1]);
    }
    return l10n.refillsAlertsAt(warnDays.join(', '));
  }

  String _themeLabel(AppLocalizations l10n, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return l10n.themeSystem;
      case ThemeMode.light:
        return l10n.themeLight;
      case ThemeMode.dark:
        return l10n.themeDark;
    }
  }

  String _timeFormatLabel(AppLocalizations l10n, TimeFormatPreference pref) {
    switch (pref) {
      case TimeFormatPreference.system:
        return l10n.localeName == 'en'
            ? l10n.timeFormatSystem.toLowerCase()
            : l10n.timeFormatSystem;
      case TimeFormatPreference.h12:
        return l10n.timeFormat12h;
      case TimeFormatPreference.h24:
        return l10n.timeFormat24h;
    }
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
