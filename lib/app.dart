import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/audio/sound_service.dart';
import 'core/constants/app_constants.dart';
import 'core/logging/app_logger.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'data/database/app_database.dart';
import 'data/notifications/notification_service.dart';
import 'data/notifications/timezone_coordinator.dart';
import 'data/repositories/dose_repository.dart';
import 'data/repositories/medicine_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'features/reminders/presentation/widgets/timezone_change_sheet.dart';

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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _bootstrapReminders();
    }
  }

  Future<void> _bootstrapReminders() async {
    try {
      final NotificationService service = ref.read(notificationServiceProvider);
      await service.init();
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
    } catch (e, s) {
      // Non-fatal: the app still runs; reminders retry on next launch.
      AppLogger.warning('Reminder bootstrap failed', e, s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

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

    return MaterialApp.router(
      title: AppConstants.appDisplayName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
