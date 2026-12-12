import 'dart:async';
import 'dart:ui' show DartPluginRegistrant;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Person;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../core/formatting/time_formatter.dart';
import '../database/app_database.dart';
import '../repositories/dose_repository.dart';
import '../repositories/medicine_repository.dart';
import '../repositories/settings_repository.dart';
import 'refill_alert_planner.dart';
import 'reminder_planner.dart';
import 'timezone_coordinator.dart';

// ---------------------------------------------------------------------------
// Constants shared by foreground and background isolates.
// Payloads are strictly OPAQUE (`g:<personId>:<epochSec>` or
// `r:<personId>:<YYYY-MM-DD>:<medIds>`): zero medicine/person names ever appear.
// ---------------------------------------------------------------------------

const String kActionTaken = 'dose_taken';
const String kActionSnooze = 'dose_snooze';
const String kActionSkip = 'dose_skip';
const String kActionTakeAll = 'group_take_all';
const String kActionSkipAll = 'group_skip_all';
const String kActionRefillFind = 'refill_find';
const String kActionRefillDone = 'refill_done';
const String kActionRefillSee = 'refill_see';
const String kActionRefillTomorrow = 'refill_tomorrow';

const String kDarwinCategorySingle = 'dose_reminder';
const String kDarwinCategoryGroup = 'dose_group_reminder';
const String kDarwinCategoryRefillSingle = 'refill_single_reminder';
const String kDarwinCategoryRefillGroup = 'refill_group_reminder';

const String _kIconResource = 'ic_notification';
const MethodChannel _kPlatformChannel = MethodChannel(
  'com.vir.medirem/platform_info',
);

ReminderAction? reminderActionFromId(String? actionId) {
  switch (actionId) {
    case kActionTaken:
      return ReminderAction.taken;
    case kActionSnooze:
      return ReminderAction.snooze;
    case kActionSkip:
      return ReminderAction.skip;
    case kActionTakeAll:
      return ReminderAction.takeAll;
    case kActionSkipAll:
      return ReminderAction.skipAll;
    case kActionRefillFind:
      return ReminderAction.refillFind;
    case kActionRefillDone:
      return ReminderAction.refillDone;
    case kActionRefillSee:
      return ReminderAction.refillSee;
    case kActionRefillTomorrow:
      return ReminderAction.refillTomorrow;
    default:
      return null;
  }
}

/// Applies a single or grouped dose action to all currently pending doses in
/// [group]. Pure w.r.t. UI and plugin calls.
Future<void> applyGroupAction(
  AppDatabase db,
  DoseRepository doseRepo,
  ParsedDoseGroupPayload group,
  ReminderAction action,
) async {
  final List<DoseEvent> pendingForPerson =
      await (db.select(db.doseEvents)..where(
            ($DoseEventsTable t) =>
                t.personId.equals(group.personId) & t.status.equals('pending'),
          ))
          .get();

  final List<int> doseIds = pendingForPerson
      .where(
        (DoseEvent d) =>
            d.plannedAt.millisecondsSinceEpoch ~/ 1000 ==
            group.plannedEpochSeconds,
      )
      .map((DoseEvent d) => d.id)
      .toList();

  if (doseIds.isEmpty) {
    return;
  }

  switch (action) {
    case ReminderAction.taken:
    case ReminderAction.takeAll:
      await doseRepo.markManyTaken(doseIds);
      break;
    case ReminderAction.skip:
    case ReminderAction.skipAll:
      await doseRepo.markManySkipped(doseIds);
      break;
    case ReminderAction.snooze:
      await doseRepo.snoozeManyDoses(
        doseIds,
        duration: ReminderConfig.snoozeDuration,
      );
      break;
    case ReminderAction.refillFind:
    case ReminderAction.refillDone:
    case ReminderAction.refillSee:
    case ReminderAction.refillTomorrow:
      break;
  }
}

/// Legacy single-dose helper retained for backward-compatible unit tests.
Future<void> applyReminderAction(
  DoseRepository repo,
  int doseId,
  ReminderAction action,
) async {
  switch (action) {
    case ReminderAction.taken:
    case ReminderAction.takeAll:
      await repo.markTaken(doseId);
      break;
    case ReminderAction.skip:
    case ReminderAction.skipAll:
      await repo.markSkipped(doseId);
      break;
    case ReminderAction.snooze:
      await repo.snoozeDose(doseId);
      break;
    case ReminderAction.refillFind:
    case ReminderAction.refillDone:
    case ReminderAction.refillSee:
    case ReminderAction.refillTomorrow:
      break;
  }
}

