import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/logging/app_logger.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_provider.dart';
import 'data/database/app_database.dart';
import 'data/notifications/notification_service.dart';
import 'data/repositories/dose_repository.dart';
import 'data/repositories/medicine_repository.dart';
import 'data/repositories/settings_repository.dart';

class MediRemApp extends ConsumerStatefulWidget {
  const MediRemApp({super.key});

  @override
  ConsumerState<MediRemApp> createState() => _MediRemAppState();
}

class _MediRemAppState extends ConsumerState<MediRemApp> {
  @override
  void initState() {
    super.initState();
    // Run reminder setup after the first frame so the UI appears immediately.
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapReminders());
  }

  Future<void> _bootstrapReminders() async {
    try {
      final NotificationService service = ref.read(notificationServiceProvider);
      await service.init();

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

      await service.reconcileAll();
    } catch (e, s) {
      // Non-fatal: the app still runs; reminders retry on next launch.
      AppLogger.warning('Reminder bootstrap failed', e, s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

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
