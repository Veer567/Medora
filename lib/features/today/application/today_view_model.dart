import '../../../data/database/app_database.dart';
import '../../../data/repositories/slot_calculator.dart';

/// Display status of a dose on the Today screen. Distinct from the DB status
/// because a `pending` dose past its grace window is shown as missed.
enum DoseDisplayStatus { pending, missed, taken, skipped }

class DoseVm {
  const DoseVm({
    required this.dose,
    required this.medicine,
    required this.status,
    required this.isDue,
    this.lateMinutes,
  });

  final DoseEvent dose;
  final Medicine medicine;
  final DoseDisplayStatus status;

  /// Pending and its planned time has arrived (Snooze is offered).
  final bool isDue;

  /// Minutes late for a taken dose, only when > 15 (else null).
  final int? lateMinutes;

  int get id => dose.id;
}

/// Derived group of doses sharing a person and planned instant (Spec 3.20).
class DoseGroupVm {
  const DoseGroupVm({required this.plannedAt, required this.doses});

  final DateTime plannedAt;
  final List<DoseVm> doses;

  bool get isMulti => doses.length >= 2;

  List<DoseVm> get pendingDoses => doses
      .where((DoseVm d) => d.status == DoseDisplayStatus.pending)
      .toList(growable: false);

  List<DoseVm> get missedDoses => doses
      .where((DoseVm d) => d.status == DoseDisplayStatus.missed)
      .toList(growable: false);

  List<DoseVm> get unresolvedDoses => doses
      .where(
        (DoseVm d) =>
            d.status == DoseDisplayStatus.pending ||
            d.status == DoseDisplayStatus.missed,
      )
      .toList(growable: false);

  /// True when 2+ unresolved doses carry distinct non-empty instructions
  /// (e.g. "With food" vs "Empty stomach") per Spec 3.20.
  bool get hasConflictingInstructions {
    final Set<String> distinct = unresolvedDoses
        .map((DoseVm d) => d.medicine.instructions.trim().toLowerCase())
        .where((String s) => s.isNotEmpty)
        .toSet();
    return distinct.length >= 2;
  }
}

class SlotVm {
  const SlotVm({required this.index, required this.name, required this.doses});

  final int index;
  final String name;
  final List<DoseVm> doses;

  List<DoseVm> get unresolved => doses
      .where(
        (DoseVm d) =>
            d.status == DoseDisplayStatus.pending ||
            d.status == DoseDisplayStatus.missed,
      )
      .toList();

  /// Doses grouped by planned instant (Spec 3.20).
  List<DoseGroupVm> get groups {
    if (doses.isEmpty) {
      return const <DoseGroupVm>[];
    }
    final Map<int, List<DoseVm>> byEpoch = <int, List<DoseVm>>{};
    final List<int> order = <int>[];
    for (final DoseVm d in doses) {
      final int key = d.dose.plannedAt.millisecondsSinceEpoch ~/ 1000;
      if (!byEpoch.containsKey(key)) {
        order.add(key);
        byEpoch[key] = <DoseVm>[];
      }
      byEpoch[key]!.add(d);
    }
    return order
        .map(
          (int k) => DoseGroupVm(
            plannedAt: byEpoch[k]!.first.dose.plannedAt,
            doses: byEpoch[k]!,
          ),
        )
        .toList(growable: false);
  }

  bool get hasDoses => doses.isNotEmpty;

  /// A compartment is "done" when it held doses and none remain unresolved.
  bool get isDone => doses.isNotEmpty && unresolved.isEmpty;

  int get missedCount =>
      doses.where((DoseVm d) => d.status == DoseDisplayStatus.missed).length;

  /// Earliest unresolved planned time (shown on a closed lid), or null.
  DateTime? get nextTime {
    final List<DoseVm> u = unresolved;
    if (u.isEmpty) {
      return null;
    }
    return u.first.dose.plannedAt;
  }
}

class TodayView {
  const TodayView({
    required this.slots,
    required this.currentSlot,
    required this.pillsLeft,
    required this.missedCount,
    required this.hasAnyDoses,
  });

  final List<SlotVm> slots; // always length 4
  final int currentSlot;
  final int pillsLeft; // unresolved (pending + missed) across the day
  final int missedCount;
  final bool hasAnyDoses;

  /// Index of the first compartment with unresolved doses, else the current slot.
  int get firstActiveSlot {
    for (final SlotVm s in slots) {
      if (s.unresolved.isNotEmpty) {
        return s.index;
      }
    }
    return currentSlot;
  }
}

DoseDisplayStatus _displayStatus(DoseEvent d, DateTime now, int graceMinutes) {
  switch (d.status) {
    case 'taken':
      return DoseDisplayStatus.taken;
    case 'skipped':
      return DoseDisplayStatus.skipped;
    case 'missed':
      return DoseDisplayStatus.missed;
    default:
      final DateTime threshold = d.plannedAt.add(
        Duration(minutes: graceMinutes),
      );
      return now.isAfter(threshold)
          ? DoseDisplayStatus.missed
          : DoseDisplayStatus.pending;
  }
}