/// Moves the refill alert for all medicines in [refill] to tomorrow at
/// `settings.refillAlertTime` (Spec 3.23).
Future<void> applyRefillTomorrowAction(
  AppDatabase db,
  SettingsRepository settingsRepo,
  ParsedRefillPayload refill, {
  DateTime? now,
}) async {
  final UserSetting settings = await settingsRepo.getSettings();
  final DateTime tomorrow = RefillAlertPlanner.tomorrowAlertInstant(
    now ?? DateTime.now(),
    settings.refillAlertTime,
  );
  await db.transaction(() async {
    for (final int medId in refill.medicineIds) {
      await (db.update(
        db.medicines,
      )..where(($MedicinesTable t) => t.id.equals(medId))).write(
        MedicinesCompanion(refillSnoozedUntil: Value<DateTime?>(tomorrow)),
      );
    }
  });
}

// ---------------------------------------------------------------------------
// Timezone configuration & OS 24h detection.
// ---------------------------------------------------------------------------

bool _tzDbInitialized = false;

/// Refreshes the device's active timezone and sets `tz.local`. Always queries
/// [FlutterTimezone] so runtime travel changes are detected accurately.
Future<String> refreshDeviceTimezone() async {
  if (!_tzDbInitialized) {
    tz_data.initializeTimeZones();
    _tzDbInitialized = true;
  }
  try {
    final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
    return info.identifier;
  } catch (_) {
    return tz.local.name;
  }
}

/// Alias for existing callers.
Future<void> ensureTimezoneConfigured() async {
  await refreshDeviceTimezone();
}

Future<bool> querySystemUses24Hour() async {
  if (defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }
  try {
    final bool? result = await _kPlatformChannel.invokeMethod<bool>(
      'is24HourFormat',
    );
    return result ?? false;
  } catch (_) {
    return false;
  }
}

// ---------------------------------------------------------------------------
// Formatting & Notification Content Builders (Spec 3.16, 3.20, 3.22, 3.23, 3.24)
// ---------------------------------------------------------------------------

String formatTimeLabel(
  DateTime dt, {
  TimeFormatPreference preference = TimeFormatPreference.system,
  bool systemUses24Hour = false,
}) {
  return TimeFormatter.formatTime(
    dt,
    preference: preference,
    systemUses24Hour: systemUses24Hour,
  );
}

String soundResourceName(String reminderSound) {
  switch (reminderSound) {
    case 'bell':
      return 'medirem_bell';
    case 'soft':
      return 'medirem_soft';
    case 'chime':
    default:
      return 'medirem_chime';
  }
}

String doseChannelId({
  required int personId,
  required String sound,
  required bool vibrate,
}) => 'doses_p${personId}_${sound}_v${vibrate ? 1 : 0}';

String refillChannelId({
  required int personId,
  required String sound,
  required bool vibrate,
}) => 'refills_p${personId}_${sound}_v${vibrate ? 1 : 0}';

String buildReminderTitle(Medicine med) {
  final String strength = med.strength.trim();
  return strength.isEmpty ? med.name : '${med.name} $strength';
}

String buildReminderBody({
  required Person person,
  required DateTime plannedAt,
  required String instructions,
  required bool multiPerson,
  TimeFormatPreference timePreference = TimeFormatPreference.system,
  bool systemUses24Hour = false,
}) {
  final String owner = multiPerson ? "${person.name}'s" : 'Your';
  final String time = formatTimeLabel(
    plannedAt,
    preference: timePreference,
    systemUses24Hour: systemUses24Hour,
  );
  final String base = '$owner $time pill';
  final String note = instructions.trim();
  return note.isEmpty ? base : '$base · $note';
}

class BuiltNotificationContent {
  const BuiltNotificationContent({required this.title, required this.body});

  final String title;
  final String body;
}

