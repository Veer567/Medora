import 'dart:ui' show DartPluginRegistrant;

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
import 'reminder_planner.dart';

// ---------------------------------------------------------------------------
// Constants shared by the foreground service and the background isolate.
// Payloads are OPAQUE: they carry only the dose id (an integer). No medicine
// name, strength, dose or person name is ever placed in a payload.
// ---------------------------------------------------------------------------

const String kActionTaken = 'dose_taken';
const String kActionSnooze = 'dose_snooze';
const String kActionSkip = 'dose_skip';
const String kDarwinCategory = 'dose_reminder';
const String _kIconResource = 'ic_notification';

ReminderAction? reminderActionFromId(String? actionId) {
  switch (actionId) {
    case kActionTaken:
      return ReminderAction.taken;
    case kActionSnooze:
      return ReminderAction.snooze;
    case kActionSkip:
      return ReminderAction.skip;
    default:
      return null;
  }
}

/// Applies a reminder action to the database. Pure w.r.t. the UI and the
/// plugin, so it is unit-tested with an in-memory [DoseRepository].
Future<void> applyReminderAction(
  DoseRepository repo,
  int doseId,
  ReminderAction action,
) async {
  switch (action) {
    case ReminderAction.taken:
      await repo.markTaken(doseId);
      break;
    case ReminderAction.skip:
      await repo.markSkipped(doseId);
      break;
    case ReminderAction.snooze:
      await repo.snoozeDose(doseId);
      break;
  }
}

// ---------------------------------------------------------------------------
// Timezone configuration (shared; safe to call repeatedly).
// ---------------------------------------------------------------------------

bool _tzConfigured = false;

Future<void> ensureTimezoneConfigured() async {
  if (_tzConfigured) {
    return;
  }
  tz_data.initializeTimeZones();
  try {
    final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
  } catch (_) {
    // Leave the default (UTC) if the device timezone cannot be resolved.
  }
  _tzConfigured = true;
}

// ---------------------------------------------------------------------------
// Content builders (shared). The full content is always built; lock-screen
// redaction is handled by Android via NotificationVisibility.private, so no
// sensitive string is placed in the payload.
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

String buildReminderTitle(Medicine med) {
  final String strength = med.strength.trim();
  return strength.isEmpty ? med.name : '${med.name} $strength';
}

String buildReminderBody({
  required Person person,
  required DateTime plannedAt,
  required String instructions,
  required bool multiPerson,
}) {
  final String owner = multiPerson ? "${person.name}'s" : 'Your';
  final String base = '$owner ${formatTimeLabel(plannedAt)} pill';
  final String note = instructions.trim();
  return note.isEmpty ? base : '$base · $note';
}

List<AndroidNotificationAction> _androidActions() =>
    <AndroidNotificationAction>[
      const AndroidNotificationAction(
        kActionTaken,
        'Taken',
        showsUserInterface: false,
        cancelNotification: true,
      ),
      const AndroidNotificationAction(
        kActionSnooze,
        'Snooze',
        showsUserInterface: false,
        cancelNotification: true,
      ),
      const AndroidNotificationAction(
        kActionSkip,
        'Skip',
        showsUserInterface: false,
        cancelNotification: true,
      ),
    ];

NotificationDetails buildReminderDetails({
  required int personId,
  required String personName,
  required bool lockScreenPrivacy,
  required bool soundEnabled,
}) {
  final AndroidNotificationDetails android = AndroidNotificationDetails(
    'doses_person_$personId',
    'Reminders — $personName',
    channelDescription: 'Medication reminders',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.reminder,
    visibility: lockScreenPrivacy
        ? NotificationVisibility.private
        : NotificationVisibility.public,
    playSound: soundEnabled,
    actions: _androidActions(),
  );
  final DarwinNotificationDetails ios = DarwinNotificationDetails(
    categoryIdentifier: kDarwinCategory,
    presentSound: soundEnabled,
  );
  return NotificationDetails(android: android, iOS: ios);
}

// ---------------------------------------------------------------------------
// Background isolate handler. Runs with the app fully closed. Opens its own
// encrypted database connection (key read from the secure store inside
// AppDatabase; never logged or exposed), updates the dose and, for snooze,
// schedules a fresh reminder.
// ---------------------------------------------------------------------------

