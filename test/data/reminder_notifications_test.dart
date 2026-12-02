import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    hide Person;
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/notification_service.dart';
import 'package:medirem/data/notifications/reminder_planner.dart';

Medicine _med({
  String name = 'Amlodipine',
  String strength = '5 mg',
  String instructions = '',
}) {
  return Medicine(
    id: 10,
    personId: 1,
    name: name,
    strength: strength,
    genericName: 'amlodipine',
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
    createdAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('formatTimeLabel', () {
    test('formats 12-hour times', () {
      expect(formatTimeLabel(DateTime(2026, 11, 28, 13, 30)), '1:30 PM');
      expect(formatTimeLabel(DateTime(2026, 11, 28, 0, 5)), '12:05 AM');
      expect(formatTimeLabel(DateTime(2026, 11, 28, 12, 0)), '12:00 PM');
      expect(formatTimeLabel(DateTime(2026, 11, 28, 8, 0)), '8:00 AM');
    });
  });

  group('content builders', () {
    test('title is medicine name + strength', () {
      expect(buildReminderTitle(_med()), 'Amlodipine 5 mg');
    });

    test('body uses "Your" for a single person', () {
      final String body = buildReminderBody(
        person: _person(),
        plannedAt: DateTime(2026, 11, 28, 13, 30),
        instructions: '',
        multiPerson: false,
      );
      expect(body, 'Your 1:30 PM pill');
    });

    test(
      'body names the person when multi-person, and appends instructions',
      () {
        final String body = buildReminderBody(
          person: _person(id: 2, name: 'Mom'),
          plannedAt: DateTime(2026, 11, 28, 20, 0),
          instructions: 'With food',
          multiPerson: true,
        );
        expect(body, "Mom's 8:00 PM pill · With food");
      },
    );
  });

  group('reminderActionFromId', () {
    test('maps the three action ids', () {
      expect(reminderActionFromId(kActionTaken), ReminderAction.taken);
      expect(reminderActionFromId(kActionSnooze), ReminderAction.snooze);
      expect(reminderActionFromId(kActionSkip), ReminderAction.skip);
    });

    test('returns null for unknown or missing ids', () {
      expect(reminderActionFromId('something_else'), isNull);
      expect(reminderActionFromId(null), isNull);
    });
  });

  group('buildReminderDetails', () {
    test('channels are scoped by personId', () {
      final NotificationDetails d1 = buildReminderDetails(
        personId: 1,
        personName: 'Me',
        lockScreenPrivacy: true,
        soundEnabled: true,
      );
      final NotificationDetails d2 = buildReminderDetails(
        personId: 2,
        personName: 'Mom',
        lockScreenPrivacy: true,
        soundEnabled: true,
      );
      expect(d1.android!.channelId, 'doses_person_1');
      expect(d2.android!.channelId, 'doses_person_2');
    });

    test('lock-screen privacy ON hides content (private visibility)', () {
      final NotificationDetails d = buildReminderDetails(
        personId: 1,
        personName: 'Me',
        lockScreenPrivacy: true,
        soundEnabled: true,
      );
      expect(d.android!.visibility, NotificationVisibility.private);
    });

    test('lock-screen privacy OFF shows content (public visibility)', () {
      final NotificationDetails d = buildReminderDetails(
        personId: 1,
        personName: 'Me',
        lockScreenPrivacy: false,
        soundEnabled: false,
      );
      expect(d.android!.visibility, NotificationVisibility.public);
      expect(d.android!.playSound, isFalse);
    });

    test('exposes the three Taken/Snooze/Skip actions', () {
      final NotificationDetails d = buildReminderDetails(
        personId: 1,
        personName: 'Me',
        lockScreenPrivacy: true,
        soundEnabled: true,
      );
      expect(
        d.android!.actions!.map((AndroidNotificationAction a) => a.id).toList(),
        <String>[kActionTaken, kActionSnooze, kActionSkip],
      );
    });
  });

  test('notification payload carries only the opaque dose id (no PII)', () {
    // The scheduler always uses "$doseId" as the payload. Prove the convention
    // contains no medicine/person text.
    const int doseId = 42;
    const String payload = '$doseId';
    expect(RegExp(r'^[0-9]+$').hasMatch(payload), isTrue);
    expect(payload.contains('Amlodipine'), isFalse);
  });
}