/// Builds notification title and body for a single- or multi-medicine group.
///
/// On iOS when [lockScreenPrivacy] is true, medicine and person names are
/// omitted directly so iOS lock-screen preview settings can never leak them.
/// On Android, [NotificationVisibility.private] conceals sensitive content on
/// secure lock screens while showing full details once unlocked.
BuiltNotificationContent buildGroupNotificationContent({
  required DoseGroupTarget target,
  required Person person,
  required List<Medicine> medicines,
  required bool multiPerson,
  required bool lockScreenPrivacy,
  required bool hideNamesInText,
  TimeFormatPreference timePreference = TimeFormatPreference.system,
  bool systemUses24Hour = false,
}) {
  if (lockScreenPrivacy && hideNamesInText) {
    return const BuiltNotificationContent(
      title: 'Medora',
      body: 'Medora: time for a dose',
    );
  }

  final String timeLabel = formatTimeLabel(
    target.plannedAt,
    preference: timePreference,
    systemUses24Hour: systemUses24Hour,
  );

  String repeatSuffix = '';
  if (!target.isRepeat && target.repeatTotal > 0) {
    repeatSuffix =
        ' · Repeats in ${target.repeatIntervalMinutes}m (${target.repeatTotal}x)';
  } else if (target.isRepeat) {
    repeatSuffix = ' · Reminder ${target.repeatIndex}/${target.repeatTotal}';
  }

  if (medicines.length <= 1 && medicines.isNotEmpty) {
    final Medicine med = medicines.first;
    final String title = buildReminderTitle(med);
    final String body =
        buildReminderBody(
          person: person,
          plannedAt: target.plannedAt,
          instructions: med.instructions,
          multiPerson: multiPerson,
          timePreference: timePreference,
          systemUses24Hour: systemUses24Hour,
        ) +
        repeatSuffix;
    return BuiltNotificationContent(title: title, body: body);
  }

  final String prefix = multiPerson ? '${person.name}: ' : '';
  final String title = '$prefix${medicines.length} medicines at $timeLabel';
  final String names = medicines.map((Medicine m) => m.name).join(', ');
  return BuiltNotificationContent(title: title, body: '$names$repeatSuffix');
}

BuiltNotificationContent buildRefillNotificationContent({
  required RefillNotificationGroup group,
  required Person person,
  required bool multiPerson,
  required bool lockScreenPrivacy,
  required bool hideNamesInText,
  TimeFormatPreference timePreference = TimeFormatPreference.system,
  bool systemUses24Hour = false,
}) {
  if (lockScreenPrivacy && hideNamesInText) {
    return const BuiltNotificationContent(
      title: 'Medora',
      body: 'Medora: a medicine is running low',
    );
  }

  final String who = multiPerson ? '${person.name}: ' : '';
  final String timeLabel = formatTimeLabel(
    group.fireAt,
    preference: timePreference,
    systemUses24Hour: systemUses24Hour,
  );

  if (group.items.length == 1) {
    final RefillAlertItem item = group.items.first;
    final String status = item.isZeroStock
        ? 'has run out'
        : item.daysLeft == null
        ? '${item.medicine.stockCount.toInt()} left'
        : 'about ${item.daysLeft} days left';
    return BuiltNotificationContent(
      title: '$who${item.medicine.name}: $status',
      body: 'Medora · $timeLabel · Refill',
    );
  }

  final String list = group.items
      .map(
        (RefillAlertItem i) => i.isZeroStock
            ? '${i.medicine.name} (ran out)'
            : i.daysLeft == null
            ? '${i.medicine.name} (${i.medicine.stockCount.toInt()} left)'
            : '${i.medicine.name} (${i.daysLeft}d)',
      )
      .join(' · ');
  return BuiltNotificationContent(
    title: '$who${group.items.length} medicines running low',
    body: list,
  );
}

BuiltNotificationContent buildWeekRefillNotificationContent({
  required Person person,
  required bool multiPerson,
  required bool lockScreenPrivacy,
  required bool hideNamesInText,
}) {
  if (lockScreenPrivacy && hideNamesInText) {
    return const BuiltNotificationContent(
      title: 'Medora',
      body: 'Time to refill your weekly tray',
    );
  }
  final String prefix = multiPerson ? '${person.name}: ' : '';
  return BuiltNotificationContent(
    title: '${prefix}Refill your weekly tray',
    body: 'Saturday evening · fill your tray for next week.',
  );
}

List<AndroidNotificationAction> _androidDoseActions({
  required bool isMultiMedicine,
}) {
  if (isMultiMedicine) {
    return const <AndroidNotificationAction>[
      AndroidNotificationAction(
        kActionTakeAll,
        'Take all',
        showsUserInterface: false,
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        kActionSnooze,
        'Snooze',
        showsUserInterface: false,
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        kActionSkipAll,
        'Skip all',
        showsUserInterface: false,
        cancelNotification: true,
      ),
    ];
  }
  return const <AndroidNotificationAction>[
    AndroidNotificationAction(
      kActionTaken,
      'Taken',
      showsUserInterface: false,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      kActionSnooze,
      'Snooze',
      showsUserInterface: false,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      kActionSkip,
      'Skip',
      showsUserInterface: false,
      cancelNotification: true,
    ),
  ];
}

List<AndroidNotificationAction> _androidRefillActions({required bool isMulti}) {
  if (isMulti) {
    return const <AndroidNotificationAction>[
      AndroidNotificationAction(
        kActionRefillSee,
        'See them',
        showsUserInterface: true,
        cancelNotification: true,
      ),
      AndroidNotificationAction(
        kActionRefillTomorrow,
        'Tomorrow',
        showsUserInterface: false,
        cancelNotification: true,
      ),
    ];
  }
  return const <AndroidNotificationAction>[
    AndroidNotificationAction(
      kActionRefillFind,
      'Find a pharmacy',
      showsUserInterface: true,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      kActionRefillDone,
      'I refilled',
      showsUserInterface: true,
      cancelNotification: true,
    ),
    AndroidNotificationAction(
      kActionRefillTomorrow,
      'Tomorrow',
      showsUserInterface: false,
      cancelNotification: true,
    ),
  ];
}

