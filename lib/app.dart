import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/audio/sound_service.dart';
import 'core/constants/app_constants.dart';
import 'core/l10n/locale_provider.dart';
import 'core/logging/app_logger.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_typography.dart';
import 'core/theme/medirem_theme_tokens.dart';
import 'core/theme/theme_mode_provider.dart';
import 'core/widgets/app_button.dart';
import 'core/widgets/medirem_logo.dart';
import 'data/database/app_database.dart';
import 'data/home_widget/home_widget_service.dart';
import 'data/notifications/notification_service.dart';
import 'data/notifications/reminder_planner.dart';
import 'data/notifications/timezone_coordinator.dart';
import 'data/repositories/dose_repository.dart';
import 'data/repositories/medicine_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/security/app_lock_service.dart';
import 'features/easy_mode/application/easy_mode_providers.dart';
import 'features/reminders/presentation/widgets/timezone_change_sheet.dart';
import 'features/shell/presentation/app_shell.dart';
import 'features/today/application/today_providers.dart';
import 'l10n/app_localizations.dart';

final pendingTimeZoneChangeProvider =
    NotifierProvider<PendingTimeZoneChangeNotifier, TimeZoneChangeInfo?>(
      PendingTimeZoneChangeNotifier.new,
    );

class PendingTimeZoneChangeNotifier extends Notifier<TimeZoneChangeInfo?> {
  @override
  TimeZoneChangeInfo? build() => null;

  void setPending(TimeZoneChangeInfo? info) => state = info;
  void clear() => state = null;
}

class MediRemApp extends ConsumerStatefulWidget {
  const MediRemApp({super.key});

  @override
  ConsumerState<MediRemApp> createState() => _MediRemAppState();
}

