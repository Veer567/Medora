import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/notifications/refill_alert_planner.dart';

Medicine _med({
  required int id,
  int personId = 1,
  String name = 'Amlodipine',
  double stockCount = 4.0,
  double doseAmount = 1.0,
  bool isAsNeeded = false,
  String status = 'active',
  int? refillThresholdDays,
  int? lastRefillAlertThreshold,
  bool zeroStockAlertSent = false,
  DateTime? refillSnoozedUntil,
}) {
  return Medicine(
    id: id,
    personId: personId,
    name: name,
    strength: '5 mg',
    genericName: name.toLowerCase(),
    colorHex: '#4F7CAC',
    shape: 'capsule',
    doseAmount: doseAmount,
    unit: 'tablet',
    isAsNeeded: isAsNeeded,
    instructions: '',
    stockCount: stockCount,
    status: status,
    keepHomeTime: false,
    refillThresholdDays: refillThresholdDays,
    lastRefillAlertThreshold: lastRefillAlertThreshold,
    zeroStockAlertSent: zeroStockAlertSent,
    refillSnoozedUntil: refillSnoozedUntil,
    createdAt: DateTime(2026, 1, 1),
  );
}

Schedule _sched({required int medId, int personId = 1}) {
  return Schedule(
    id: medId * 10,
    personId: personId,
    medicineId: medId,
    times: '["08:00"]',
    timeZoneId: 'UTC',
    ruleType: 'daily',
    startDate: DateTime(2026, 1, 1),
  );
}

UserSetting _settings({
  bool refillAlertsEnabled = true,
  String refillThresholdsDays = '[5,2]',
  String refillAlertTime = '09:00',
}) {
  return UserSetting(
    id: 1,
    ownerName: 'Veer',
    dayStartMinutes: 240,
    defaultMorningTime: '08:00',
    defaultAfternoonTime: '13:30',
    defaultEveningTime: '20:00',
    defaultNightTime: '21:30',
    graceWindowMinutes: 60,
    repeatCount: 2,
    repeatIntervalMinutes: 10,
    reminderSound: 'chime',
    vibrateEnabled: true,
    refillAlertsEnabled: refillAlertsEnabled,
    refillThresholdsDays: refillThresholdsDays,
    refillAlertTime: refillAlertTime,
    tzChangeMode: 'ask',
    lockScreenPrivacy: true,
    appLockEnabled: false,
    appLockDelaySeconds: 0,
    onboardingCompleted: false,
    themeMode: 'system',
    timeFormat: 'system',
    simpleMode: false,
    soundEnabled: true,
    reducedMotion: false,
    easyModeEnabled: false,
    easyNotifyHelperOnMissed: true,
    easyAutoReadAloud: false,
    scanAskBeforeUpload: true,
  );
}