NotificationDetails buildReminderDetails({
  required int personId,
  required String personName,
  required bool lockScreenPrivacy,
  required bool soundEnabled,
  String sound = 'chime',
  bool vibrateEnabled = true,
  bool isMultiMedicine = false,
}) {
  final String res = soundResourceName(sound);
  final AndroidNotificationDetails android = AndroidNotificationDetails(
    doseChannelId(personId: personId, sound: sound, vibrate: vibrateEnabled),
    'Reminders — $personName',
    channelDescription: 'Medication reminders',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    visibility: lockScreenPrivacy
        ? NotificationVisibility.private
        : NotificationVisibility.public,
    playSound: soundEnabled,
    sound: soundEnabled ? RawResourceAndroidNotificationSound(res) : null,
    enableVibration: vibrateEnabled,
    actions: _androidDoseActions(isMultiMedicine: isMultiMedicine),
  );
  final DarwinNotificationDetails ios = DarwinNotificationDetails(
    categoryIdentifier: isMultiMedicine
        ? kDarwinCategoryGroup
        : kDarwinCategorySingle,
    presentSound: soundEnabled,
    sound: soundEnabled ? '$res.wav' : null,
  );
  return NotificationDetails(android: android, iOS: ios);
}

NotificationDetails buildRefillDetails({
  required int personId,
  required String personName,
  required bool lockScreenPrivacy,
  required bool soundEnabled,
  String sound = 'chime',
  bool vibrateEnabled = true,
  bool isMulti = false,
}) {
  final String res = soundResourceName(sound);
  final AndroidNotificationDetails android = AndroidNotificationDetails(
    refillChannelId(personId: personId, sound: sound, vibrate: vibrateEnabled),
    'Refill alerts — $personName',
    channelDescription: 'Low-stock refill reminders',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    category: AndroidNotificationCategory.reminder,
    visibility: lockScreenPrivacy
        ? NotificationVisibility.private
        : NotificationVisibility.public,
    playSound: soundEnabled,
    sound: soundEnabled ? RawResourceAndroidNotificationSound(res) : null,
    enableVibration: vibrateEnabled,
    actions: _androidRefillActions(isMulti: isMulti),
  );
  final DarwinNotificationDetails ios = DarwinNotificationDetails(
    categoryIdentifier: isMulti
        ? kDarwinCategoryRefillGroup
        : kDarwinCategoryRefillSingle,
    presentSound: soundEnabled,
    sound: soundEnabled ? '$res.wav' : null,
  );
  return NotificationDetails(android: android, iOS: ios);
}

// ---------------------------------------------------------------------------
// Background isolate handlers (app fully terminated).
// ---------------------------------------------------------------------------

@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  final ReminderAction? action = reminderActionFromId(response.actionId);
  if (action == null) {
    return;
  }
  try {
    DartPluginRegistrant.ensureInitialized();
    final AppDatabase db = AppDatabase();
    try {
      final DoseRepository doseRepo = DoseRepository(db);
      final SettingsRepository settingsRepo = SettingsRepository(db);

      final ParsedDoseGroupPayload? group =
          ReminderPlanner.parseDoseGroupPayload(response.payload);
      if (group != null) {
        await applyGroupAction(db, doseRepo, group, action);
      } else {
        final ParsedRefillPayload? refill = ReminderPlanner.parseRefillPayload(
          response.payload,
        );
        if (refill != null && action == ReminderAction.refillTomorrow) {
          await applyRefillTomorrowAction(db, settingsRepo, refill);
        } else {
          final int? legacyDoseId = int.tryParse(response.payload ?? '');
          if (legacyDoseId != null) {
            await applyReminderAction(doseRepo, legacyDoseId, action);
          }
        }
      }

      // Reconcile immediately cancels repeats for resolved groups and tops up
      // the 60-notification budget.
      final NotificationService service = NotificationService(
        db: db,
        doseRepo: doseRepo,
        medRepo: MedicineRepository(db),
        settingsRepo: settingsRepo,
      );
      await service.init(backgroundMode: true);
      await service.reconcileAll();
    } finally {
      await db.close();
    }
  } catch (_) {
    // Never log PII or key material. Next app open reconciles.
  }
}

