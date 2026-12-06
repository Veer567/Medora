import '../../../core/formatting/time_formatter.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_view_model.dart';
import 'family_models.dart';

/// Privacy-enforcing cloud sync builder (MEDIREM_SPEC.md §3.5, Security Rule 9).
///
/// Guarantees zero medicine names leave the device when
/// [shareMedicineNames] is false.
class PatientTraySyncPayload {
  const PatientTraySyncPayload({
    required this.lastDoseLoggedLabel,
    required this.overdueSlotLabel,
    required this.overdueTimeLabel,
    required this.overdueMinutes,
    required this.overdueMedicineName,
    required this.slots,
    required this.updatedAtIso,
  });

  final String lastDoseLoggedLabel;
  final String overdueSlotLabel;
  final String overdueTimeLabel;
  final int overdueMinutes;
  final String? overdueMedicineName;
  final List<FamilyTraySlotStatus> slots;
  final String updatedAtIso;

  Map<String, dynamic> toMap({required bool shareMedicineNames}) {
    final Map<String, dynamic> map = <String, dynamic>{
      'lastDoseLoggedLabel': lastDoseLoggedLabel,
      'overdueSlotLabel': overdueSlotLabel,
      'overdueTimeLabel': overdueTimeLabel,
      'overdueMinutes': overdueMinutes,
      'slots': slots.map((FamilyTraySlotStatus s) => s.toMap()).toList(),
      'updatedAtIso': updatedAtIso,
    };
    if (shareMedicineNames &&
        overdueMedicineName != null &&
        overdueMedicineName!.trim().isNotEmpty) {
      map['overdueMedicineName'] = overdueMedicineName!.trim();
    }
    return map;
  }

  static PatientTraySyncPayload fromLocal({
    required TodayView view,
    required List<DoseEvent> doses,
    required List<Medicine> medicines,
    required bool shareMedicineNames,
    required DateTime now,
    int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
  }) {
    final Map<int, Medicine> medsById = <int, Medicine>{
      for (final Medicine m in medicines) m.id: m,
    };

    const List<({String key, String label, String fallbackTime})> slotMeta =
        <({String key, String label, String fallbackTime})>[
          (key: 'morn', label: 'Morn', fallbackTime: '8 AM'),
          (key: 'aft', label: 'Aft', fallbackTime: '1:30'),
          (key: 'eve', label: 'Eve', fallbackTime: '8 PM'),
          (key: 'night', label: 'Night', fallbackTime: '9:30'),
        ];

    final List<FamilyTraySlotStatus> builtSlots = <FamilyTraySlotStatus>[];
    for (int i = 0; i < 4 && i < view.slots.length; i++) {
      final SlotVm vm = view.slots[i];
      final FamilySlotState state = vm.isDone
          ? FamilySlotState.done
          : vm.missedCount > 0
          ? FamilySlotState.missed
          : FamilySlotState.pending;
      final String timeStr = vm.nextTime != null
          ? TimeFormatter.formatTime(vm.nextTime!)
          : vm.doses.isNotEmpty
          ? TimeFormatter.formatTime(vm.doses.first.dose.plannedAt)
          : slotMeta[i].fallbackTime;
      builtSlots.add(
        FamilyTraySlotStatus(
          slotKey: slotMeta[i].key,
          label: slotMeta[i].label,
          state: state,
          timeLabel: timeStr,
        ),
      );
    }

    DateTime? latestTakenAt;
    DoseEvent? mostOverdue;
    int maxOverdueMins = 0;
    for (final DoseEvent d in doses) {
      if (d.status == 'taken' && d.takenAt != null) {
        if (latestTakenAt == null || d.takenAt!.isAfter(latestTakenAt)) {
          latestTakenAt = d.takenAt;
        }
      }
      if ((d.status == 'pending' || d.status == 'missed') &&
          d.plannedAt.isBefore(now)) {
        final int mins = now.difference(d.plannedAt).inMinutes;
        if (mins > maxOverdueMins) {
          maxOverdueMins = mins;
          mostOverdue = d;
        }
      }
    }

    String overdueSlot = '';
    String overdueTime = '';
    String? overdueMed;
    if (mostOverdue != null) {
      final int idx = SlotCalculator.slotOf(
        mostOverdue.plannedAt,
        dayStartMinutes: dayStartMinutes,
      );
      overdueSlot = slotMeta[idx].label;
      overdueTime = TimeFormatter.formatTime(mostOverdue.plannedAt);
      if (shareMedicineNames) {
        overdueMed = medsById[mostOverdue.medicineId]?.name;
      }
    }

    final String lastLogged = latestTakenAt != null
        ? 'Last dose logged ${TimeFormatter.formatTime(latestTakenAt)}'
        : 'No doses logged today yet';

    return PatientTraySyncPayload(
      lastDoseLoggedLabel: lastLogged,
      overdueSlotLabel: overdueSlot,
      overdueTimeLabel: overdueTime,
      overdueMinutes: maxOverdueMins,
      overdueMedicineName: shareMedicineNames ? overdueMed : null,
      slots: builtSlots,
      updatedAtIso: now.toUtc().toIso8601String(),
    );
  }
}