class _MediRemAppState extends ConsumerState<MediRemApp>
    with WidgetsBindingObserver {
  bool _orientationChecked = false;
  bool _onboardingChecked = false;
  bool _initialNotifLaunchChecked = false;
  StreamSubscription<String?>? _notifTapSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Run reminder setup after the first frame so the UI appears immediately.
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapReminders());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_orientationChecked) {
      _orientationChecked = true;
      final double shortestSide = MediaQuery.sizeOf(context).shortestSide;
      if (shortestSide > 0 && shortestSide < 600) {
        unawaited(
          SystemChrome.setPreferredOrientations(<DeviceOrientation>[
            DeviceOrientation.portraitUp,
          ]),
        );
      }
    }
  }

  @override
  void dispose() {
    unawaited(_notifTapSub?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final AppLockController lock = ref.read(appLockControllerProvider);
    final DateTime now = ref.read(clockProvider)();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      lock.onBackgrounded(now);
    } else if (state == AppLifecycleState.resumed) {
      lock.onResumed(now);
      _bootstrapReminders();
    }
  }

  Future<void> _bootstrapReminders() async {
    try {
      final NotificationService service = ref.read(notificationServiceProvider);
      _notifTapSub ??= service.tappedPayloads.listen(_openReminderFromPayload);
      await service.init();
      if (!_initialNotifLaunchChecked) {
        _initialNotifLaunchChecked = true;
        final String? launchPayload = await service
            .consumeInitialLaunchPayload();
        if (launchPayload != null) {
          _openReminderFromPayload(launchPayload);
        }
      }
      // Preload the lid-close SFX so it lines up with the animation.
      await ref.read(soundServiceProvider).init();

      final AppDatabase db = ref.read(databaseProvider);
      final DoseRepository doseRepo = ref.read(doseRepositoryProvider);
      final SettingsRepository settingsRepo = ref.read(
        settingsRepositoryProvider,
      );

      final UserSetting settings = await settingsRepo.getSettings();
      await ref.read(medicineRepositoryProvider).autoResumePausedMedicines();
      final List<Person> persons = await db.select(db.persons).get();
      for (final Person p in persons) {
        await doseRepo.generateRollingDoses(
          personId: p.id,
          dayStartMinutes: settings.dayStartMinutes,
        );
        await doseRepo.reconcileMissedDoses(
          personId: p.id,
          graceMinutes: settings.graceWindowMinutes,
          dayStartMinutes: settings.dayStartMinutes,
        );
      }

      final ReminderReconcileResult result = await service
          .syncTimezoneAndReconcile();
      if (mounted && result.pendingTimeZoneChange != null) {
        ref
            .read(pendingTimeZoneChangeProvider.notifier)
            .setPending(result.pendingTimeZoneChange);
      }
      await HomeWidgetService.syncFromDatabase(db);
    } catch (e, s) {
      // Non-fatal: the app still runs; reminders retry on next launch.
      AppLogger.warning('Reminder bootstrap failed', e, s);
    }
  }

  void _openReminderFromPayload(String? payload) {
    if (!mounted || !ref.read(easyModeEnabledProvider)) {
      return;
    }
    final ParsedDoseGroupPayload? group = ReminderPlanner.parseDoseGroupPayload(
      payload,
    );
    final bool isTest = payload == '${ReminderConfig.devTestNotificationId}';
    if (group == null && !isTest) {
      return;
    }
    ref
        .read(easyReminderLaunchProvider.notifier)
        .openForEpoch(group?.plannedEpochSeconds, isTest: isTest);
    ref.read(appRouterProvider).push('/easy-reminder');
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final AppLanguage language = ref.watch(appLanguageProvider);
    final bool simpleMode = ref.watch(simpleModeProvider);
    final bool easyMode = ref.watch(easyModeEnabledProvider);
    final lockController = ref.watch(appLockControllerProvider);

    ref.listen<AsyncValue<UserSetting?>>(userSettingsStreamProvider, (
      AsyncValue<UserSetting?>? prev,
      AsyncValue<UserSetting?> next,
    ) {
      final UserSetting? s = next.value;
      if (s == null) return;
      lockController.syncSettings(
        enabled: s.appLockEnabled,
        delaySeconds: s.appLockDelaySeconds,
      );
      if (!_onboardingChecked) {
        _onboardingChecked = true;
        if (!s.onboardingCompleted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              router.go('/onboarding');
            }
          });
        }
      }
    });

    ref.listen<TimeZoneChangeInfo?>(pendingTimeZoneChangeProvider, (
      TimeZoneChangeInfo? prev,
      TimeZoneChangeInfo? next,
    ) async {
      if (next == null) {
        return;
      }
      final BuildContext? navContext =
          router.routerDelegate.navigatorKey.currentContext;
      if (navContext == null || !navContext.mounted) {
        return;
      }
      final TimeZoneChangeChoice? choice = await showTimeZoneChangeSheet(
        navContext,
        homeZoneId: next.previousZoneId,
        newZoneId: next.newZoneId,
      );
      ref.read(pendingTimeZoneChangeProvider.notifier).clear();
      if (choice == TimeZoneChangeChoice.followPhone) {
        await ref
            .read(notificationServiceProvider)
            .applyTimeZoneChoice(
              newZoneId: next.newZoneId,
              followPhoneClock: true,
            );
      } else if (choice == TimeZoneChangeChoice.keepHome) {
        await ref
            .read(notificationServiceProvider)
            .applyTimeZoneChoice(
              newZoneId: next.newZoneId,
              followPhoneClock: false,
            );
      }
    });

    return ListenableBuilder(
      listenable: lockController,
      builder: (BuildContext ctx, Widget? _) {
        return MaterialApp.router(
          title: AppConstants.appDisplayName,
          debugShowCheckedModeBanner: false,
          locale: language.toLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          routerConfig: router,
          builder: (BuildContext innerCtx, Widget? child) {
            final Widget content = !lockController.isLocked
                ? (child ?? const SizedBox.shrink())
                : _AppLockOverlay(lock: lockController);
            return SimpleModeTextScope.apply(
              innerCtx,
              simple: simpleMode && !easyMode,
              child: content,
            );
          },
        );
      },
    );
  }
}

class _AppLockOverlay extends StatelessWidget {
  const _AppLockOverlay({required this.lock});

  final AppLockController lock;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Scaffold(
      backgroundColor: tokens.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const MediRemLogo(),
                  const SizedBox(height: 24),
                  Text(
                    'Medora is locked',
                    style: AppTypography.serifHeader(tokens),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unlock with your fingerprint, face, or device PIN to view your tray.',
                    textAlign: TextAlign.center,
                    style: AppTypography.small(tokens),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    text: lock.isAuthenticating ? 'Checking...' : 'Unlock',
                    isFullWidth: true,
                    onPressed: lock.isAuthenticating ? null : lock.unlock,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