/// Invoked from Android [TimezoneChangedReceiver] when TIMEZONE_CHANGED /
/// TIME_SET fires while the app is closed (Spec 3.25).
@pragma('vm:entry-point')
Future<void> onSystemTimezoneChanged() async {
  try {
    DartPluginRegistrant.ensureInitialized();
    final AppDatabase db = AppDatabase();
    try {
      final DoseRepository doseRepo = DoseRepository(db);
      final SettingsRepository settingsRepo = SettingsRepository(db);
      final NotificationService service = NotificationService(
        db: db,
        doseRepo: doseRepo,
        medRepo: MedicineRepository(db),
        settingsRepo: settingsRepo,
      );
      await service.init(backgroundMode: true);
      await service.syncTimezoneAndReconcile();
    } finally {
      await db.close();
    }
  } catch (_) {
    // Best-effort; next app launch also checks timezone.
  } finally {
    try {
      await _kPlatformChannel.invokeMethod<void>('timezoneSyncDone');
    } catch (_) {}
  }
}

@pragma('vm:entry-point')
void onForegroundNotificationResponse(NotificationResponse response) {
  NotificationService.instance?.handleForegroundResponse(response);
}

// ---------------------------------------------------------------------------
// Foreground & Reconcile Service
// ---------------------------------------------------------------------------

class ReminderReconcileResult {
  const ReminderReconcileResult({
    required this.scheduledCount,
    required this.horizonEnd,
    required this.runsOutSoon,
    this.pendingTimeZoneChange,
  });

  final int scheduledCount;
  final DateTime? horizonEnd;
  final bool runsOutSoon;
  final TimeZoneChangeInfo? pendingTimeZoneChange;
}

final notificationServiceProvider = Provider<NotificationService>((Ref ref) {
  return NotificationService(
    db: ref.watch(databaseProvider),
    doseRepo: ref.watch(doseRepositoryProvider),
    medRepo: ref.watch(medicineRepositoryProvider),
    settingsRepo: ref.watch(settingsRepositoryProvider),
  );
});

class NotificationService {
  NotificationService({
    required AppDatabase db,
    required DoseRepository doseRepo,
    required MedicineRepository medRepo,
    required SettingsRepository settingsRepo,
    FlutterLocalNotificationsPlugin? plugin,
    ReminderPlanner planner = const ReminderPlanner(),
    RefillAlertPlanner refillPlanner = const RefillAlertPlanner(),
    TimezoneCoordinator timezoneCoordinator = const TimezoneCoordinator(),
  }) : _db = db,
       _doseRepo = doseRepo,
       _settingsRepo = settingsRepo,
       _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _planner = planner,
       _refillPlanner = refillPlanner,
       _tzCoordinator = timezoneCoordinator;

  final AppDatabase _db;
  final DoseRepository _doseRepo;
  final SettingsRepository _settingsRepo;
  final FlutterLocalNotificationsPlugin _plugin;
  final ReminderPlanner _planner;
  final RefillAlertPlanner _refillPlanner;
  final TimezoneCoordinator _tzCoordinator;

  static NotificationService? instance;
  bool _initialized = false;
  final StreamController<String?> _tappedPayloads =
      StreamController<String?>.broadcast();

  /// Broadcast stream of notification payloads tapped by the user (body tap,
  /// not quick-action buttons). Used by Easy mode to open [EasyReminderScreen].
  Stream<String?> get tappedPayloads => _tappedPayloads.stream;

  /// Returns and consumes the payload if the app was cold-launched by tapping
  /// a notification body (without tapping an inline action button).
  Future<String?> consumeInitialLaunchPayload() async {
    try {
      final NotificationAppLaunchDetails? details = await _plugin
          .getNotificationAppLaunchDetails();
      if (details != null &&
          details.didNotificationLaunchApp &&
          details.notificationResponse?.actionId == null) {
        return details.notificationResponse?.payload;
      }
    } catch (_) {}
    return null;
  }

