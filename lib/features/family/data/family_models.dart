/// Pure domain models for Phase 10 optional accounts and family links
/// (MEDIREM_SPEC.md §3.5, §3.16, §3.17).
enum FamilySlotState { done, missed, pending }

class FamilyTraySlotStatus {
  const FamilyTraySlotStatus({
    required this.slotKey,
    required this.label,
    required this.state,
    this.timeLabel = '',
  });

  final String slotKey; // 'morn' | 'aft' | 'eve' | 'night'
  final String label; // 'Morn' | 'Aft' | 'Eve' | 'Night'
  final FamilySlotState state;
  final String timeLabel;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'slotKey': slotKey,
    'label': label,
    'state': state.name,
    'timeLabel': timeLabel,
  };

  factory FamilyTraySlotStatus.fromMap(Map<String, dynamic> map) {
    final String rawState = map['state'] as String? ?? 'pending';
    final FamilySlotState parsedState = switch (rawState) {
      'done' => FamilySlotState.done,
      'missed' => FamilySlotState.missed,
      _ => FamilySlotState.pending,
    };
    return FamilyTraySlotStatus(
      slotKey: map['slotKey'] as String? ?? 'morn',
      label: map['label'] as String? ?? 'Morn',
      state: parsedState,
      timeLabel: map['timeLabel'] as String? ?? '',
    );
  }
}

class AccountSession {
  const AccountSession({
    required this.uid,
    required this.displayName,
    required this.email,
    this.signedInAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final DateTime? signedInAt;
}

class CareLink {
  const CareLink({
    required this.id,
    required this.patientUid,
    required this.caregiverUid,
    required this.patientName,
    required this.caregiverName,
    this.patientPhone = '',
    this.caregiverPhone = '',
    this.shareMedicineNames = false,
    this.lateThresholdMinutes = 15,
    this.status = 'active',
    this.lastDoseLoggedLabel = '',
    this.overdueSlotLabel = '',
    this.overdueTimeLabel = '',
    this.overdueMinutes = 0,
    this.overdueMedicineName,
    this.slots = const <FamilyTraySlotStatus>[],
    this.createdAt,
  });

  final String id;
  final String patientUid;
  final String caregiverUid;
  final String patientName;
  final String caregiverName;
  final String patientPhone;
  final String caregiverPhone;

  /// Default OFF per Spec §3.5: patient decides whether medicine names are shared.
  final bool shareMedicineNames;

  /// Alert threshold in minutes: 10, 15 (default), or 30 (Spec §3.5).
  final int lateThresholdMinutes;

  final String status; // 'active' | 'revoked'
  final String lastDoseLoggedLabel;
  final String overdueSlotLabel;
  final String overdueTimeLabel;
  final int overdueMinutes;
  final String? overdueMedicineName;
  final List<FamilyTraySlotStatus> slots;
  final DateTime? createdAt;

  bool isPatientFor(String uid) => patientUid == uid;
  bool isCaregiverFor(String uid) => caregiverUid == uid;
  bool get isActive => status == 'active';

  bool get hasOverdueAlert =>
      overdueMinutes >= lateThresholdMinutes && overdueTimeLabel.isNotEmpty;

  String get overdueHeadline {
    if (shareMedicineNames &&
        overdueMedicineName != null &&
        overdueMedicineName!.trim().isNotEmpty) {
      return '${overdueMedicineName!.trim()} not logged';
    }
    final String slotWord = overdueSlotLabel.isEmpty
        ? 'A'
        : overdueSlotLabel.toLowerCase() == 'aft'
        ? 'An afternoon'
        : 'A ${overdueSlotLabel.toLowerCase()}';
    return '$slotWord dose isn\'t logged';
  }

  String get overdueDetail =>
      'Due at $overdueTimeLabel, now $overdueMinutes minutes overdue.';

  CareLink copyWith({
    String? patientName,
    String? caregiverName,
    String? patientPhone,
    String? caregiverPhone,
    bool? shareMedicineNames,
    int? lateThresholdMinutes,
    String? status,
    String? lastDoseLoggedLabel,
    String? overdueSlotLabel,
    String? overdueTimeLabel,
    int? overdueMinutes,
    String? overdueMedicineName,
    bool clearOverdueMedicineName = false,
    List<FamilyTraySlotStatus>? slots,
  }) {
    return CareLink(
      id: id,
      patientUid: patientUid,
      caregiverUid: caregiverUid,
      patientName: patientName ?? this.patientName,
      caregiverName: caregiverName ?? this.caregiverName,
      patientPhone: patientPhone ?? this.patientPhone,
      caregiverPhone: caregiverPhone ?? this.caregiverPhone,
      shareMedicineNames: shareMedicineNames ?? this.shareMedicineNames,
      lateThresholdMinutes: lateThresholdMinutes ?? this.lateThresholdMinutes,
      status: status ?? this.status,
      lastDoseLoggedLabel: lastDoseLoggedLabel ?? this.lastDoseLoggedLabel,
      overdueSlotLabel: overdueSlotLabel ?? this.overdueSlotLabel,
      overdueTimeLabel: overdueTimeLabel ?? this.overdueTimeLabel,
      overdueMinutes: overdueMinutes ?? this.overdueMinutes,
      overdueMedicineName: clearOverdueMedicineName
          ? null
          : (overdueMedicineName ?? this.overdueMedicineName),
      slots: slots ?? this.slots,
      createdAt: createdAt,
    );
  }
}

class FamilyInvite {
  const FamilyInvite({
    required this.code,
    required this.creatorUid,
    required this.creatorName,
    required this.shareMedicineNames,
    required this.expiresAt,
    this.creatorPhone = '',
  });

  final String code;
  final String creatorUid;
  final String creatorName;
  final String creatorPhone;
  final bool shareMedicineNames;
  final DateTime expiresAt;
}

class DeleteAccountResult {
  const DeleteAccountResult({
    required this.deleted,
    this.requiresReauth = false,
    this.message,
  });

  final bool deleted;
  final bool requiresReauth;
  final String? message;
}
