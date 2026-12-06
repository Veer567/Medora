import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/family/data/family_models.dart';
import 'package:medirem/features/family/data/family_sync_payload.dart';
import 'package:medirem/features/today/application/today_view_model.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 6, 13, 40);

  Medicine makeMed(int id, String name) => Medicine(
    id: id,
    personId: 1,
    name: name,
    strength: '500 mg',
    genericName: name,
    colorHex: '#EDE7D6',
    shape: 'oval',
    doseAmount: 1.0,
    unit: 'tablet',
    isAsNeeded: false,
    minGapHours: null,
    maxDosesPerDay: null,
    instructions: 'After food',
    stockCount: 14.0,
    status: 'active',
    pausedUntil: null,
    previousStatus: null,
    keepHomeTime: false,
    homeTimeZoneId: null,
    refillThresholdDays: null,
    lastRefillAlertThreshold: null,
    zeroStockAlertSent: false,
    refillSnoozedUntil: null,
    createdAt: DateTime(2026, 12, 1),
  );

  DoseEvent makeDose(
    int id,
    int medId,
    DateTime planned,
    String status, {
    DateTime? takenAt,
  }) => DoseEvent(
    id: id,
    personId: 1,
    scheduleId: 1,
    medicineId: medId,
    plannedAt: planned,
    logicalDate: '2026-12-06',
    timeZoneId: 'Asia/Kolkata',
    amount: 1.0,
    status: status,
    takenAt: takenAt,
    recordedAt: takenAt,
    snoozedUntil: null,
    isEdited: false,
  );

  TodayView buildView(List<Medicine> meds, List<DoseEvent> doses) {
    final Medicine m1 = meds[0];
    final Medicine m2 = meds[1];
    return TodayView(
      slots: <SlotVm>[
        SlotVm(
          index: 0,
          name: 'Morning',
          doses: <DoseVm>[
            DoseVm(
              dose: doses[0],
              medicine: m1,
              status: DoseDisplayStatus.taken,
              isDue: false,
            ),
          ],
        ),
        SlotVm(
          index: 1,
          name: 'Afternoon',
          doses: <DoseVm>[
            DoseVm(
              dose: doses[1],
              medicine: m2,
              status: DoseDisplayStatus.missed,
              isDue: true,
            ),
          ],
        ),
        const SlotVm(index: 2, name: 'Evening', doses: <DoseVm>[]),
        const SlotVm(index: 3, name: 'Night', doses: <DoseVm>[]),
      ],
      currentSlot: 1,
      pillsLeft: 1,
      missedCount: 1,
      hasAnyDoses: true,
    );
  }

  test('omits all medicine names when shareMedicineNames is false', () {
    final List<Medicine> meds = <Medicine>[
      makeMed(1, 'Dolo 650'),
      makeMed(2, 'SecretMedName'),
    ];
    final List<DoseEvent> doses = <DoseEvent>[
      makeDose(
        1,
        1,
        DateTime(2026, 12, 6, 8, 0),
        'taken',
        takenAt: DateTime(2026, 12, 6, 8, 5),
      ),
      makeDose(2, 2, DateTime(2026, 12, 6, 13, 30), 'missed'),
    ];
    final TodayView view = buildView(meds, doses);

    final PatientTraySyncPayload payload = PatientTraySyncPayload.fromLocal(
      view: view,
      doses: doses,
      medicines: meds,
      shareMedicineNames: false,
      now: now,
    );
    final Map<String, dynamic> map = payload.toMap(shareMedicineNames: false);
    final String serialized = jsonEncode(map);

    expect(payload.overdueMedicineName, isNull);
    expect(map.containsKey('overdueMedicineName'), isFalse);
    expect(serialized.contains('SecretMedName'), isFalse);
    expect(serialized.contains('Dolo 650'), isFalse);
    expect(payload.overdueMinutes, 10);
    expect(payload.overdueSlotLabel, 'Aft');
    expect(payload.slots[0].state, FamilySlotState.done);
    expect(payload.slots[1].state, FamilySlotState.missed);
  });

  test('includes overdue medicine name when shareMedicineNames is true', () {
    final List<Medicine> meds = <Medicine>[
      makeMed(1, 'Dolo 650'),
      makeMed(2, 'Metformin'),
    ];
    final List<DoseEvent> doses = <DoseEvent>[
      makeDose(
        1,
        1,
        DateTime(2026, 12, 6, 8, 0),
        'taken',
        takenAt: DateTime(2026, 12, 6, 8, 5),
      ),
      makeDose(2, 2, DateTime(2026, 12, 6, 13, 30), 'missed'),
    ];
    final TodayView view = buildView(meds, doses);

    final PatientTraySyncPayload payload = PatientTraySyncPayload.fromLocal(
      view: view,
      doses: doses,
      medicines: meds,
      shareMedicineNames: true,
      now: now,
    );
    final Map<String, dynamic> map = payload.toMap(shareMedicineNames: true);

    expect(payload.overdueMedicineName, 'Metformin');
    expect(map['overdueMedicineName'], 'Metformin');
  });
}