/// Pure builder: groups a person's doses into the four slots and derives all the
/// display state. Deterministic given [now]; no I/O.
TodayView buildTodayView({
  required List<DoseEvent> doses,
  required List<Medicine> medicines,
  required DateTime now,
  UserSetting? settings,
}) {
  final Map<int, Medicine> medsById = <int, Medicine>{
    for (final Medicine m in medicines) m.id: m,
  };
  final int grace = settings?.graceWindowMinutes ?? 60;
  final int dayStart =
      settings?.dayStartMinutes ?? SlotCalculator.defaultDayStartMinutes;

  final List<List<DoseVm>> buckets = <List<DoseVm>>[
    <DoseVm>[],
    <DoseVm>[],
    <DoseVm>[],
    <DoseVm>[],
  ];

  for (final DoseEvent d in doses) {
    final Medicine? m = medsById[d.medicineId];
    if (m == null || m.status != 'active') {
      continue; // only active medicines appear on the tray
    }
    final int slot = SlotCalculator.slotOf(
      d.plannedAt,
      dayStartMinutes: dayStart,
    );
    final DoseDisplayStatus status = _displayStatus(d, now, grace);
    final bool isDue = d.status == 'pending' && !d.plannedAt.isAfter(now);
    int? late;
    if (d.status == 'taken' && d.takenAt != null) {
      final int diff = d.takenAt!.difference(d.plannedAt).inMinutes;
      if (diff > 15) {
        late = diff;
      }
    }
    buckets[slot].add(
      DoseVm(
        dose: d,
        medicine: m,
        status: status,
        isDue: isDue,
        lateMinutes: late,
      ),
    );
  }

  final List<SlotVm> slotVms = <SlotVm>[];
  for (int i = 0; i < 4; i++) {
    buckets[i].sort((DoseVm a, DoseVm b) {
      final int ma = SlotCalculator.logicalMinutesOf(
        a.dose.plannedAt,
        dayStartMinutes: dayStart,
      );
      final int mb = SlotCalculator.logicalMinutesOf(
        b.dose.plannedAt,
        dayStartMinutes: dayStart,
      );
      final int cmp = ma.compareTo(mb);
      return cmp != 0 ? cmp : a.dose.id.compareTo(b.dose.id);
    });
    slotVms.add(
      SlotVm(index: i, name: SlotCalculator.slotNames[i], doses: buckets[i]),
    );
  }

  final List<DoseVm> all = slotVms
      .expand((SlotVm s) => s.doses)
      .toList(growable: false);
  final int pillsLeft = all
      .where(
        (DoseVm d) =>
            d.status == DoseDisplayStatus.pending ||
            d.status == DoseDisplayStatus.missed,
      )
      .length;
  final int missedCount = all
      .where((DoseVm d) => d.status == DoseDisplayStatus.missed)
      .length;

  return TodayView(
    slots: slotVms,
    currentSlot: SlotCalculator.slotOf(now, dayStartMinutes: dayStart),
    pillsLeft: pillsLeft,
    missedCount: missedCount,
    hasAnyDoses: all.isNotEmpty,
  );
}

// ---------------------------------------------------------------------------
// Amount / unit / greeting helpers (time & date live in TimeFormatter).
// ---------------------------------------------------------------------------

String formatAmount(double amount) {
  final int whole = amount.floor();
  final bool half = (amount - whole - 0.5).abs() < 0.001;
  if (half) {
    return whole == 0 ? '½' : '$whole½';
  }
  if (amount == amount.roundToDouble()) {
    return amount.toInt().toString();
  }
  return amount.toString();
}

String unitLabel(double amount, String unit) {
  if (unit == 'ml') {
    return 'ml';
  }
  if (amount <= 1) {
    return unit;
  }
  if (unit.endsWith('ch') ||
      unit.endsWith('sh') ||
      unit.endsWith('s') ||
      unit.endsWith('x')) {
    return '${unit}es';
  }
  return '${unit}s';
}

String lateLabel(int minutes) {
  if (minutes < 60) {
    return '$minutes min late';
  }
  final int h = minutes ~/ 60;
  final int m = minutes % 60;
  return m == 0 ? '$h h late' : '$h h $m min late';
}

String partOfDayGreeting(
  DateTime now, {
  int dayStartMinutes = SlotCalculator.defaultDayStartMinutes,
}) {
  final int mins = now.hour * 60 + now.minute;
  if (mins < dayStartMinutes) {
    return 'Good evening';
  }
  if (now.hour < 12) {
    return 'Good morning';
  }
  if (now.hour < 17) {
    return 'Good afternoon';
  }
  return 'Good evening';
}