@pragma('vm:entry-point')
Future<void> notificationTapBackground(NotificationResponse response) async {
  final ReminderAction? action = reminderActionFromId(response.actionId);
  if (action == null) {
    return;
  }
  final int? doseId = int.tryParse(response.payload ?? '');
  if (doseId == null) {
    return;
  }
  try {
    DartPluginRegistrant.ensureInitialized();
    final AppDatabase db = AppDatabase();
    try {
      await applyReminderAction(DoseRepository(db), doseId, action);
      if (action == ReminderAction.snooze) {
        await _rescheduleSnoozeInBackground(db, doseId);
      }
    } finally {
      await db.close();
    }
  } catch (_) {
    // Never log PII or the key. The next app-open reconcile repairs state.
  }
}

Future<void> _rescheduleSnoozeInBackground(AppDatabase db, int doseId) async {
  final DoseEvent? dose = await (db.select(
    db.doseEvents,
  )..where(($DoseEventsTable t) => t.id.equals(doseId))).getSingleOrNull();
  if (dose == null || dose.status != 'pending') {
    return;
  }
  final Medicine? med =
      await (db.select(db.medicines)
            ..where(($MedicinesTable t) => t.id.equals(dose.medicineId)))
          .getSingleOrNull();
  final Person? person = await (db.select(
    db.persons,
  )..where(($PersonsTable t) => t.id.equals(dose.personId))).getSingleOrNull();
  if (med == null || person == null) {
    return;
  }
  final UserSetting? settings = await (db.select(
    db.userSettings,
  )..limit(1)).getSingleOrNull();
  final bool multi = (await db.select(db.persons).get()).length > 1;

  await ensureTimezoneConfigured();
  final FlutterLocalNotificationsPlugin plugin =
      FlutterLocalNotificationsPlugin();
  await plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(_kIconResource),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  final DateTime fireAt = DateTime.now().add(ReminderConfig.snoozeDuration);
  await plugin.zonedSchedule(
    id: doseId,
    title: buildReminderTitle(med),
    body: buildReminderBody(
      person: person,
      plannedAt: dose.plannedAt,
      instructions: med.instructions,
      multiPerson: multi,
    ),
    scheduledDate: tz.TZDateTime.from(fireAt, tz.local),
    notificationDetails: buildReminderDetails(
      personId: person.id,
      personName: person.name,
      lockScreenPrivacy: settings?.lockScreenPrivacy ?? true,
      soundEnabled: settings?.soundEnabled ?? true,
    ),
    // Snooze uses inexact scheduling so it never needs exact-alarm permission.
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    payload: '$doseId',
  );
}

@pragma('vm:entry-point')
void onForegroundNotificationResponse(NotificationResponse response) {
  NotificationService.instance?.handleForegroundResponse(response);
}

// ---------------------------------------------------------------------------
// The result of a reconcile pass, surfaced to the UI.
// ---------------------------------------------------------------------------

class ReminderReconcileResult {
  const ReminderReconcileResult({
    required this.scheduledCount,
    required this.horizonEnd,
    required this.runsOutSoon,
  });

  final int scheduledCount;
  final DateTime? horizonEnd;
  final bool runsOutSoon;
}