void main() {
  const RefillAlertPlanner planner = RefillAlertPlanner();
  final DateTime morning8 = DateTime(2026, 11, 28, 8, 0);

  group('RefillAlertPlanner (Spec 3.23)', () {
    test(
      'threshold crossing fires once and only once, then fires again on lower threshold',
      () {
        final settings = _settings();
        final medAt4 = _med(id: 1, stockCount: 4.0);
        final sched = _sched(medId: 1);

        // 1. Crosses 5-day threshold at 08:00 -> scheduled for 09:00 today
        final res1 = planner.evaluate(
          medicines: <Medicine>[medAt4],
          schedules: <Schedule>[sched],
          settings: settings,
          now: morning8,
        );
        expect(res1.groups.length, 1);
        expect(res1.groups.single.fireAt, DateTime(2026, 11, 28, 9, 0));
        expect(res1.stateUpdates.single.lastRefillAlertThreshold, 5);

        // 2. After 09:00 has passed with same threshold persisted: does NOT repeat daily
        final medAfter5 = _med(
          id: 1,
          stockCount: 4.0,
          lastRefillAlertThreshold: 5,
          refillSnoozedUntil: DateTime(2026, 11, 28, 9, 0),
        );
        final res2 = planner.evaluate(
          medicines: <Medicine>[medAfter5],
          schedules: <Schedule>[sched],
          settings: settings,
          now: DateTime(2026, 11, 29, 8, 0),
        );
        expect(res2.groups, isEmpty);
        expect(res2.stateUpdates, isEmpty);

        // 3. Dropping to 2 days crosses the 2-day threshold -> fires once
        final medAt2 = _med(
          id: 1,
          stockCount: 2.0,
          lastRefillAlertThreshold: 5,
        );
        final res3 = planner.evaluate(
          medicines: <Medicine>[medAt2],
          schedules: <Schedule>[sched],
          settings: settings,
          now: DateTime(2026, 11, 30, 8, 0),
        );
        expect(res3.groups.length, 1);
        expect(res3.stateUpdates.single.lastRefillAlertThreshold, 2);
      },
    );

    test('zero stock triggers a final "has run out" alert once', () {
      final settings = _settings();
      final medZero = _med(id: 1, stockCount: 0.0, lastRefillAlertThreshold: 2);
      final res = planner.evaluate(
        medicines: <Medicine>[medZero],
        schedules: <Schedule>[_sched(medId: 1)],
        settings: settings,
        now: morning8,
      );
      expect(res.groups.length, 1);
      expect(res.groups.single.items.single.isZeroStock, isTrue);
      expect(res.stateUpdates.single.zeroStockAlertSent, isTrue);

      // Already sent -> silent afterwards
      final resAgain = planner.evaluate(
        medicines: <Medicine>[
          _med(
            id: 1,
            stockCount: 0.0,
            lastRefillAlertThreshold: 2,
            zeroStockAlertSent: true,
          ),
        ],
        schedules: <Schedule>[_sched(medId: 1)],
        settings: settings,
        now: DateTime(2026, 11, 29, 8, 0),
      );
      expect(resAgain.groups, isEmpty);
    });

    test(
      'merges multiple low medicines for same person on same day into one notification',
      () {
        final settings = _settings();
        final res = planner.evaluate(
          medicines: <Medicine>[
            _med(id: 1, name: 'Amlodipine', stockCount: 4.0),
            _med(id: 2, name: 'Metformin', stockCount: 3.0),
          ],
          schedules: <Schedule>[_sched(medId: 1), _sched(medId: 2)],
          settings: settings,
          now: morning8,
        );
        expect(res.groups.length, 1);
        expect(res.groups.single.items.length, 2);
        expect(res.groups.single.payload, 'r:1:2026-11-28:1,2');
      },
    );

    test('per-medicine refillThresholdDays overrides first threshold', () {
      final settings = _settings(refillThresholdsDays: '[5,2]');
      final med = _med(id: 1, stockCount: 7.0, refillThresholdDays: 7);
      final res = planner.evaluate(
        medicines: <Medicine>[med],
        schedules: <Schedule>[_sched(medId: 1)],
        settings: settings,
        now: morning8,
      );
      expect(res.groups.length, 1);
      expect(res.stateUpdates.single.lastRefillAlertThreshold, 7);
    });

    test('as-needed medicine alerts on pill count (default 5)', () {
      final settings = _settings();
      final prn = _med(
        id: 1,
        name: 'Dolo 650',
        isAsNeeded: true,
        stockCount: 5.0,
      );
      final res = planner.evaluate(
        medicines: <Medicine>[prn],
        schedules: <Schedule>[],
        settings: settings,
        now: morning8,
      );
      expect(res.groups.length, 1);
      expect(res.groups.single.items.single.daysLeft, isNull);
    });

    test('paused, finished, and archived medicines never alert', () {
      final settings = _settings();
      final res = planner.evaluate(
        medicines: <Medicine>[
          _med(id: 1, stockCount: 1.0, status: 'paused'),
          _med(id: 2, stockCount: 1.0, status: 'finished'),
          _med(id: 3, stockCount: 1.0, status: 'archived'),
        ],
        schedules: <Schedule>[
          _sched(medId: 1),
          _sched(medId: 2),
          _sched(medId: 3),
        ],
        settings: settings,
        now: morning8,
      );
      expect(res.groups, isEmpty);
    });

    test('"tomorrow" snooze keeps notification scheduled for next day', () {
      final settings = _settings();
      final tomorrowAt9 = RefillAlertPlanner.tomorrowAlertInstant(
        morning8,
        '09:00',
      );
      expect(tomorrowAt9, DateTime(2026, 11, 29, 9, 0));

      final med = _med(
        id: 1,
        stockCount: 4.0,
        lastRefillAlertThreshold: 5,
        refillSnoozedUntil: tomorrowAt9,
      );
      final res = planner.evaluate(
        medicines: <Medicine>[med],
        schedules: <Schedule>[_sched(medId: 1)],
        settings: settings,
        now: DateTime(2026, 11, 28, 10, 0),
      );
      expect(res.groups.length, 1);
      expect(res.groups.single.fireAt, tomorrowAt9);
    });
  });
}
