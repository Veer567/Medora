import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Person;
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/formatting/time_formatter.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/notifications/refill_alert_planner.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';

Medicine _med({
  int id = 10,
  String name = 'Amlodipine',
  String strength = '5 mg',
  String instructions = '',
}) {
  return Medicine(
    id: id,
    personId: 1,
    name: name,
    strength: strength,
    genericName: name.toLowerCase(),
    colorHex: '#4F7CAC',
    shape: 'capsule',
    doseAmount: 1.0,
    unit: 'tablet',
    isAsNeeded: false,
    instructions: instructions,
    stockCount: 10.0,
    status: 'active',
    keepHomeTime: false,
    zeroStockAlertSent: false,
    createdAt: DateTime(2026, 1, 1),
  );
}

Person _person({int id = 1, String name = 'Me'}) {
  return Person(
    id: id,
    name: name,
    isOwner: id == 1,
    followUpSlotMask: 0,
    createdAt: DateTime(2026, 1, 1),
  );
}

DoseGroupTarget _group({
  int personId = 1,
  required DateTime plannedAt,
  List<int> doseIds = const <int>[1],
  List<int> medIds = const <int>[10],
  int repeatIndex = 0,
  int repeatTotal = 0,
}) {
  return DoseGroupTarget(
    notificationId: ReminderPlanner.groupNotificationId(
      personId,
      plannedAt,
      repeatIndex: repeatIndex,
    ),
    personId: personId,
    plannedAt: plannedAt,
    fireAt: plannedAt,
    doseIds: doseIds,
    medicineIds: medIds,
    repeatIndex: repeatIndex,
    repeatTotal: repeatTotal,
    repeatIntervalMinutes: 10,
  );
}

void main() {
  group('formatTimeLabel (TimeFormatter integration)', () {
    test('formats 12-hour and 24-hour times', () {
      expect(
        formatTimeLabel(
          DateTime(2026, 11, 28, 13, 30),
          preference: TimeFormatPreference.h12,
        ),
        '1:30 PM',
      );
      expect(
        formatTimeLabel(
          DateTime(2026, 11, 28, 13, 30),
          preference: TimeFormatPreference.h24,
        ),
        '13:30',
      );
    });
  });

  group('Grouped & repeat content builders (Spec 3.16, 3.20, 3.22, 3.23)', () {
    test('single medicine keeps name + strength and repeat notice', () {
      final dt = DateTime(2026, 11, 28, 13, 30);
      final BuiltNotificationContent c = buildGroupNotificationContent(
        target: _group(plannedAt: dt, repeatTotal: 2),
        person: _person(),
        medicines: <Medicine>[_med()],
        multiPerson: false,
        lockScreenPrivacy: true,
        hideNamesInText: false,
      );
      expect(c.title, 'Amlodipine 5 mg');
      expect(
        c.body,
        "Your 1:30 PM pill · I'll remind you again in 10 min, up to 2 times, unless you answer.",
      );
    });

    test(
      'multi-medicine group uses "N medicines at time" and person prefix',
      () {
        final dt = DateTime(2026, 11, 28, 8, 0);
        final BuiltNotificationContent c = buildGroupNotificationContent(
          target: _group(
            personId: 2,
            plannedAt: dt,
            doseIds: <int>[1, 2, 3],
            medIds: <int>[10, 11, 12],
          ),
          person: _person(id: 2, name: 'Mom'),
          medicines: <Medicine>[
            _med(id: 10, name: 'Metformin'),
            _med(id: 11, name: 'Vitamin D3'),
            _med(id: 12, name: 'Calcium'),
          ],
          multiPerson: true,
          lockScreenPrivacy: false,
          hideNamesInText: false,
          timePreference: TimeFormatPreference.h24,
        );
        expect(c.title, 'Mom: 3 medicines at 08:00');
        expect(c.body, 'Metformin, Vitamin D3, Calcium');
      },
    );

    test('iOS lock-screen privacy hides medicine and person names', () {
      final dt = DateTime(2026, 11, 28, 8, 0);
      final BuiltNotificationContent c = buildGroupNotificationContent(
        target: _group(plannedAt: dt),
        person: _person(id: 2, name: 'Mom'),
        medicines: <Medicine>[_med()],
        multiPerson: true,
        lockScreenPrivacy: true,
        hideNamesInText: true,
      );
      expect(c.title, 'MediRem');
      expect(c.body, 'MediRem: time for a dose');

      final BuiltNotificationContent r = buildRefillNotificationContent(
        group: RefillNotificationGroup(
          notificationId: 50010001,
          personId: 2,
          fireAt: dt,
          items: <RefillAlertItem>[
            RefillAlertItem(medicine: _med(), daysLeft: 4, isZeroStock: false),
          ],
        ),
        person: _person(id: 2, name: 'Mom'),
        multiPerson: true,
        lockScreenPrivacy: true,
        hideNamesInText: true,
      );
      expect(r.body, 'MediRem: a medicine is running low');
    });
  });

  group('reminderActionFromId', () {
    test('maps single, group, and refill action ids', () {
      expect(reminderActionFromId(kActionTaken), ReminderAction.taken);
      expect(reminderActionFromId(kActionSnooze), ReminderAction.snooze);
      expect(reminderActionFromId(kActionSkip), ReminderAction.skip);
      expect(reminderActionFromId(kActionTakeAll), ReminderAction.takeAll);
      expect(reminderActionFromId(kActionSkipAll), ReminderAction.skipAll);
      expect(
        reminderActionFromId(kActionRefillTomorrow),
        ReminderAction.refillTomorrow,
      );
      expect(reminderActionFromId('unknown'), isNull);
    });
  });

  group('buildReminderDetails', () {
    test('channels are scoped by personId, sound, and vibration', () {
      final NotificationDetails d1 = buildReminderDetails(
        personId: 1,
        personName: 'Me',
        lockScreenPrivacy: true,
        soundEnabled: true,
        sound: 'chime',
        vibrateEnabled: true,
      );
      final NotificationDetails d2 = buildReminderDetails(
        personId: 2,
        personName: 'Mom',
        lockScreenPrivacy: true,
        soundEnabled: true,
        sound: 'bell',
        vibrateEnabled: false,
      );
      expect(d1.android!.channelId, 'doses_p1_chime_v1');
      expect(d2.android!.channelId, 'doses_p2_bell_v0');
      expect(d2.android!.enableVibration, isFalse);
    });

    test(
      'multi-medicine group exposes Take all / Snooze / Skip all actions',
      () {
        final NotificationDetails d = buildReminderDetails(
          personId: 1,
          personName: 'Me',
          lockScreenPrivacy: true,
          soundEnabled: true,
          isMultiMedicine: true,
        );
        expect(
          d.android!.actions!
              .map((AndroidNotificationAction a) => a.id)
              .toList(),
          <String>[kActionTakeAll, kActionSnooze, kActionSkipAll],
        );
      },
    );

    test('single medicine exposes Taken / Snooze / Skip actions', () {
      final NotificationDetails d = buildReminderDetails(
        personId: 1,
        personName: 'Me',
        lockScreenPrivacy: true,
        soundEnabled: true,
        isMultiMedicine: false,
      );
      expect(
        d.android!.actions!.map((AndroidNotificationAction a) => a.id).toList(),
        <String>[kActionTaken, kActionSnooze, kActionSkip],
      );
    });
  });
}