// ---------------------------------------------------------------------------
// Foreground notification service.
// ---------------------------------------------------------------------------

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
  }) : _db = db,
       _doseRepo = doseRepo,
       _medRepo = medRepo,
       _settingsRepo = settingsRepo,
       _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _planner = planner;

  final AppDatabase _db;
  final DoseRepository _doseRepo;
  // ignore: unused_field
  final MedicineRepository _medRepo;
  final SettingsRepository _settingsRepo;
  final FlutterLocalNotificationsPlugin _plugin;
  final ReminderPlanner _planner;

  /// Set during [init] so the top-level foreground callback can route to the
  /// live instance (which uses the app's existing database connection).
  static NotificationService? instance;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) {
      return;
    }
    await ensureTimezoneConfigured();
    final DarwinNotificationCategory darwinCategory =
        DarwinNotificationCategory(
          kDarwinCategory,
          actions: <DarwinNotificationAction>[
            DarwinNotificationAction.plain(kActionTaken, 'Taken'),
            DarwinNotificationAction.plain(kActionSnooze, 'Snooze'),
            DarwinNotificationAction.plain(kActionSkip, 'Skip'),
          ],
        );
    final InitializationSettings initSettings = InitializationSettings(
      android: const AndroidInitializationSettings(_kIconResource),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: <DarwinNotificationCategory>[darwinCategory],
      ),
    );
    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: onForegroundNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    instance = this;
    _initialized = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Requests POST_NOTIFICATIONS (Android 13+) / iOS alert permission.
  Future<bool> requestPermissions() async {
    final bool? android = await _android?.requestNotificationsPermission();
    final IOSFlutterLocalNotificationsPlugin? ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return android ?? true;
  }

  /// Whether exact alarms may currently be scheduled. Non-Android returns true.
  Future<bool> canScheduleExact() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _android;
    if (android == null) {
      return true;
    }
    return await android.canScheduleExactNotifications() ?? false;
  }

  /// Opens the system "Alarms & reminders" settings page.
  Future<void> requestExactAlarmsPermission() async {
    await _android?.requestExactAlarmsPermission();
  }

  Future<void> handleForegroundResponse(NotificationResponse response) async {
    final ReminderAction? action = reminderActionFromId(response.actionId);
    final int? doseId = int.tryParse(response.payload ?? '');
    if (action == null || doseId == null) {
      return;
    }
    await applyReminderAction(_doseRepo, doseId, action);
    await reconcileAll();
  }

  /// Brings the scheduled notification set into exact agreement with the
  /// database for every person. Returns the scheduled count, horizon and a
  /// "runs out soon" flag.
  Future<ReminderReconcileResult> reconcileAll() async {
    final DateTime now = DateTime.now();
    final List<Person> persons = await _db.select(_db.persons).get();
    final bool multi = persons.length > 1;
    final Map<int, Person> personsById = <int, Person>{
      for (final Person p in persons) p.id: p,
    };
    final Map<int, Medicine> medsById = <int, Medicine>{
      for (final Medicine m in await _db.select(_db.medicines).get()) m.id: m,
    };
    final UserSetting settings = await _settingsRepo.getSettings();

    final DateTime from = now.subtract(const Duration(days: 1));
    final DateTime to = now.add(
      const Duration(days: ReminderConfig.horizonDays),
    );
    final List<DoseEvent> allDoses = <DoseEvent>[];
    for (final Person p in persons) {
      allDoses.addAll(
        await _doseRepo.getDosesForRange(personId: p.id, from: from, to: to),
      );
    }
    final Map<int, DoseEvent> doseById = <int, DoseEvent>{
      for (final DoseEvent d in allDoses) d.id: d,
    };

    final List<ReminderTarget> targets = _planner.selectTargets(
      allDoses,
      now: now,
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
    for (final ReminderTarget t in plan.toSchedule) {
      final Medicine? med = medsById[t.medicineId];
      final Person? person = personsById[t.personId];
      final DoseEvent? dose = doseById[t.doseId];
      if (med == null || person == null || dose == null) {
        continue;
      }
      await _schedule(
        target: t,
        med: med,
        person: person,
        plannedAt: dose.plannedAt,
        multiPerson: multi,
        settings: settings,
        exactAllowed: exactAllowed,
      );
    }

    return ReminderReconcileResult(
      scheduledCount: plan.toSchedule.length,
      horizonEnd: _planner.horizonEnd(targets),
      runsOutSoon: _planner.runsOutSoon(targets, now: now),
    );
  }

  Future<void> _schedule({
    required ReminderTarget target,
    required Medicine med,
    required Person person,
    required DateTime plannedAt,
    required bool multiPerson,
    required UserSetting settings,
    required bool exactAllowed,
  }) async {
    await _plugin.zonedSchedule(
      id: target.doseId,
      title: buildReminderTitle(med),
      body: buildReminderBody(
        person: person,
        plannedAt: plannedAt,
        instructions: med.instructions,
        multiPerson: multiPerson,
      ),
      scheduledDate: tz.TZDateTime.from(target.fireAt, tz.local),
      notificationDetails: buildReminderDetails(
        personId: person.id,
        personName: person.name,
        lockScreenPrivacy: settings.lockScreenPrivacy,
        soundEnabled: settings.soundEnabled,
      ),
      androidScheduleMode: exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: '${target.doseId}',
    );
  }

  Future<void> cancelDose(int doseId) => _plugin.cancel(id: doseId);

  // ---- Dev-only tools (guarded by kDebugMode at the call sites) ----

  Future<void> showTestReminderIn10s() async {
    await ensureTimezoneConfigured();
    final bool exactAllowed = await canScheduleExact();
    final DateTime fireAt = DateTime.now().add(const Duration(seconds: 10));
    await _plugin.zonedSchedule(
      id: ReminderConfig.devTestNotificationId,
      title: 'Test reminder',
      body:
          'This is a MediRem test reminder (fires ~10s after the app is closed).',
      scheduledDate: tz.TZDateTime.from(fireAt, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'doses_dev',
          'Reminders — Test',
          channelDescription: 'Developer test reminders',
          importance: Importance.max,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          actions: _androidActions(),
        ),
        iOS: const DarwinNotificationDetails(
          categoryIdentifier: kDarwinCategory,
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