  Future<void> init({bool backgroundMode = false}) async {
    if (_initialized) {
      return;
    }
    await refreshDeviceTimezone();

    final InitializationSettings initSettings = InitializationSettings(
      android: const AndroidInitializationSettings(_kIconResource),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: <DarwinNotificationCategory>[
          DarwinNotificationCategory(
            kDarwinCategorySingle,
            actions: <DarwinNotificationAction>[
              DarwinNotificationAction.plain(kActionTaken, 'Taken'),
              DarwinNotificationAction.plain(kActionSnooze, 'Snooze'),
              DarwinNotificationAction.plain(kActionSkip, 'Skip'),
            ],
          ),
          DarwinNotificationCategory(
            kDarwinCategoryGroup,
            actions: <DarwinNotificationAction>[
              DarwinNotificationAction.plain(kActionTakeAll, 'Take all'),
              DarwinNotificationAction.plain(kActionSnooze, 'Snooze'),
              DarwinNotificationAction.plain(kActionSkipAll, 'Skip all'),
            ],
          ),
          DarwinNotificationCategory(
            kDarwinCategoryRefillSingle,
            actions: <DarwinNotificationAction>[
              DarwinNotificationAction.plain(
                kActionRefillFind,
                'Find a pharmacy',
                options: <DarwinNotificationActionOption>{
                  DarwinNotificationActionOption.foreground,
                },
              ),
              DarwinNotificationAction.plain(
                kActionRefillDone,
                'I refilled',
                options: <DarwinNotificationActionOption>{
                  DarwinNotificationActionOption.foreground,
                },
              ),
              DarwinNotificationAction.plain(kActionRefillTomorrow, 'Tomorrow'),
            ],
          ),
          DarwinNotificationCategory(
            kDarwinCategoryRefillGroup,
            actions: <DarwinNotificationAction>[
              DarwinNotificationAction.plain(
                kActionRefillSee,
                'See them',
                options: <DarwinNotificationActionOption>{
                  DarwinNotificationActionOption.foreground,
                },
              ),
              DarwinNotificationAction.plain(kActionRefillTomorrow, 'Tomorrow'),
            ],
          ),
        ],
      ),
    );
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: backgroundMode
          ? null
          : onForegroundNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: backgroundMode
          ? null
          : notificationTapBackground,
    );
    if (!backgroundMode) {
      instance = this;
    }
    _initialized = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<bool> requestPermissions() async {
    final bool? android = await _android?.requestNotificationsPermission();
    final IOSFlutterLocalNotificationsPlugin? ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return android ?? true;
  }

  Future<bool> areNotificationsEnabled() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _android;
    if (android == null) {
      return true;
    }
    return await android.areNotificationsEnabled() ?? true;
  }

  Future<bool> canScheduleExact() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _android;
    if (android == null) {
      return true;
    }
    return await android.canScheduleExactNotifications() ?? false;
  }

  Future<void> requestExactAlarmsPermission() async {
    await _android?.requestExactAlarmsPermission();
  }

  Future<void> handleForegroundResponse(NotificationResponse response) async {
    final ReminderAction? action = reminderActionFromId(response.actionId);
    if (action == null) {
      _tappedPayloads.add(response.payload);
      return;
    }
    final ParsedDoseGroupPayload? group = ReminderPlanner.parseDoseGroupPayload(
      response.payload,
    );
    if (group != null) {
      await applyGroupAction(_db, _doseRepo, group, action);
    } else {
      final ParsedRefillPayload? refill = ReminderPlanner.parseRefillPayload(
        response.payload,
      );
      if (refill != null && action == ReminderAction.refillTomorrow) {
        await applyRefillTomorrowAction(_db, _settingsRepo, refill);
      } else {
        final int? doseId = int.tryParse(response.payload ?? '');
        if (doseId != null) {
          await applyReminderAction(_doseRepo, doseId, action);
        }
      }
    }
    await reconcileAll();
  }

  /// Checks whether the device timezone changed, applies automatic travel
  /// policy if configured, and reconciles all scheduled notifications.
  Future<ReminderReconcileResult> syncTimezoneAndReconcile({
    DateTime? now,
  }) async {
    final String zoneId = await refreshDeviceTimezone();
    final TimeZoneChangeInfo? pendingTz = await _tzCoordinator
        .checkAndHandleChange(
          db: _db,
          settingsRepo: _settingsRepo,
          doseRepo: _doseRepo,
          currentZoneId: zoneId,
          now: now,
        );
    final ReminderReconcileResult result = await reconcileAll(now: now);
    return ReminderReconcileResult(
      scheduledCount: result.scheduledCount,
      horizonEnd: result.horizonEnd,
      runsOutSoon: result.runsOutSoon,
      pendingTimeZoneChange: pendingTz,
    );
  }

  Future<void> applyTimeZoneChoice({
    required String newZoneId,
    required bool followPhoneClock,
  }) async {
    if (followPhoneClock) {
      await _tzCoordinator.applyFollowPhone(
        db: _db,
        settingsRepo: _settingsRepo,
        doseRepo: _doseRepo,
        newZoneId: newZoneId,
      );
    } else {
      await _tzCoordinator.applyKeepHome(
        settingsRepo: _settingsRepo,
        newZoneId: newZoneId,
      );
    }
    await reconcileAll();
  }

  /// Brings the scheduled notification set into exact agreement with the
  /// database for every person (grouped doses, repeats, and refill alerts),
  /// respecting the 60-notification iOS pending budget.
  Future<ReminderReconcileResult> reconcileAll({DateTime? now}) async {
    final DateTime current = now ?? DateTime.now();
    final List<Person> persons = await _db.select(_db.persons).get();
    final bool multi = persons.length > 1;
    final Map<int, Person> personsById = <int, Person>{
      for (final Person p in persons) p.id: p,
    };
    final List<Medicine> medicines = await _db.select(_db.medicines).get();
    final Map<int, Medicine> medsById = <int, Medicine>{
      for (final Medicine m in medicines) m.id: m,
    };
    final List<Schedule> schedules = await _db.select(_db.schedules).get();
    final UserSetting settings = await _settingsRepo.getSettings();

    final DateTime from = current.subtract(const Duration(days: 1));
    final DateTime to = current.add(
      const Duration(days: ReminderConfig.horizonDays),
    );
    final List<DoseEvent> allDoses = <DoseEvent>[];
    for (final Person p in persons) {
      allDoses.addAll(
        await _doseRepo.getDosesForRange(personId: p.id, from: from, to: to),
      );
    }

    // Evaluate refill state machine and persist threshold crossings.
    final RefillEvaluationResult refillEval = _refillPlanner.evaluate(
      medicines: medicines,
      schedules: schedules,
      settings: settings,
      now: current,
    );
    if (refillEval.stateUpdates.isNotEmpty) {
      await _db.transaction(() async {
        for (final RefillMedicineStateUpdate u in refillEval.stateUpdates) {
          await (_db.update(
            _db.medicines,
          )..where(($MedicinesTable t) => t.id.equals(u.medicineId))).write(
            MedicinesCompanion(
              lastRefillAlertThreshold: Value<int?>(u.lastRefillAlertThreshold),
              zeroStockAlertSent: Value<bool>(u.zeroStockAlertSent),
              refillSnoozedUntil: Value<DateTime?>(u.refillSnoozedUntil),
            ),
          );
        }
      });
    }

    final List<WeekRefillTarget> weekRefills = <WeekRefillTarget>[
      for (final Person p in persons)
        if (p.weekRefillReminderAt != null &&
            p.weekRefillReminderAt!.isAfter(current))
          WeekRefillTarget(personId: p.id, fireAt: p.weekRefillReminderAt!),
    ];

    final List<ScheduledNotificationTarget> targets = _planner
        .selectUnifiedTargets(
          doses: allDoses,
          now: current,
          repeatCount: settings.repeatCount,
          repeatIntervalMinutes: settings.repeatIntervalMinutes,
          refillGroups: refillEval.groups,
          weekRefills: weekRefills,
          followUpSlotMaskByPerson: <int, int>{
            for (final Person p in persons) p.id: p.followUpSlotMask,
          },
          dayStartMinutes: settings.dayStartMinutes,
        );

    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
    final Set<int> scheduledIds = pending
        .map((PendingNotificationRequest r) => r.id)
        .where((int id) => id != ReminderConfig.devTestNotificationId)
        .toSet();

    final ReconcilePlan plan = _planner.reconcile(
      targets: targets,
      scheduledIds: scheduledIds,
    );
    for (final int id in plan.toCancel) {
      await _plugin.cancel(id: id);
    }

    final bool exactAllowed = await canScheduleExact();
    final bool systemUses24 = await querySystemUses24Hour();
    final TimeFormatPreference timePref = TimeFormatPreference.fromStorage(
      settings.timeFormat,
    );
    final bool hideNamesInText = defaultTargetPlatform == TargetPlatform.iOS;

    for (final ScheduledNotificationTarget t in plan.toSchedule) {
      final Person? person = personsById[t.personId];
      if (person == null) {
        continue;
      }
      if (t.kind == NotificationTargetKind.weekRefill && t.weekRefill != null) {
        final WeekRefillTarget weekTarget = t.weekRefill!;
        final BuiltNotificationContent content =
            buildWeekRefillNotificationContent(
              person: person,
              multiPerson: multi,
              lockScreenPrivacy: settings.lockScreenPrivacy,
              hideNamesInText: hideNamesInText,
            );
        await _plugin.zonedSchedule(
          id: weekTarget.notificationId,
          title: content.title,
          body: content.body,
          scheduledDate: tz.TZDateTime.from(weekTarget.fireAt, tz.local),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              refillChannelId(
                personId: person.id,
                sound: settings.reminderSound,
                vibrate: settings.vibrateEnabled,
              ),
              'Refill alerts — ${person.name}',
              channelDescription: 'Low-stock & weekly tray refill reminders',
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              category: AndroidNotificationCategory.reminder,
              visibility: settings.lockScreenPrivacy
                  ? NotificationVisibility.private
                  : NotificationVisibility.public,
              playSound: settings.soundEnabled,
              sound: settings.soundEnabled
                  ? RawResourceAndroidNotificationSound(
                      soundResourceName(settings.reminderSound),
                    )
                  : null,
              enableVibration: settings.vibrateEnabled,
            ),
            iOS: DarwinNotificationDetails(
              presentSound: settings.soundEnabled,
              sound: settings.soundEnabled
                  ? '${soundResourceName(settings.reminderSound)}.wav'
                  : null,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: weekTarget.payload,
        );
      } else if (t.kind == NotificationTargetKind.refill &&
          t.refillGroup != null) {
        final RefillNotificationGroup refill = t.refillGroup!;
        final BuiltNotificationContent content = buildRefillNotificationContent(
          group: refill,
          person: person,
          multiPerson: multi,
          lockScreenPrivacy: settings.lockScreenPrivacy,
          hideNamesInText: hideNamesInText,
          timePreference: timePref,
          systemUses24Hour: systemUses24,
        );
        await _plugin.zonedSchedule(
          id: refill.notificationId,
          title: content.title,
          body: content.body,
          scheduledDate: tz.TZDateTime.from(refill.fireAt, tz.local),
          notificationDetails: buildRefillDetails(
            personId: person.id,
            personName: person.name,
            lockScreenPrivacy: settings.lockScreenPrivacy,
            soundEnabled: settings.soundEnabled,
            sound: settings.reminderSound,
            vibrateEnabled: settings.vibrateEnabled,
            isMulti: refill.items.length > 1,
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: refill.payload,
        );
      } else if (t.doseGroup != null) {
        final DoseGroupTarget group = t.doseGroup!;
        final List<Medicine> groupMeds = group.medicineIds
            .map((int id) => medsById[id])
            .whereType<Medicine>()
            .toList();
        if (groupMeds.isEmpty) {
          continue;
        }
        final BuiltNotificationContent content = buildGroupNotificationContent(
          target: group,
          person: person,
          medicines: groupMeds,
          multiPerson: multi,
          lockScreenPrivacy: settings.lockScreenPrivacy,
          hideNamesInText: hideNamesInText,
          timePreference: timePref,
          systemUses24Hour: systemUses24,
        );
        await _plugin.zonedSchedule(
          id: group.notificationId,
          title: content.title,
          body: content.body,
          scheduledDate: tz.TZDateTime.from(group.fireAt, tz.local),
          notificationDetails: buildReminderDetails(
            personId: person.id,
            personName: person.name,
            lockScreenPrivacy: settings.lockScreenPrivacy,
            soundEnabled: settings.soundEnabled,
            sound: settings.reminderSound,
            vibrateEnabled: settings.vibrateEnabled,
            isMultiMedicine: groupMeds.length > 1,
          ),
          androidScheduleMode: exactAllowed
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          payload: group.payload,
        );
      }
    }

    return ReminderReconcileResult(
      scheduledCount: plan.toSchedule.length,
      horizonEnd: _planner.horizonEnd(targets),
      runsOutSoon: _planner.runsOutSoon(targets, now: current),
    );
  }

  Future<void> cancelDose(int doseId) => _plugin.cancel(id: doseId);

  Future<void> cancelAll() => _plugin.cancelAll();

  // ---- Dev-only tools (guarded by kDebugMode at the call sites) ----

  Future<void> showTestReminderIn10s() async {
    await refreshDeviceTimezone();
    final UserSetting settings = await _settingsRepo.getSettings();
    final bool exactAllowed = await canScheduleExact();
    final DateTime fireAt = DateTime.now().add(const Duration(seconds: 10));
    final String res = soundResourceName(settings.reminderSound);
    await _plugin.zonedSchedule(
      id: ReminderConfig.devTestNotificationId,
      title: 'Test reminder',
      body:
          'This is a Medora test reminder (fires ~10s after the app is closed).',
      scheduledDate: tz.TZDateTime.from(fireAt, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'doses_dev_${settings.reminderSound}',
          'Reminders — Test',
          channelDescription: 'Developer test reminders',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          playSound: settings.soundEnabled,
          sound: settings.soundEnabled
              ? RawResourceAndroidNotificationSound(res)
              : null,
          enableVibration: settings.vibrateEnabled,
          actions: _androidDoseActions(isMultiMedicine: false),
        ),
        iOS: DarwinNotificationDetails(
          categoryIdentifier: kDarwinCategorySingle,
          presentSound: settings.soundEnabled,
          sound: settings.soundEnabled ? '$res.wav' : null,
        ),
      ),
      androidScheduleMode: exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '${ReminderConfig.devTestNotificationId}',
    );
  }

  Future<List<PendingNotificationRequest>> listScheduled() {
    return _plugin.pendingNotificationRequests();
  }
}
