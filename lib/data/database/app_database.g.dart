// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PersonsTable extends Persons with TableInfo<$PersonsTable, Person> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 24,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isOwnerMeta = const VerificationMeta(
    'isOwner',
  );
  @override
  late final GeneratedColumn<bool> isOwner = GeneratedColumn<bool>(
    'is_owner',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_owner" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _filledUntilDateMeta = const VerificationMeta(
    'filledUntilDate',
  );
  @override
  late final GeneratedColumn<String> filledUntilDate = GeneratedColumn<String>(
    'filled_until_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weekRefillReminderAtMeta =
      const VerificationMeta('weekRefillReminderAt');
  @override
  late final GeneratedColumn<DateTime> weekRefillReminderAt =
      GeneratedColumn<DateTime>(
        'week_refill_reminder_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _followUpSlotMaskMeta = const VerificationMeta(
    'followUpSlotMask',
  );
  @override
  late final GeneratedColumn<int> followUpSlotMask = GeneratedColumn<int>(
    'follow_up_slot_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    avatar,
    isOwner,
    filledUntilDate,
    weekRefillReminderAt,
    followUpSlotMask,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'persons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Person> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('is_owner')) {
      context.handle(
        _isOwnerMeta,
        isOwner.isAcceptableOrUnknown(data['is_owner']!, _isOwnerMeta),
      );
    }
    if (data.containsKey('filled_until_date')) {
      context.handle(
        _filledUntilDateMeta,
        filledUntilDate.isAcceptableOrUnknown(
          data['filled_until_date']!,
          _filledUntilDateMeta,
        ),
      );
    }
    if (data.containsKey('week_refill_reminder_at')) {
      context.handle(
        _weekRefillReminderAtMeta,
        weekRefillReminderAt.isAcceptableOrUnknown(
          data['week_refill_reminder_at']!,
          _weekRefillReminderAtMeta,
        ),
      );
    }
    if (data.containsKey('follow_up_slot_mask')) {
      context.handle(
        _followUpSlotMaskMeta,
        followUpSlotMask.isAcceptableOrUnknown(
          data['follow_up_slot_mask']!,
          _followUpSlotMaskMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Person map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Person(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      isOwner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_owner'],
      )!,
      filledUntilDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filled_until_date'],
      ),
      weekRefillReminderAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}week_refill_reminder_at'],
      ),
      followUpSlotMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}follow_up_slot_mask'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PersonsTable createAlias(String alias) {
    return $PersonsTable(attachedDatabase, alias);
  }
}

class Person extends DataClass implements Insertable<Person> {
  final int id;
  final String name;
  final String? avatar;
  final bool isOwner;

  /// Phase 6 (Spec 3.2): canonical 'YYYY-MM-DD' logical date through which
  /// this person's weekly tray has been filled, plus the scheduled Saturday
  /// evening reminder instant.
  final String? filledUntilDate;
  final DateTime? weekRefillReminderAt;

  /// Phase 7 (Spec 3.4): bitmask of slots with a +15 min follow-up nudge
  /// turned on (1=Morning, 2=Afternoon, 4=Evening/Night).
  final int followUpSlotMask;
  final DateTime createdAt;
  const Person({
    required this.id,
    required this.name,
    this.avatar,
    required this.isOwner,
    this.filledUntilDate,
    this.weekRefillReminderAt,
    required this.followUpSlotMask,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['is_owner'] = Variable<bool>(isOwner);
    if (!nullToAbsent || filledUntilDate != null) {
      map['filled_until_date'] = Variable<String>(filledUntilDate);
    }
    if (!nullToAbsent || weekRefillReminderAt != null) {
      map['week_refill_reminder_at'] = Variable<DateTime>(weekRefillReminderAt);
    }
    map['follow_up_slot_mask'] = Variable<int>(followUpSlotMask);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PersonsCompanion toCompanion(bool nullToAbsent) {
    return PersonsCompanion(
      id: Value(id),
      name: Value(name),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      isOwner: Value(isOwner),
      filledUntilDate: filledUntilDate == null && nullToAbsent
          ? const Value.absent()
          : Value(filledUntilDate),
      weekRefillReminderAt: weekRefillReminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(weekRefillReminderAt),
      followUpSlotMask: Value(followUpSlotMask),
      createdAt: Value(createdAt),
    );
  }

  factory Person.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Person(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      isOwner: serializer.fromJson<bool>(json['isOwner']),
      filledUntilDate: serializer.fromJson<String?>(json['filledUntilDate']),
      weekRefillReminderAt: serializer.fromJson<DateTime?>(
        json['weekRefillReminderAt'],
      ),
      followUpSlotMask: serializer.fromJson<int>(json['followUpSlotMask']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String?>(avatar),
      'isOwner': serializer.toJson<bool>(isOwner),
      'filledUntilDate': serializer.toJson<String?>(filledUntilDate),
      'weekRefillReminderAt': serializer.toJson<DateTime?>(
        weekRefillReminderAt,
      ),
      'followUpSlotMask': serializer.toJson<int>(followUpSlotMask),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Person copyWith({
    int? id,
    String? name,
    Value<String?> avatar = const Value.absent(),
    bool? isOwner,
    Value<String?> filledUntilDate = const Value.absent(),
    Value<DateTime?> weekRefillReminderAt = const Value.absent(),
    int? followUpSlotMask,
    DateTime? createdAt,
  }) => Person(
    id: id ?? this.id,
    name: name ?? this.name,
    avatar: avatar.present ? avatar.value : this.avatar,
    isOwner: isOwner ?? this.isOwner,
    filledUntilDate: filledUntilDate.present
        ? filledUntilDate.value
        : this.filledUntilDate,
    weekRefillReminderAt: weekRefillReminderAt.present
        ? weekRefillReminderAt.value
        : this.weekRefillReminderAt,
    followUpSlotMask: followUpSlotMask ?? this.followUpSlotMask,
    createdAt: createdAt ?? this.createdAt,
  );
  Person copyWithCompanion(PersonsCompanion data) {
    return Person(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      isOwner: data.isOwner.present ? data.isOwner.value : this.isOwner,
      filledUntilDate: data.filledUntilDate.present
          ? data.filledUntilDate.value
          : this.filledUntilDate,
      weekRefillReminderAt: data.weekRefillReminderAt.present
          ? data.weekRefillReminderAt.value
          : this.weekRefillReminderAt,
      followUpSlotMask: data.followUpSlotMask.present
          ? data.followUpSlotMask.value
          : this.followUpSlotMask,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Person(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('isOwner: $isOwner, ')
          ..write('filledUntilDate: $filledUntilDate, ')
          ..write('weekRefillReminderAt: $weekRefillReminderAt, ')
          ..write('followUpSlotMask: $followUpSlotMask, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    avatar,
    isOwner,
    filledUntilDate,
    weekRefillReminderAt,
    followUpSlotMask,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Person &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.isOwner == this.isOwner &&
          other.filledUntilDate == this.filledUntilDate &&
          other.weekRefillReminderAt == this.weekRefillReminderAt &&
          other.followUpSlotMask == this.followUpSlotMask &&
          other.createdAt == this.createdAt);
}

class PersonsCompanion extends UpdateCompanion<Person> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> avatar;
  final Value<bool> isOwner;
  final Value<String?> filledUntilDate;
  final Value<DateTime?> weekRefillReminderAt;
  final Value<int> followUpSlotMask;
  final Value<DateTime> createdAt;
  const PersonsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.filledUntilDate = const Value.absent(),
    this.weekRefillReminderAt = const Value.absent(),
    this.followUpSlotMask = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PersonsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.avatar = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.filledUntilDate = const Value.absent(),
    this.weekRefillReminderAt = const Value.absent(),
    this.followUpSlotMask = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Person> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<bool>? isOwner,
    Expression<String>? filledUntilDate,
    Expression<DateTime>? weekRefillReminderAt,
    Expression<int>? followUpSlotMask,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (isOwner != null) 'is_owner': isOwner,
      if (filledUntilDate != null) 'filled_until_date': filledUntilDate,
      if (weekRefillReminderAt != null)
        'week_refill_reminder_at': weekRefillReminderAt,
      if (followUpSlotMask != null) 'follow_up_slot_mask': followUpSlotMask,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PersonsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? avatar,
    Value<bool>? isOwner,
    Value<String?>? filledUntilDate,
    Value<DateTime?>? weekRefillReminderAt,
    Value<int>? followUpSlotMask,
    Value<DateTime>? createdAt,
  }) {
    return PersonsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      isOwner: isOwner ?? this.isOwner,
      filledUntilDate: filledUntilDate ?? this.filledUntilDate,
      weekRefillReminderAt: weekRefillReminderAt ?? this.weekRefillReminderAt,
      followUpSlotMask: followUpSlotMask ?? this.followUpSlotMask,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (isOwner.present) {
      map['is_owner'] = Variable<bool>(isOwner.value);
    }
    if (filledUntilDate.present) {
      map['filled_until_date'] = Variable<String>(filledUntilDate.value);
    }
    if (weekRefillReminderAt.present) {
      map['week_refill_reminder_at'] = Variable<DateTime>(
        weekRefillReminderAt.value,
      );
    }
    if (followUpSlotMask.present) {
      map['follow_up_slot_mask'] = Variable<int>(followUpSlotMask.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('isOwner: $isOwner, ')
          ..write('filledUntilDate: $filledUntilDate, ')
          ..write('weekRefillReminderAt: $weekRefillReminderAt, ')
          ..write('followUpSlotMask: $followUpSlotMask, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MedicinesTable extends Medicines
    with TableInfo<$MedicinesTable, Medicine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strengthMeta = const VerificationMeta(
    'strength',
  );
  @override
  late final GeneratedColumn<String> strength = GeneratedColumn<String>(
    'strength',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genericNameMeta = const VerificationMeta(
    'genericName',
  );
  @override
  late final GeneratedColumn<String> genericName = GeneratedColumn<String>(
    'generic_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shapeMeta = const VerificationMeta('shape');
  @override
  late final GeneratedColumn<String> shape = GeneratedColumn<String>(
    'shape',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseAmountMeta = const VerificationMeta(
    'doseAmount',
  );
  @override
  late final GeneratedColumn<double> doseAmount = GeneratedColumn<double>(
    'dose_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tablet'),
  );
  static const VerificationMeta _isAsNeededMeta = const VerificationMeta(
    'isAsNeeded',
  );
  @override
  late final GeneratedColumn<bool> isAsNeeded = GeneratedColumn<bool>(
    'is_as_needed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_as_needed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _minGapHoursMeta = const VerificationMeta(
    'minGapHours',
  );
  @override
  late final GeneratedColumn<int> minGapHours = GeneratedColumn<int>(
    'min_gap_hours',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxDosesPerDayMeta = const VerificationMeta(
    'maxDosesPerDay',
  );
  @override
  late final GeneratedColumn<int> maxDosesPerDay = GeneratedColumn<int>(
    'max_doses_per_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _stockCountMeta = const VerificationMeta(
    'stockCount',
  );
  @override
  late final GeneratedColumn<double> stockCount = GeneratedColumn<double>(
    'stock_count',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('active'),
  );
  static const VerificationMeta _pausedUntilMeta = const VerificationMeta(
    'pausedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> pausedUntil = GeneratedColumn<DateTime>(
    'paused_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousStatusMeta = const VerificationMeta(
    'previousStatus',
  );
  @override
  late final GeneratedColumn<String> previousStatus = GeneratedColumn<String>(
    'previous_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keepHomeTimeMeta = const VerificationMeta(
    'keepHomeTime',
  );
  @override
  late final GeneratedColumn<bool> keepHomeTime = GeneratedColumn<bool>(
    'keep_home_time',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("keep_home_time" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _homeTimeZoneIdMeta = const VerificationMeta(
    'homeTimeZoneId',
  );
  @override
  late final GeneratedColumn<String> homeTimeZoneId = GeneratedColumn<String>(
    'home_time_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refillThresholdDaysMeta =
      const VerificationMeta('refillThresholdDays');
  @override
  late final GeneratedColumn<int> refillThresholdDays = GeneratedColumn<int>(
    'refill_threshold_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastRefillAlertThresholdMeta =
      const VerificationMeta('lastRefillAlertThreshold');
  @override
  late final GeneratedColumn<int> lastRefillAlertThreshold =
      GeneratedColumn<int>(
        'last_refill_alert_threshold',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _zeroStockAlertSentMeta =
      const VerificationMeta('zeroStockAlertSent');
  @override
  late final GeneratedColumn<bool> zeroStockAlertSent = GeneratedColumn<bool>(
    'zero_stock_alert_sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("zero_stock_alert_sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _refillSnoozedUntilMeta =
      const VerificationMeta('refillSnoozedUntil');
  @override
  late final GeneratedColumn<DateTime> refillSnoozedUntil =
      GeneratedColumn<DateTime>(
        'refill_snoozed_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    name,
    strength,
    genericName,
    colorHex,
    shape,
    doseAmount,
    unit,
    isAsNeeded,
    minGapHours,
    maxDosesPerDay,
    instructions,
    stockCount,
    status,
    pausedUntil,
    previousStatus,
    keepHomeTime,
    homeTimeZoneId,
    refillThresholdDays,
    lastRefillAlertThreshold,
    zeroStockAlertSent,
    refillSnoozedUntil,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medicine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('strength')) {
      context.handle(
        _strengthMeta,
        strength.isAcceptableOrUnknown(data['strength']!, _strengthMeta),
      );
    } else if (isInserting) {
      context.missing(_strengthMeta);
    }
    if (data.containsKey('generic_name')) {
      context.handle(
        _genericNameMeta,
        genericName.isAcceptableOrUnknown(
          data['generic_name']!,
          _genericNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_genericNameMeta);
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorHexMeta);
    }
    if (data.containsKey('shape')) {
      context.handle(
        _shapeMeta,
        shape.isAcceptableOrUnknown(data['shape']!, _shapeMeta),
      );
    } else if (isInserting) {
      context.missing(_shapeMeta);
    }
    if (data.containsKey('dose_amount')) {
      context.handle(
        _doseAmountMeta,
        doseAmount.isAcceptableOrUnknown(data['dose_amount']!, _doseAmountMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('is_as_needed')) {
      context.handle(
        _isAsNeededMeta,
        isAsNeeded.isAcceptableOrUnknown(
          data['is_as_needed']!,
          _isAsNeededMeta,
        ),
      );
    }
    if (data.containsKey('min_gap_hours')) {
      context.handle(
        _minGapHoursMeta,
        minGapHours.isAcceptableOrUnknown(
          data['min_gap_hours']!,
          _minGapHoursMeta,
        ),
      );
    }
    if (data.containsKey('max_doses_per_day')) {
      context.handle(
        _maxDosesPerDayMeta,
        maxDosesPerDay.isAcceptableOrUnknown(
          data['max_doses_per_day']!,
          _maxDosesPerDayMeta,
        ),
      );
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('stock_count')) {
      context.handle(
        _stockCountMeta,
        stockCount.isAcceptableOrUnknown(data['stock_count']!, _stockCountMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('paused_until')) {
      context.handle(
        _pausedUntilMeta,
        pausedUntil.isAcceptableOrUnknown(
          data['paused_until']!,
          _pausedUntilMeta,
        ),
      );
    }
    if (data.containsKey('previous_status')) {
      context.handle(
        _previousStatusMeta,
        previousStatus.isAcceptableOrUnknown(
          data['previous_status']!,
          _previousStatusMeta,
        ),
      );
    }
    if (data.containsKey('keep_home_time')) {
      context.handle(
        _keepHomeTimeMeta,
        keepHomeTime.isAcceptableOrUnknown(
          data['keep_home_time']!,
          _keepHomeTimeMeta,
        ),
      );
    }
    if (data.containsKey('home_time_zone_id')) {
      context.handle(
        _homeTimeZoneIdMeta,
        homeTimeZoneId.isAcceptableOrUnknown(
          data['home_time_zone_id']!,
          _homeTimeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('refill_threshold_days')) {
      context.handle(
        _refillThresholdDaysMeta,
        refillThresholdDays.isAcceptableOrUnknown(
          data['refill_threshold_days']!,
          _refillThresholdDaysMeta,
        ),
      );
    }
    if (data.containsKey('last_refill_alert_threshold')) {
      context.handle(
        _lastRefillAlertThresholdMeta,
        lastRefillAlertThreshold.isAcceptableOrUnknown(
          data['last_refill_alert_threshold']!,
          _lastRefillAlertThresholdMeta,
        ),
      );
    }
    if (data.containsKey('zero_stock_alert_sent')) {
      context.handle(
        _zeroStockAlertSentMeta,
        zeroStockAlertSent.isAcceptableOrUnknown(
          data['zero_stock_alert_sent']!,
          _zeroStockAlertSentMeta,
        ),
      );
    }
    if (data.containsKey('refill_snoozed_until')) {
      context.handle(
        _refillSnoozedUntilMeta,
        refillSnoozedUntil.isAcceptableOrUnknown(
          data['refill_snoozed_until']!,
          _refillSnoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medicine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medicine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      strength: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strength'],
      )!,
      genericName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}generic_name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      shape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shape'],
      )!,
      doseAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_amount'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      isAsNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_as_needed'],
      )!,
      minGapHours: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_gap_hours'],
      ),
      maxDosesPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_doses_per_day'],
      ),
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      )!,
      stockCount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stock_count'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      pausedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_until'],
      ),
      previousStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_status'],
      ),
      keepHomeTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}keep_home_time'],
      )!,
      homeTimeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}home_time_zone_id'],
      ),
      refillThresholdDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refill_threshold_days'],
      ),
      lastRefillAlertThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_refill_alert_threshold'],
      ),
      zeroStockAlertSent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}zero_stock_alert_sent'],
      )!,
      refillSnoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}refill_snoozed_until'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MedicinesTable createAlias(String alias) {
    return $MedicinesTable(attachedDatabase, alias);
  }
}

class Medicine extends DataClass implements Insertable<Medicine> {
  final int id;
  final int personId;
  final String name;
  final String strength;
  final String genericName;
  final String colorHex;
  final String shape;
  final double doseAmount;
  final String unit;
  final bool isAsNeeded;
  final int? minGapHours;
  final int? maxDosesPerDay;
  final String instructions;
  final double stockCount;
  final String status;
  final DateTime? pausedUntil;
  final String? previousStatus;

  /// Spec 3.25: keep reminders anchored to [homeTimeZoneId] when travelling.
  final bool keepHomeTime;
  final String? homeTimeZoneId;

  /// Spec 3.23: per-medicine refill threshold override (days for scheduled,
  /// pills for as-needed; null = use UserSettings).
  final int? refillThresholdDays;

  /// Spec 3.23 state machine: lowest threshold already alerted for the current
  /// stock run (re-armed when refilled/raised above threshold).
  final int? lastRefillAlertThreshold;
  final bool zeroStockAlertSent;
  final DateTime? refillSnoozedUntil;
  final DateTime createdAt;
  const Medicine({
    required this.id,
    required this.personId,
    required this.name,
    required this.strength,
    required this.genericName,
    required this.colorHex,
    required this.shape,
    required this.doseAmount,
    required this.unit,
    required this.isAsNeeded,
    this.minGapHours,
    this.maxDosesPerDay,
    required this.instructions,
    required this.stockCount,
    required this.status,
    this.pausedUntil,
    this.previousStatus,
    required this.keepHomeTime,
    this.homeTimeZoneId,
    this.refillThresholdDays,
    this.lastRefillAlertThreshold,
    required this.zeroStockAlertSent,
    this.refillSnoozedUntil,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    map['name'] = Variable<String>(name);
    map['strength'] = Variable<String>(strength);
    map['generic_name'] = Variable<String>(genericName);
    map['color_hex'] = Variable<String>(colorHex);
    map['shape'] = Variable<String>(shape);
    map['dose_amount'] = Variable<double>(doseAmount);
    map['unit'] = Variable<String>(unit);
    map['is_as_needed'] = Variable<bool>(isAsNeeded);
    if (!nullToAbsent || minGapHours != null) {
      map['min_gap_hours'] = Variable<int>(minGapHours);
    }
    if (!nullToAbsent || maxDosesPerDay != null) {
      map['max_doses_per_day'] = Variable<int>(maxDosesPerDay);
    }
    map['instructions'] = Variable<String>(instructions);
    map['stock_count'] = Variable<double>(stockCount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || pausedUntil != null) {
      map['paused_until'] = Variable<DateTime>(pausedUntil);
    }
    if (!nullToAbsent || previousStatus != null) {
      map['previous_status'] = Variable<String>(previousStatus);
    }
    map['keep_home_time'] = Variable<bool>(keepHomeTime);
    if (!nullToAbsent || homeTimeZoneId != null) {
      map['home_time_zone_id'] = Variable<String>(homeTimeZoneId);
    }
    if (!nullToAbsent || refillThresholdDays != null) {
      map['refill_threshold_days'] = Variable<int>(refillThresholdDays);
    }
    if (!nullToAbsent || lastRefillAlertThreshold != null) {
      map['last_refill_alert_threshold'] = Variable<int>(
        lastRefillAlertThreshold,
      );
    }
    map['zero_stock_alert_sent'] = Variable<bool>(zeroStockAlertSent);
    if (!nullToAbsent || refillSnoozedUntil != null) {
      map['refill_snoozed_until'] = Variable<DateTime>(refillSnoozedUntil);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MedicinesCompanion toCompanion(bool nullToAbsent) {
    return MedicinesCompanion(
      id: Value(id),
      personId: Value(personId),
      name: Value(name),
      strength: Value(strength),
      genericName: Value(genericName),
      colorHex: Value(colorHex),
      shape: Value(shape),
      doseAmount: Value(doseAmount),
      unit: Value(unit),
      isAsNeeded: Value(isAsNeeded),
      minGapHours: minGapHours == null && nullToAbsent
          ? const Value.absent()
          : Value(minGapHours),
      maxDosesPerDay: maxDosesPerDay == null && nullToAbsent
          ? const Value.absent()
          : Value(maxDosesPerDay),
      instructions: Value(instructions),
      stockCount: Value(stockCount),
      status: Value(status),
      pausedUntil: pausedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedUntil),
      previousStatus: previousStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(previousStatus),
      keepHomeTime: Value(keepHomeTime),
      homeTimeZoneId: homeTimeZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(homeTimeZoneId),
      refillThresholdDays: refillThresholdDays == null && nullToAbsent
          ? const Value.absent()
          : Value(refillThresholdDays),
      lastRefillAlertThreshold: lastRefillAlertThreshold == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRefillAlertThreshold),
      zeroStockAlertSent: Value(zeroStockAlertSent),
      refillSnoozedUntil: refillSnoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(refillSnoozedUntil),
      createdAt: Value(createdAt),
    );
  }

  factory Medicine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medicine(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['personId']),
      name: serializer.fromJson<String>(json['name']),
      strength: serializer.fromJson<String>(json['strength']),
      genericName: serializer.fromJson<String>(json['genericName']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      shape: serializer.fromJson<String>(json['shape']),
      doseAmount: serializer.fromJson<double>(json['doseAmount']),
      unit: serializer.fromJson<String>(json['unit']),
      isAsNeeded: serializer.fromJson<bool>(json['isAsNeeded']),
      minGapHours: serializer.fromJson<int?>(json['minGapHours']),
      maxDosesPerDay: serializer.fromJson<int?>(json['maxDosesPerDay']),
      instructions: serializer.fromJson<String>(json['instructions']),
      stockCount: serializer.fromJson<double>(json['stockCount']),
      status: serializer.fromJson<String>(json['status']),
      pausedUntil: serializer.fromJson<DateTime?>(json['pausedUntil']),
      previousStatus: serializer.fromJson<String?>(json['previousStatus']),
      keepHomeTime: serializer.fromJson<bool>(json['keepHomeTime']),
      homeTimeZoneId: serializer.fromJson<String?>(json['homeTimeZoneId']),
      refillThresholdDays: serializer.fromJson<int?>(
        json['refillThresholdDays'],
      ),
      lastRefillAlertThreshold: serializer.fromJson<int?>(
        json['lastRefillAlertThreshold'],
      ),
      zeroStockAlertSent: serializer.fromJson<bool>(json['zeroStockAlertSent']),
      refillSnoozedUntil: serializer.fromJson<DateTime?>(
        json['refillSnoozedUntil'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personId': serializer.toJson<int>(personId),
      'name': serializer.toJson<String>(name),
      'strength': serializer.toJson<String>(strength),
      'genericName': serializer.toJson<String>(genericName),
      'colorHex': serializer.toJson<String>(colorHex),
      'shape': serializer.toJson<String>(shape),
      'doseAmount': serializer.toJson<double>(doseAmount),
      'unit': serializer.toJson<String>(unit),
      'isAsNeeded': serializer.toJson<bool>(isAsNeeded),
      'minGapHours': serializer.toJson<int?>(minGapHours),
      'maxDosesPerDay': serializer.toJson<int?>(maxDosesPerDay),
      'instructions': serializer.toJson<String>(instructions),
      'stockCount': serializer.toJson<double>(stockCount),
      'status': serializer.toJson<String>(status),
      'pausedUntil': serializer.toJson<DateTime?>(pausedUntil),
      'previousStatus': serializer.toJson<String?>(previousStatus),
      'keepHomeTime': serializer.toJson<bool>(keepHomeTime),
      'homeTimeZoneId': serializer.toJson<String?>(homeTimeZoneId),
      'refillThresholdDays': serializer.toJson<int?>(refillThresholdDays),
      'lastRefillAlertThreshold': serializer.toJson<int?>(
        lastRefillAlertThreshold,
      ),
      'zeroStockAlertSent': serializer.toJson<bool>(zeroStockAlertSent),
      'refillSnoozedUntil': serializer.toJson<DateTime?>(refillSnoozedUntil),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Medicine copyWith({
    int? id,
    int? personId,
    String? name,
    String? strength,
    String? genericName,
    String? colorHex,
    String? shape,
    double? doseAmount,
    String? unit,
    bool? isAsNeeded,
    Value<int?> minGapHours = const Value.absent(),
    Value<int?> maxDosesPerDay = const Value.absent(),
    String? instructions,
    double? stockCount,
    String? status,
    Value<DateTime?> pausedUntil = const Value.absent(),
    Value<String?> previousStatus = const Value.absent(),
    bool? keepHomeTime,
    Value<String?> homeTimeZoneId = const Value.absent(),
    Value<int?> refillThresholdDays = const Value.absent(),
    Value<int?> lastRefillAlertThreshold = const Value.absent(),
    bool? zeroStockAlertSent,
    Value<DateTime?> refillSnoozedUntil = const Value.absent(),
    DateTime? createdAt,
  }) => Medicine(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    name: name ?? this.name,
    strength: strength ?? this.strength,
    genericName: genericName ?? this.genericName,
    colorHex: colorHex ?? this.colorHex,
    shape: shape ?? this.shape,
    doseAmount: doseAmount ?? this.doseAmount,
    unit: unit ?? this.unit,
    isAsNeeded: isAsNeeded ?? this.isAsNeeded,
    minGapHours: minGapHours.present ? minGapHours.value : this.minGapHours,
    maxDosesPerDay: maxDosesPerDay.present
        ? maxDosesPerDay.value
        : this.maxDosesPerDay,
    instructions: instructions ?? this.instructions,
    stockCount: stockCount ?? this.stockCount,
    status: status ?? this.status,
    pausedUntil: pausedUntil.present ? pausedUntil.value : this.pausedUntil,
    previousStatus: previousStatus.present
        ? previousStatus.value
        : this.previousStatus,
    keepHomeTime: keepHomeTime ?? this.keepHomeTime,
    homeTimeZoneId: homeTimeZoneId.present
        ? homeTimeZoneId.value
        : this.homeTimeZoneId,
    refillThresholdDays: refillThresholdDays.present
        ? refillThresholdDays.value
        : this.refillThresholdDays,
    lastRefillAlertThreshold: lastRefillAlertThreshold.present
        ? lastRefillAlertThreshold.value
        : this.lastRefillAlertThreshold,
    zeroStockAlertSent: zeroStockAlertSent ?? this.zeroStockAlertSent,
    refillSnoozedUntil: refillSnoozedUntil.present
        ? refillSnoozedUntil.value
        : this.refillSnoozedUntil,
    createdAt: createdAt ?? this.createdAt,
  );
  Medicine copyWithCompanion(MedicinesCompanion data) {
    return Medicine(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      name: data.name.present ? data.name.value : this.name,
      strength: data.strength.present ? data.strength.value : this.strength,
      genericName: data.genericName.present
          ? data.genericName.value
          : this.genericName,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      shape: data.shape.present ? data.shape.value : this.shape,
      doseAmount: data.doseAmount.present
          ? data.doseAmount.value
          : this.doseAmount,
      unit: data.unit.present ? data.unit.value : this.unit,
      isAsNeeded: data.isAsNeeded.present
          ? data.isAsNeeded.value
          : this.isAsNeeded,
      minGapHours: data.minGapHours.present
          ? data.minGapHours.value
          : this.minGapHours,
      maxDosesPerDay: data.maxDosesPerDay.present
          ? data.maxDosesPerDay.value
          : this.maxDosesPerDay,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      stockCount: data.stockCount.present
          ? data.stockCount.value
          : this.stockCount,
      status: data.status.present ? data.status.value : this.status,
      pausedUntil: data.pausedUntil.present
          ? data.pausedUntil.value
          : this.pausedUntil,
      previousStatus: data.previousStatus.present
          ? data.previousStatus.value
          : this.previousStatus,
      keepHomeTime: data.keepHomeTime.present
          ? data.keepHomeTime.value
          : this.keepHomeTime,
      homeTimeZoneId: data.homeTimeZoneId.present
          ? data.homeTimeZoneId.value
          : this.homeTimeZoneId,
      refillThresholdDays: data.refillThresholdDays.present
          ? data.refillThresholdDays.value
          : this.refillThresholdDays,
      lastRefillAlertThreshold: data.lastRefillAlertThreshold.present
          ? data.lastRefillAlertThreshold.value
          : this.lastRefillAlertThreshold,
      zeroStockAlertSent: data.zeroStockAlertSent.present
          ? data.zeroStockAlertSent.value
          : this.zeroStockAlertSent,
      refillSnoozedUntil: data.refillSnoozedUntil.present
          ? data.refillSnoozedUntil.value
          : this.refillSnoozedUntil,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medicine(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('strength: $strength, ')
          ..write('genericName: $genericName, ')
          ..write('colorHex: $colorHex, ')
          ..write('shape: $shape, ')
          ..write('doseAmount: $doseAmount, ')
          ..write('unit: $unit, ')
          ..write('isAsNeeded: $isAsNeeded, ')
          ..write('minGapHours: $minGapHours, ')
          ..write('maxDosesPerDay: $maxDosesPerDay, ')
          ..write('instructions: $instructions, ')
          ..write('stockCount: $stockCount, ')
          ..write('status: $status, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('keepHomeTime: $keepHomeTime, ')
          ..write('homeTimeZoneId: $homeTimeZoneId, ')
          ..write('refillThresholdDays: $refillThresholdDays, ')
          ..write('lastRefillAlertThreshold: $lastRefillAlertThreshold, ')
          ..write('zeroStockAlertSent: $zeroStockAlertSent, ')
          ..write('refillSnoozedUntil: $refillSnoozedUntil, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    personId,
    name,
    strength,
    genericName,
    colorHex,
    shape,
    doseAmount,
    unit,
    isAsNeeded,
    minGapHours,
    maxDosesPerDay,
    instructions,
    stockCount,
    status,
    pausedUntil,
    previousStatus,
    keepHomeTime,
    homeTimeZoneId,
    refillThresholdDays,
    lastRefillAlertThreshold,
    zeroStockAlertSent,
    refillSnoozedUntil,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medicine &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.name == this.name &&
          other.strength == this.strength &&
          other.genericName == this.genericName &&
          other.colorHex == this.colorHex &&
          other.shape == this.shape &&
          other.doseAmount == this.doseAmount &&
          other.unit == this.unit &&
          other.isAsNeeded == this.isAsNeeded &&
          other.minGapHours == this.minGapHours &&
          other.maxDosesPerDay == this.maxDosesPerDay &&
          other.instructions == this.instructions &&
          other.stockCount == this.stockCount &&
          other.status == this.status &&
          other.pausedUntil == this.pausedUntil &&
          other.previousStatus == this.previousStatus &&
          other.keepHomeTime == this.keepHomeTime &&
          other.homeTimeZoneId == this.homeTimeZoneId &&
          other.refillThresholdDays == this.refillThresholdDays &&
          other.lastRefillAlertThreshold == this.lastRefillAlertThreshold &&
          other.zeroStockAlertSent == this.zeroStockAlertSent &&
          other.refillSnoozedUntil == this.refillSnoozedUntil &&
          other.createdAt == this.createdAt);
}

class MedicinesCompanion extends UpdateCompanion<Medicine> {
  final Value<int> id;
  final Value<int> personId;
  final Value<String> name;
  final Value<String> strength;
  final Value<String> genericName;
  final Value<String> colorHex;
  final Value<String> shape;
  final Value<double> doseAmount;
  final Value<String> unit;
  final Value<bool> isAsNeeded;
  final Value<int?> minGapHours;
  final Value<int?> maxDosesPerDay;
  final Value<String> instructions;
  final Value<double> stockCount;
  final Value<String> status;
  final Value<DateTime?> pausedUntil;
  final Value<String?> previousStatus;
  final Value<bool> keepHomeTime;
  final Value<String?> homeTimeZoneId;
  final Value<int?> refillThresholdDays;
  final Value<int?> lastRefillAlertThreshold;
  final Value<bool> zeroStockAlertSent;
  final Value<DateTime?> refillSnoozedUntil;
  final Value<DateTime> createdAt;
  const MedicinesCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.name = const Value.absent(),
    this.strength = const Value.absent(),
    this.genericName = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.shape = const Value.absent(),
    this.doseAmount = const Value.absent(),
    this.unit = const Value.absent(),
    this.isAsNeeded = const Value.absent(),
    this.minGapHours = const Value.absent(),
    this.maxDosesPerDay = const Value.absent(),
    this.instructions = const Value.absent(),
    this.stockCount = const Value.absent(),
    this.status = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.previousStatus = const Value.absent(),
    this.keepHomeTime = const Value.absent(),
    this.homeTimeZoneId = const Value.absent(),
    this.refillThresholdDays = const Value.absent(),
    this.lastRefillAlertThreshold = const Value.absent(),
    this.zeroStockAlertSent = const Value.absent(),
    this.refillSnoozedUntil = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MedicinesCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    required String name,
    required String strength,
    required String genericName,
    required String colorHex,
    required String shape,
    this.doseAmount = const Value.absent(),
    this.unit = const Value.absent(),
    this.isAsNeeded = const Value.absent(),
    this.minGapHours = const Value.absent(),
    this.maxDosesPerDay = const Value.absent(),
    this.instructions = const Value.absent(),
    this.stockCount = const Value.absent(),
    this.status = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.previousStatus = const Value.absent(),
    this.keepHomeTime = const Value.absent(),
    this.homeTimeZoneId = const Value.absent(),
    this.refillThresholdDays = const Value.absent(),
    this.lastRefillAlertThreshold = const Value.absent(),
    this.zeroStockAlertSent = const Value.absent(),
    this.refillSnoozedUntil = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : personId = Value(personId),
       name = Value(name),
       strength = Value(strength),
       genericName = Value(genericName),
       colorHex = Value(colorHex),
       shape = Value(shape);
  static Insertable<Medicine> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<String>? name,
    Expression<String>? strength,
    Expression<String>? genericName,
    Expression<String>? colorHex,
    Expression<String>? shape,
    Expression<double>? doseAmount,
    Expression<String>? unit,
    Expression<bool>? isAsNeeded,
    Expression<int>? minGapHours,
    Expression<int>? maxDosesPerDay,
    Expression<String>? instructions,
    Expression<double>? stockCount,
    Expression<String>? status,
    Expression<DateTime>? pausedUntil,
    Expression<String>? previousStatus,
    Expression<bool>? keepHomeTime,
    Expression<String>? homeTimeZoneId,
    Expression<int>? refillThresholdDays,
    Expression<int>? lastRefillAlertThreshold,
    Expression<bool>? zeroStockAlertSent,
    Expression<DateTime>? refillSnoozedUntil,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (name != null) 'name': name,
      if (strength != null) 'strength': strength,
      if (genericName != null) 'generic_name': genericName,
      if (colorHex != null) 'color_hex': colorHex,
      if (shape != null) 'shape': shape,
      if (doseAmount != null) 'dose_amount': doseAmount,
      if (unit != null) 'unit': unit,
      if (isAsNeeded != null) 'is_as_needed': isAsNeeded,
      if (minGapHours != null) 'min_gap_hours': minGapHours,
      if (maxDosesPerDay != null) 'max_doses_per_day': maxDosesPerDay,
      if (instructions != null) 'instructions': instructions,
      if (stockCount != null) 'stock_count': stockCount,
      if (status != null) 'status': status,
      if (pausedUntil != null) 'paused_until': pausedUntil,
      if (previousStatus != null) 'previous_status': previousStatus,
      if (keepHomeTime != null) 'keep_home_time': keepHomeTime,
      if (homeTimeZoneId != null) 'home_time_zone_id': homeTimeZoneId,
      if (refillThresholdDays != null)
        'refill_threshold_days': refillThresholdDays,
      if (lastRefillAlertThreshold != null)
        'last_refill_alert_threshold': lastRefillAlertThreshold,
      if (zeroStockAlertSent != null)
        'zero_stock_alert_sent': zeroStockAlertSent,
      if (refillSnoozedUntil != null)
        'refill_snoozed_until': refillSnoozedUntil,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MedicinesCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<String>? name,
    Value<String>? strength,
    Value<String>? genericName,
    Value<String>? colorHex,
    Value<String>? shape,
    Value<double>? doseAmount,
    Value<String>? unit,
    Value<bool>? isAsNeeded,
    Value<int?>? minGapHours,
    Value<int?>? maxDosesPerDay,
    Value<String>? instructions,
    Value<double>? stockCount,
    Value<String>? status,
    Value<DateTime?>? pausedUntil,
    Value<String?>? previousStatus,
    Value<bool>? keepHomeTime,
    Value<String?>? homeTimeZoneId,
    Value<int?>? refillThresholdDays,
    Value<int?>? lastRefillAlertThreshold,
    Value<bool>? zeroStockAlertSent,
    Value<DateTime?>? refillSnoozedUntil,
    Value<DateTime>? createdAt,
  }) {
    return MedicinesCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      name: name ?? this.name,
      strength: strength ?? this.strength,
      genericName: genericName ?? this.genericName,
      colorHex: colorHex ?? this.colorHex,
      shape: shape ?? this.shape,
      doseAmount: doseAmount ?? this.doseAmount,
      unit: unit ?? this.unit,
      isAsNeeded: isAsNeeded ?? this.isAsNeeded,
      minGapHours: minGapHours ?? this.minGapHours,
      maxDosesPerDay: maxDosesPerDay ?? this.maxDosesPerDay,
      instructions: instructions ?? this.instructions,
      stockCount: stockCount ?? this.stockCount,
      status: status ?? this.status,
      pausedUntil: pausedUntil ?? this.pausedUntil,
      previousStatus: previousStatus ?? this.previousStatus,
      keepHomeTime: keepHomeTime ?? this.keepHomeTime,
      homeTimeZoneId: homeTimeZoneId ?? this.homeTimeZoneId,
      refillThresholdDays: refillThresholdDays ?? this.refillThresholdDays,
      lastRefillAlertThreshold:
          lastRefillAlertThreshold ?? this.lastRefillAlertThreshold,
      zeroStockAlertSent: zeroStockAlertSent ?? this.zeroStockAlertSent,
      refillSnoozedUntil: refillSnoozedUntil ?? this.refillSnoozedUntil,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (strength.present) {
      map['strength'] = Variable<String>(strength.value);
    }
    if (genericName.present) {
      map['generic_name'] = Variable<String>(genericName.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (shape.present) {
      map['shape'] = Variable<String>(shape.value);
    }
    if (doseAmount.present) {
      map['dose_amount'] = Variable<double>(doseAmount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (isAsNeeded.present) {
      map['is_as_needed'] = Variable<bool>(isAsNeeded.value);
    }
    if (minGapHours.present) {
      map['min_gap_hours'] = Variable<int>(minGapHours.value);
    }
    if (maxDosesPerDay.present) {
      map['max_doses_per_day'] = Variable<int>(maxDosesPerDay.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (stockCount.present) {
      map['stock_count'] = Variable<double>(stockCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pausedUntil.present) {
      map['paused_until'] = Variable<DateTime>(pausedUntil.value);
    }
    if (previousStatus.present) {
      map['previous_status'] = Variable<String>(previousStatus.value);
    }
    if (keepHomeTime.present) {
      map['keep_home_time'] = Variable<bool>(keepHomeTime.value);
    }
    if (homeTimeZoneId.present) {
      map['home_time_zone_id'] = Variable<String>(homeTimeZoneId.value);
    }
    if (refillThresholdDays.present) {
      map['refill_threshold_days'] = Variable<int>(refillThresholdDays.value);
    }
    if (lastRefillAlertThreshold.present) {
      map['last_refill_alert_threshold'] = Variable<int>(
        lastRefillAlertThreshold.value,
      );
    }
    if (zeroStockAlertSent.present) {
      map['zero_stock_alert_sent'] = Variable<bool>(zeroStockAlertSent.value);
    }
    if (refillSnoozedUntil.present) {
      map['refill_snoozed_until'] = Variable<DateTime>(
        refillSnoozedUntil.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicinesCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('name: $name, ')
          ..write('strength: $strength, ')
          ..write('genericName: $genericName, ')
          ..write('colorHex: $colorHex, ')
          ..write('shape: $shape, ')
          ..write('doseAmount: $doseAmount, ')
          ..write('unit: $unit, ')
          ..write('isAsNeeded: $isAsNeeded, ')
          ..write('minGapHours: $minGapHours, ')
          ..write('maxDosesPerDay: $maxDosesPerDay, ')
          ..write('instructions: $instructions, ')
          ..write('stockCount: $stockCount, ')
          ..write('status: $status, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('keepHomeTime: $keepHomeTime, ')
          ..write('homeTimeZoneId: $homeTimeZoneId, ')
          ..write('refillThresholdDays: $refillThresholdDays, ')
          ..write('lastRefillAlertThreshold: $lastRefillAlertThreshold, ')
          ..write('zeroStockAlertSent: $zeroStockAlertSent, ')
          ..write('refillSnoozedUntil: $refillSnoozedUntil, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SchedulesTable extends Schedules
    with TableInfo<$SchedulesTable, Schedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SchedulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id)',
    ),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<int> medicineId = GeneratedColumn<int>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id)',
    ),
  );
  static const VerificationMeta _timesMeta = const VerificationMeta('times');
  @override
  late final GeneratedColumn<String> times = GeneratedColumn<String>(
    'times',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  @override
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('UTC'),
  );
  static const VerificationMeta _ruleTypeMeta = const VerificationMeta(
    'ruleType',
  );
  @override
  late final GeneratedColumn<String> ruleType = GeneratedColumn<String>(
    'rule_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('daily'),
  );
  static const VerificationMeta _weekdaysMaskMeta = const VerificationMeta(
    'weekdaysMask',
  );
  @override
  late final GeneratedColumn<int> weekdaysMask = GeneratedColumn<int>(
    'weekdays_mask',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _everyNMeta = const VerificationMeta('everyN');
  @override
  late final GeneratedColumn<int> everyN = GeneratedColumn<int>(
    'every_n',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _courseDaysMeta = const VerificationMeta(
    'courseDays',
  );
  @override
  late final GeneratedColumn<int> courseDays = GeneratedColumn<int>(
    'course_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    medicineId,
    times,
    timeZoneId,
    ruleType,
    weekdaysMask,
    everyN,
    courseDays,
    startDate,
    endDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<Schedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('times')) {
      context.handle(
        _timesMeta,
        times.isAcceptableOrUnknown(data['times']!, _timesMeta),
      );
    } else if (isInserting) {
      context.missing(_timesMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('rule_type')) {
      context.handle(
        _ruleTypeMeta,
        ruleType.isAcceptableOrUnknown(data['rule_type']!, _ruleTypeMeta),
      );
    }
    if (data.containsKey('weekdays_mask')) {
      context.handle(
        _weekdaysMaskMeta,
        weekdaysMask.isAcceptableOrUnknown(
          data['weekdays_mask']!,
          _weekdaysMaskMeta,
        ),
      );
    }
    if (data.containsKey('every_n')) {
      context.handle(
        _everyNMeta,
        everyN.isAcceptableOrUnknown(data['every_n']!, _everyNMeta),
      );
    }
    if (data.containsKey('course_days')) {
      context.handle(
        _courseDaysMeta,
        courseDays.isAcceptableOrUnknown(data['course_days']!, _courseDaysMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Schedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Schedule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medicine_id'],
      )!,
      times: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}times'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      ruleType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_type'],
      )!,
      weekdaysMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays_mask'],
      ),
      everyN: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_n'],
      ),
      courseDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}course_days'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
    );
  }

  @override
  $SchedulesTable createAlias(String alias) {
    return $SchedulesTable(attachedDatabase, alias);
  }
}

class Schedule extends DataClass implements Insertable<Schedule> {
  final int id;
  final int personId;
  final int medicineId;
  final String times;
  final String timeZoneId;
  final String ruleType;
  final int? weekdaysMask;
  final int? everyN;
  final int? courseDays;
  final DateTime startDate;
  final DateTime? endDate;
  const Schedule({
    required this.id,
    required this.personId,
    required this.medicineId,
    required this.times,
    required this.timeZoneId,
    required this.ruleType,
    this.weekdaysMask,
    this.everyN,
    this.courseDays,
    required this.startDate,
    this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    map['medicine_id'] = Variable<int>(medicineId);
    map['times'] = Variable<String>(times);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['rule_type'] = Variable<String>(ruleType);
    if (!nullToAbsent || weekdaysMask != null) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask);
    }
    if (!nullToAbsent || everyN != null) {
      map['every_n'] = Variable<int>(everyN);
    }
    if (!nullToAbsent || courseDays != null) {
      map['course_days'] = Variable<int>(courseDays);
    }
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    return map;
  }

  SchedulesCompanion toCompanion(bool nullToAbsent) {
    return SchedulesCompanion(
      id: Value(id),
      personId: Value(personId),
      medicineId: Value(medicineId),
      times: Value(times),
      timeZoneId: Value(timeZoneId),
      ruleType: Value(ruleType),
      weekdaysMask: weekdaysMask == null && nullToAbsent
          ? const Value.absent()
          : Value(weekdaysMask),
      everyN: everyN == null && nullToAbsent
          ? const Value.absent()
          : Value(everyN),
      courseDays: courseDays == null && nullToAbsent
          ? const Value.absent()
          : Value(courseDays),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
    );
  }

  factory Schedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Schedule(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['personId']),
      medicineId: serializer.fromJson<int>(json['medicineId']),
      times: serializer.fromJson<String>(json['times']),
      timeZoneId: serializer.fromJson<String>(json['timeZoneId']),
      ruleType: serializer.fromJson<String>(json['ruleType']),
      weekdaysMask: serializer.fromJson<int?>(json['weekdaysMask']),
      everyN: serializer.fromJson<int?>(json['everyN']),
      courseDays: serializer.fromJson<int?>(json['courseDays']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personId': serializer.toJson<int>(personId),
      'medicineId': serializer.toJson<int>(medicineId),
      'times': serializer.toJson<String>(times),
      'timeZoneId': serializer.toJson<String>(timeZoneId),
      'ruleType': serializer.toJson<String>(ruleType),
      'weekdaysMask': serializer.toJson<int?>(weekdaysMask),
      'everyN': serializer.toJson<int?>(everyN),
      'courseDays': serializer.toJson<int?>(courseDays),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
    };
  }

  Schedule copyWith({
    int? id,
    int? personId,
    int? medicineId,
    String? times,
    String? timeZoneId,
    String? ruleType,
    Value<int?> weekdaysMask = const Value.absent(),
    Value<int?> everyN = const Value.absent(),
    Value<int?> courseDays = const Value.absent(),
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
  }) => Schedule(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    medicineId: medicineId ?? this.medicineId,
    times: times ?? this.times,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    ruleType: ruleType ?? this.ruleType,
    weekdaysMask: weekdaysMask.present ? weekdaysMask.value : this.weekdaysMask,
    everyN: everyN.present ? everyN.value : this.everyN,
    courseDays: courseDays.present ? courseDays.value : this.courseDays,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
  );
  Schedule copyWithCompanion(SchedulesCompanion data) {
    return Schedule(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      times: data.times.present ? data.times.value : this.times,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      ruleType: data.ruleType.present ? data.ruleType.value : this.ruleType,
      weekdaysMask: data.weekdaysMask.present
          ? data.weekdaysMask.value
          : this.weekdaysMask,
      everyN: data.everyN.present ? data.everyN.value : this.everyN,
      courseDays: data.courseDays.present
          ? data.courseDays.value
          : this.courseDays,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Schedule(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('medicineId: $medicineId, ')
          ..write('times: $times, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('ruleType: $ruleType, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('everyN: $everyN, ')
          ..write('courseDays: $courseDays, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    personId,
    medicineId,
    times,
    timeZoneId,
    ruleType,
    weekdaysMask,
    everyN,
    courseDays,
    startDate,
    endDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Schedule &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.medicineId == this.medicineId &&
          other.times == this.times &&
          other.timeZoneId == this.timeZoneId &&
          other.ruleType == this.ruleType &&
          other.weekdaysMask == this.weekdaysMask &&
          other.everyN == this.everyN &&
          other.courseDays == this.courseDays &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class SchedulesCompanion extends UpdateCompanion<Schedule> {
  final Value<int> id;
  final Value<int> personId;
  final Value<int> medicineId;
  final Value<String> times;
  final Value<String> timeZoneId;
  final Value<String> ruleType;
  final Value<int?> weekdaysMask;
  final Value<int?> everyN;
  final Value<int?> courseDays;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  const SchedulesCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.times = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.ruleType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.everyN = const Value.absent(),
    this.courseDays = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
  });
  SchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    required int medicineId,
    required String times,
    this.timeZoneId = const Value.absent(),
    this.ruleType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.everyN = const Value.absent(),
    this.courseDays = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
  }) : personId = Value(personId),
       medicineId = Value(medicineId),
       times = Value(times),
       startDate = Value(startDate);
  static Insertable<Schedule> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<int>? medicineId,
    Expression<String>? times,
    Expression<String>? timeZoneId,
    Expression<String>? ruleType,
    Expression<int>? weekdaysMask,
    Expression<int>? everyN,
    Expression<int>? courseDays,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (times != null) 'times': times,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (ruleType != null) 'rule_type': ruleType,
      if (weekdaysMask != null) 'weekdays_mask': weekdaysMask,
      if (everyN != null) 'every_n': everyN,
      if (courseDays != null) 'course_days': courseDays,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
    });
  }

  SchedulesCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<int>? medicineId,
    Value<String>? times,
    Value<String>? timeZoneId,
    Value<String>? ruleType,
    Value<int?>? weekdaysMask,
    Value<int?>? everyN,
    Value<int?>? courseDays,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
  }) {
    return SchedulesCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      medicineId: medicineId ?? this.medicineId,
      times: times ?? this.times,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      ruleType: ruleType ?? this.ruleType,
      weekdaysMask: weekdaysMask ?? this.weekdaysMask,
      everyN: everyN ?? this.everyN,
      courseDays: courseDays ?? this.courseDays,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<int>(medicineId.value);
    }
    if (times.present) {
      map['times'] = Variable<String>(times.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (ruleType.present) {
      map['rule_type'] = Variable<String>(ruleType.value);
    }
    if (weekdaysMask.present) {
      map['weekdays_mask'] = Variable<int>(weekdaysMask.value);
    }
    if (everyN.present) {
      map['every_n'] = Variable<int>(everyN.value);
    }
    if (courseDays.present) {
      map['course_days'] = Variable<int>(courseDays.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SchedulesCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('medicineId: $medicineId, ')
          ..write('times: $times, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('ruleType: $ruleType, ')
          ..write('weekdaysMask: $weekdaysMask, ')
          ..write('everyN: $everyN, ')
          ..write('courseDays: $courseDays, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }
}

class $DoseEventsTable extends DoseEvents
    with TableInfo<$DoseEventsTable, DoseEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoseEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id)',
    ),
  );
  static const VerificationMeta _scheduleIdMeta = const VerificationMeta(
    'scheduleId',
  );
  @override
  late final GeneratedColumn<int> scheduleId = GeneratedColumn<int>(
    'schedule_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES schedules (id)',
    ),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<int> medicineId = GeneratedColumn<int>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id)',
    ),
  );
  static const VerificationMeta _plannedAtMeta = const VerificationMeta(
    'plannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> plannedAt = GeneratedColumn<DateTime>(
    'planned_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneIdMeta = const VerificationMeta(
    'timeZoneId',
  );
  @override
  late final GeneratedColumn<String> timeZoneId = GeneratedColumn<String>(
    'time_zone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('UTC'),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<DateTime> takenAt = GeneratedColumn<DateTime>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snoozedUntilMeta = const VerificationMeta(
    'snoozedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> snoozedUntil = GeneratedColumn<DateTime>(
    'snoozed_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isEditedMeta = const VerificationMeta(
    'isEdited',
  );
  @override
  late final GeneratedColumn<bool> isEdited = GeneratedColumn<bool>(
    'is_edited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_edited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    scheduleId,
    medicineId,
    plannedAt,
    logicalDate,
    timeZoneId,
    amount,
    status,
    takenAt,
    recordedAt,
    snoozedUntil,
    isEdited,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dose_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoseEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('schedule_id')) {
      context.handle(
        _scheduleIdMeta,
        scheduleId.isAcceptableOrUnknown(data['schedule_id']!, _scheduleIdMeta),
      );
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('planned_at')) {
      context.handle(
        _plannedAtMeta,
        plannedAt.isAcceptableOrUnknown(data['planned_at']!, _plannedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedAtMeta);
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('time_zone_id')) {
      context.handle(
        _timeZoneIdMeta,
        timeZoneId.isAcceptableOrUnknown(
          data['time_zone_id']!,
          _timeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    }
    if (data.containsKey('snoozed_until')) {
      context.handle(
        _snoozedUntilMeta,
        snoozedUntil.isAcceptableOrUnknown(
          data['snoozed_until']!,
          _snoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('is_edited')) {
      context.handle(
        _isEditedMeta,
        isEdited.isAcceptableOrUnknown(data['is_edited']!, _isEditedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoseEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoseEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      scheduleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_id'],
      ),
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medicine_id'],
      )!,
      plannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}planned_at'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      timeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}taken_at'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      ),
      snoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}snoozed_until'],
      ),
      isEdited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_edited'],
      )!,
    );
  }

  @override
  $DoseEventsTable createAlias(String alias) {
    return $DoseEventsTable(attachedDatabase, alias);
  }
}

class DoseEvent extends DataClass implements Insertable<DoseEvent> {
  final int id;
  final int personId;
  final int? scheduleId;
  final int medicineId;
  final DateTime plannedAt;

  /// Logical day key `'YYYY-MM-DD'` per Spec 3.21 (post-midnight Night doses
  /// belong to the logical day that began the evening before).
  final String logicalDate;

  /// Time zone identifier in effect for this dose (Spec 3.25).
  final String timeZoneId;
  final double amount;
  final String status;
  final DateTime? takenAt;
  final DateTime? recordedAt;
  final DateTime? snoozedUntil;

  /// True when a forgotten dose was logged or corrected retroactively (3.21).
  final bool isEdited;
  const DoseEvent({
    required this.id,
    required this.personId,
    this.scheduleId,
    required this.medicineId,
    required this.plannedAt,
    required this.logicalDate,
    required this.timeZoneId,
    required this.amount,
    required this.status,
    this.takenAt,
    this.recordedAt,
    this.snoozedUntil,
    required this.isEdited,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    if (!nullToAbsent || scheduleId != null) {
      map['schedule_id'] = Variable<int>(scheduleId);
    }
    map['medicine_id'] = Variable<int>(medicineId);
    map['planned_at'] = Variable<DateTime>(plannedAt);
    map['logical_date'] = Variable<String>(logicalDate);
    map['time_zone_id'] = Variable<String>(timeZoneId);
    map['amount'] = Variable<double>(amount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<DateTime>(takenAt);
    }
    if (!nullToAbsent || recordedAt != null) {
      map['recorded_at'] = Variable<DateTime>(recordedAt);
    }
    if (!nullToAbsent || snoozedUntil != null) {
      map['snoozed_until'] = Variable<DateTime>(snoozedUntil);
    }
    map['is_edited'] = Variable<bool>(isEdited);
    return map;
  }

  DoseEventsCompanion toCompanion(bool nullToAbsent) {
    return DoseEventsCompanion(
      id: Value(id),
      personId: Value(personId),
      scheduleId: scheduleId == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduleId),
      medicineId: Value(medicineId),
      plannedAt: Value(plannedAt),
      logicalDate: Value(logicalDate),
      timeZoneId: Value(timeZoneId),
      amount: Value(amount),
      status: Value(status),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      recordedAt: recordedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(recordedAt),
      snoozedUntil: snoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(snoozedUntil),
      isEdited: Value(isEdited),
    );
  }

  factory DoseEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoseEvent(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['personId']),
      scheduleId: serializer.fromJson<int?>(json['scheduleId']),
      medicineId: serializer.fromJson<int>(json['medicineId']),
      plannedAt: serializer.fromJson<DateTime>(json['plannedAt']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      timeZoneId: serializer.fromJson<String>(json['timeZoneId']),
      amount: serializer.fromJson<double>(json['amount']),
      status: serializer.fromJson<String>(json['status']),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
      recordedAt: serializer.fromJson<DateTime?>(json['recordedAt']),
      snoozedUntil: serializer.fromJson<DateTime?>(json['snoozedUntil']),
      isEdited: serializer.fromJson<bool>(json['isEdited']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personId': serializer.toJson<int>(personId),
      'scheduleId': serializer.toJson<int?>(scheduleId),
      'medicineId': serializer.toJson<int>(medicineId),
      'plannedAt': serializer.toJson<DateTime>(plannedAt),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'timeZoneId': serializer.toJson<String>(timeZoneId),
      'amount': serializer.toJson<double>(amount),
      'status': serializer.toJson<String>(status),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
      'recordedAt': serializer.toJson<DateTime?>(recordedAt),
      'snoozedUntil': serializer.toJson<DateTime?>(snoozedUntil),
      'isEdited': serializer.toJson<bool>(isEdited),
    };
  }

  DoseEvent copyWith({
    int? id,
    int? personId,
    Value<int?> scheduleId = const Value.absent(),
    int? medicineId,
    DateTime? plannedAt,
    String? logicalDate,
    String? timeZoneId,
    double? amount,
    String? status,
    Value<DateTime?> takenAt = const Value.absent(),
    Value<DateTime?> recordedAt = const Value.absent(),
    Value<DateTime?> snoozedUntil = const Value.absent(),
    bool? isEdited,
  }) => DoseEvent(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    medicineId: medicineId ?? this.medicineId,
    plannedAt: plannedAt ?? this.plannedAt,
    logicalDate: logicalDate ?? this.logicalDate,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    amount: amount ?? this.amount,
    status: status ?? this.status,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    recordedAt: recordedAt.present ? recordedAt.value : this.recordedAt,
    snoozedUntil: snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
    isEdited: isEdited ?? this.isEdited,
  );
  DoseEvent copyWithCompanion(DoseEventsCompanion data) {
    return DoseEvent(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      scheduleId: data.scheduleId.present
          ? data.scheduleId.value
          : this.scheduleId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      plannedAt: data.plannedAt.present ? data.plannedAt.value : this.plannedAt,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      timeZoneId: data.timeZoneId.present
          ? data.timeZoneId.value
          : this.timeZoneId,
      amount: data.amount.present ? data.amount.value : this.amount,
      status: data.status.present ? data.status.value : this.status,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
      isEdited: data.isEdited.present ? data.isEdited.value : this.isEdited,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoseEvent(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('medicineId: $medicineId, ')
          ..write('plannedAt: $plannedAt, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('isEdited: $isEdited')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    personId,
    scheduleId,
    medicineId,
    plannedAt,
    logicalDate,
    timeZoneId,
    amount,
    status,
    takenAt,
    recordedAt,
    snoozedUntil,
    isEdited,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoseEvent &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.scheduleId == this.scheduleId &&
          other.medicineId == this.medicineId &&
          other.plannedAt == this.plannedAt &&
          other.logicalDate == this.logicalDate &&
          other.timeZoneId == this.timeZoneId &&
          other.amount == this.amount &&
          other.status == this.status &&
          other.takenAt == this.takenAt &&
          other.recordedAt == this.recordedAt &&
          other.snoozedUntil == this.snoozedUntil &&
          other.isEdited == this.isEdited);
}

class DoseEventsCompanion extends UpdateCompanion<DoseEvent> {
  final Value<int> id;
  final Value<int> personId;
  final Value<int?> scheduleId;
  final Value<int> medicineId;
  final Value<DateTime> plannedAt;
  final Value<String> logicalDate;
  final Value<String> timeZoneId;
  final Value<double> amount;
  final Value<String> status;
  final Value<DateTime?> takenAt;
  final Value<DateTime?> recordedAt;
  final Value<DateTime?> snoozedUntil;
  final Value<bool> isEdited;
  const DoseEventsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.plannedAt = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.timeZoneId = const Value.absent(),
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.isEdited = const Value.absent(),
  });
  DoseEventsCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    this.scheduleId = const Value.absent(),
    required int medicineId,
    required DateTime plannedAt,
    required String logicalDate,
    this.timeZoneId = const Value.absent(),
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
    this.isEdited = const Value.absent(),
  }) : personId = Value(personId),
       medicineId = Value(medicineId),
       plannedAt = Value(plannedAt),
       logicalDate = Value(logicalDate);
  static Insertable<DoseEvent> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<int>? scheduleId,
    Expression<int>? medicineId,
    Expression<DateTime>? plannedAt,
    Expression<String>? logicalDate,
    Expression<String>? timeZoneId,
    Expression<double>? amount,
    Expression<String>? status,
    Expression<DateTime>? takenAt,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? snoozedUntil,
    Expression<bool>? isEdited,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (plannedAt != null) 'planned_at': plannedAt,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (timeZoneId != null) 'time_zone_id': timeZoneId,
      if (amount != null) 'amount': amount,
      if (status != null) 'status': status,
      if (takenAt != null) 'taken_at': takenAt,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
      if (isEdited != null) 'is_edited': isEdited,
    });
  }

  DoseEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<int?>? scheduleId,
    Value<int>? medicineId,
    Value<DateTime>? plannedAt,
    Value<String>? logicalDate,
    Value<String>? timeZoneId,
    Value<double>? amount,
    Value<String>? status,
    Value<DateTime?>? takenAt,
    Value<DateTime?>? recordedAt,
    Value<DateTime?>? snoozedUntil,
    Value<bool>? isEdited,
  }) {
    return DoseEventsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      scheduleId: scheduleId ?? this.scheduleId,
      medicineId: medicineId ?? this.medicineId,
      plannedAt: plannedAt ?? this.plannedAt,
      logicalDate: logicalDate ?? this.logicalDate,
      timeZoneId: timeZoneId ?? this.timeZoneId,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      recordedAt: recordedAt ?? this.recordedAt,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
      isEdited: isEdited ?? this.isEdited,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (scheduleId.present) {
      map['schedule_id'] = Variable<int>(scheduleId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<int>(medicineId.value);
    }
    if (plannedAt.present) {
      map['planned_at'] = Variable<DateTime>(plannedAt.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (timeZoneId.present) {
      map['time_zone_id'] = Variable<String>(timeZoneId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<DateTime>(takenAt.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (snoozedUntil.present) {
      map['snoozed_until'] = Variable<DateTime>(snoozedUntil.value);
    }
    if (isEdited.present) {
      map['is_edited'] = Variable<bool>(isEdited.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoseEventsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('scheduleId: $scheduleId, ')
          ..write('medicineId: $medicineId, ')
          ..write('plannedAt: $plannedAt, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('timeZoneId: $timeZoneId, ')
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('snoozedUntil: $snoozedUntil, ')
          ..write('isEdited: $isEdited')
          ..write(')'))
        .toString();
  }
}

class $AsNeededLogsTable extends AsNeededLogs
    with TableInfo<$AsNeededLogsTable, AsNeededLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AsNeededLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES persons (id)',
    ),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<int> medicineId = GeneratedColumn<int>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicines (id)',
    ),
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logicalDateMeta = const VerificationMeta(
    'logicalDate',
  );
  @override
  late final GeneratedColumn<String> logicalDate = GeneratedColumn<String>(
    'logical_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    medicineId,
    loggedAt,
    logicalDate,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'as_needed_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AsNeededLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('logical_date')) {
      context.handle(
        _logicalDateMeta,
        logicalDate.isAcceptableOrUnknown(
          data['logical_date']!,
          _logicalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_logicalDateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AsNeededLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AsNeededLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medicine_id'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      )!,
      logicalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logical_date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $AsNeededLogsTable createAlias(String alias) {
    return $AsNeededLogsTable(attachedDatabase, alias);
  }
}

class AsNeededLog extends DataClass implements Insertable<AsNeededLog> {
  final int id;
  final int personId;
  final int medicineId;
  final DateTime loggedAt;

  /// Logical day key `'YYYY-MM-DD'` for daily-maximum counting (Spec 3.26).
  final String logicalDate;
  final double amount;
  const AsNeededLog({
    required this.id,
    required this.personId,
    required this.medicineId,
    required this.loggedAt,
    required this.logicalDate,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    map['medicine_id'] = Variable<int>(medicineId);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    map['logical_date'] = Variable<String>(logicalDate);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  AsNeededLogsCompanion toCompanion(bool nullToAbsent) {
    return AsNeededLogsCompanion(
      id: Value(id),
      personId: Value(personId),
      medicineId: Value(medicineId),
      loggedAt: Value(loggedAt),
      logicalDate: Value(logicalDate),
      amount: Value(amount),
    );
  }

  factory AsNeededLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AsNeededLog(
      id: serializer.fromJson<int>(json['id']),
      personId: serializer.fromJson<int>(json['personId']),
      medicineId: serializer.fromJson<int>(json['medicineId']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      logicalDate: serializer.fromJson<String>(json['logicalDate']),
      amount: serializer.fromJson<double>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personId': serializer.toJson<int>(personId),
      'medicineId': serializer.toJson<int>(medicineId),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'logicalDate': serializer.toJson<String>(logicalDate),
      'amount': serializer.toJson<double>(amount),
    };
  }

  AsNeededLog copyWith({
    int? id,
    int? personId,
    int? medicineId,
    DateTime? loggedAt,
    String? logicalDate,
    double? amount,
  }) => AsNeededLog(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    medicineId: medicineId ?? this.medicineId,
    loggedAt: loggedAt ?? this.loggedAt,
    logicalDate: logicalDate ?? this.logicalDate,
    amount: amount ?? this.amount,
  );
  AsNeededLog copyWithCompanion(AsNeededLogsCompanion data) {
    return AsNeededLog(
      id: data.id.present ? data.id.value : this.id,
      personId: data.personId.present ? data.personId.value : this.personId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      logicalDate: data.logicalDate.present
          ? data.logicalDate.value
          : this.logicalDate,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AsNeededLog(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('medicineId: $medicineId, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, personId, medicineId, loggedAt, logicalDate, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AsNeededLog &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.medicineId == this.medicineId &&
          other.loggedAt == this.loggedAt &&
          other.logicalDate == this.logicalDate &&
          other.amount == this.amount);
}

class AsNeededLogsCompanion extends UpdateCompanion<AsNeededLog> {
  final Value<int> id;
  final Value<int> personId;
  final Value<int> medicineId;
  final Value<DateTime> loggedAt;
  final Value<String> logicalDate;
  final Value<double> amount;
  const AsNeededLogsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.logicalDate = const Value.absent(),
    this.amount = const Value.absent(),
  });
  AsNeededLogsCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    required int medicineId,
    required DateTime loggedAt,
    required String logicalDate,
    this.amount = const Value.absent(),
  }) : personId = Value(personId),
       medicineId = Value(medicineId),
       loggedAt = Value(loggedAt),
       logicalDate = Value(logicalDate);
  static Insertable<AsNeededLog> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<int>? medicineId,
    Expression<DateTime>? loggedAt,
    Expression<String>? logicalDate,
    Expression<double>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (logicalDate != null) 'logical_date': logicalDate,
      if (amount != null) 'amount': amount,
    });
  }

  AsNeededLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<int>? medicineId,
    Value<DateTime>? loggedAt,
    Value<String>? logicalDate,
    Value<double>? amount,
  }) {
    return AsNeededLogsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      medicineId: medicineId ?? this.medicineId,
      loggedAt: loggedAt ?? this.loggedAt,
      logicalDate: logicalDate ?? this.logicalDate,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<int>(medicineId.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (logicalDate.present) {
      map['logical_date'] = Variable<String>(logicalDate.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AsNeededLogsCompanion(')
          ..write('id: $id, ')
          ..write('personId: $personId, ')
          ..write('medicineId: $medicineId, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('logicalDate: $logicalDate, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $UserSettingsTable extends UserSettings
    with TableInfo<$UserSettingsTable, UserSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ownerNameMeta = const VerificationMeta(
    'ownerName',
  );
  @override
  late final GeneratedColumn<String> ownerName = GeneratedColumn<String>(
    'owner_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Veer'),
  );
  static const VerificationMeta _dayStartMinutesMeta = const VerificationMeta(
    'dayStartMinutes',
  );
  @override
  late final GeneratedColumn<int> dayStartMinutes = GeneratedColumn<int>(
    'day_start_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(240),
  );
  static const VerificationMeta _defaultMorningTimeMeta =
      const VerificationMeta('defaultMorningTime');
  @override
  late final GeneratedColumn<String> defaultMorningTime =
      GeneratedColumn<String>(
        'default_morning_time',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('08:00'),
      );
  static const VerificationMeta _defaultAfternoonTimeMeta =
      const VerificationMeta('defaultAfternoonTime');
  @override
  late final GeneratedColumn<String> defaultAfternoonTime =
      GeneratedColumn<String>(
        'default_afternoon_time',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('13:30'),
      );
  static const VerificationMeta _defaultEveningTimeMeta =
      const VerificationMeta('defaultEveningTime');
  @override
  late final GeneratedColumn<String> defaultEveningTime =
      GeneratedColumn<String>(
        'default_evening_time',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('20:00'),
      );
  static const VerificationMeta _defaultNightTimeMeta = const VerificationMeta(
    'defaultNightTime',
  );
  @override
  late final GeneratedColumn<String> defaultNightTime = GeneratedColumn<String>(
    'default_night_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('21:30'),
  );
  static const VerificationMeta _graceWindowMinutesMeta =
      const VerificationMeta('graceWindowMinutes');
  @override
  late final GeneratedColumn<int> graceWindowMinutes = GeneratedColumn<int>(
    'grace_window_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(60),
  );
  static const VerificationMeta _repeatCountMeta = const VerificationMeta(
    'repeatCount',
  );
  @override
  late final GeneratedColumn<int> repeatCount = GeneratedColumn<int>(
    'repeat_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _repeatIntervalMinutesMeta =
      const VerificationMeta('repeatIntervalMinutes');
  @override
  late final GeneratedColumn<int> repeatIntervalMinutes = GeneratedColumn<int>(
    'repeat_interval_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _reminderSoundMeta = const VerificationMeta(
    'reminderSound',
  );
  @override
  late final GeneratedColumn<String> reminderSound = GeneratedColumn<String>(
    'reminder_sound',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('chime'),
  );
  static const VerificationMeta _vibrateEnabledMeta = const VerificationMeta(
    'vibrateEnabled',
  );
  @override
  late final GeneratedColumn<bool> vibrateEnabled = GeneratedColumn<bool>(
    'vibrate_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("vibrate_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _refillAlertsEnabledMeta =
      const VerificationMeta('refillAlertsEnabled');
  @override
  late final GeneratedColumn<bool> refillAlertsEnabled = GeneratedColumn<bool>(
    'refill_alerts_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("refill_alerts_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _refillThresholdsDaysMeta =
      const VerificationMeta('refillThresholdsDays');
  @override
  late final GeneratedColumn<String> refillThresholdsDays =
      GeneratedColumn<String>(
        'refill_thresholds_days',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[5,2]'),
      );
  static const VerificationMeta _refillAlertTimeMeta = const VerificationMeta(
    'refillAlertTime',
  );
  @override
  late final GeneratedColumn<String> refillAlertTime = GeneratedColumn<String>(
    'refill_alert_time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('09:00'),
  );
  static const VerificationMeta _myPharmacyNameMeta = const VerificationMeta(
    'myPharmacyName',
  );
  @override
  late final GeneratedColumn<String> myPharmacyName = GeneratedColumn<String>(
    'my_pharmacy_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _myPharmacyPhoneMeta = const VerificationMeta(
    'myPharmacyPhone',
  );
  @override
  late final GeneratedColumn<String> myPharmacyPhone = GeneratedColumn<String>(
    'my_pharmacy_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tzChangeModeMeta = const VerificationMeta(
    'tzChangeMode',
  );
  @override
  late final GeneratedColumn<String> tzChangeMode = GeneratedColumn<String>(
    'tz_change_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ask'),
  );
  static const VerificationMeta _homeTimeZoneIdMeta = const VerificationMeta(
    'homeTimeZoneId',
  );
  @override
  late final GeneratedColumn<String> homeTimeZoneId = GeneratedColumn<String>(
    'home_time_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastKnownTimeZoneIdMeta =
      const VerificationMeta('lastKnownTimeZoneId');
  @override
  late final GeneratedColumn<String> lastKnownTimeZoneId =
      GeneratedColumn<String>(
        'last_known_time_zone_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lockScreenPrivacyMeta = const VerificationMeta(
    'lockScreenPrivacy',
  );
  @override
  late final GeneratedColumn<bool> lockScreenPrivacy = GeneratedColumn<bool>(
    'lock_screen_privacy',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("lock_screen_privacy" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _appLockEnabledMeta = const VerificationMeta(
    'appLockEnabled',
  );
  @override
  late final GeneratedColumn<bool> appLockEnabled = GeneratedColumn<bool>(
    'app_lock_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("app_lock_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _appLockDelaySecondsMeta =
      const VerificationMeta('appLockDelaySeconds');
  @override
  late final GeneratedColumn<int> appLockDelaySeconds = GeneratedColumn<int>(
    'app_lock_delay_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _timeFormatMeta = const VerificationMeta(
    'timeFormat',
  );
  @override
  late final GeneratedColumn<String> timeFormat = GeneratedColumn<String>(
    'time_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('system'),
  );
  static const VerificationMeta _simpleModeMeta = const VerificationMeta(
    'simpleMode',
  );
  @override
  late final GeneratedColumn<bool> simpleMode = GeneratedColumn<bool>(
    'simple_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("simple_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _soundEnabledMeta = const VerificationMeta(
    'soundEnabled',
  );
  @override
  late final GeneratedColumn<bool> soundEnabled = GeneratedColumn<bool>(
    'sound_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sound_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _reducedMotionMeta = const VerificationMeta(
    'reducedMotion',
  );
  @override
  late final GeneratedColumn<bool> reducedMotion = GeneratedColumn<bool>(
    'reduced_motion',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reduced_motion" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _easyModeEnabledMeta = const VerificationMeta(
    'easyModeEnabled',
  );
  @override
  late final GeneratedColumn<bool> easyModeEnabled = GeneratedColumn<bool>(
    'easy_mode_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("easy_mode_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _easyHelperNameMeta = const VerificationMeta(
    'easyHelperName',
  );
  @override
  late final GeneratedColumn<String> easyHelperName = GeneratedColumn<String>(
    'easy_helper_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _easyHelperPhoneMeta = const VerificationMeta(
    'easyHelperPhone',
  );
  @override
  late final GeneratedColumn<String> easyHelperPhone = GeneratedColumn<String>(
    'easy_helper_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _easyNotifyHelperOnMissedMeta =
      const VerificationMeta('easyNotifyHelperOnMissed');
  @override
  late final GeneratedColumn<bool> easyNotifyHelperOnMissed =
      GeneratedColumn<bool>(
        'easy_notify_helper_on_missed',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("easy_notify_helper_on_missed" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _easyAutoReadAloudMeta = const VerificationMeta(
    'easyAutoReadAloud',
  );
  @override
  late final GeneratedColumn<bool> easyAutoReadAloud = GeneratedColumn<bool>(
    'easy_auto_read_aloud',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("easy_auto_read_aloud" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scanAskBeforeUploadMeta =
      const VerificationMeta('scanAskBeforeUpload');
  @override
  late final GeneratedColumn<bool> scanAskBeforeUpload = GeneratedColumn<bool>(
    'scan_ask_before_upload',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scan_ask_before_upload" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastBackupDateMeta = const VerificationMeta(
    'lastBackupDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastBackupDate =
      GeneratedColumn<DateTime>(
        'last_backup_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _backupNudgeDismissedAtMeta =
      const VerificationMeta('backupNudgeDismissedAt');
  @override
  late final GeneratedColumn<DateTime> backupNudgeDismissedAt =
      GeneratedColumn<DateTime>(
        'backup_nudge_dismissed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerName,
    dayStartMinutes,
    defaultMorningTime,
    defaultAfternoonTime,
    defaultEveningTime,
    defaultNightTime,
    graceWindowMinutes,
    repeatCount,
    repeatIntervalMinutes,
    reminderSound,
    vibrateEnabled,
    refillAlertsEnabled,
    refillThresholdsDays,
    refillAlertTime,
    myPharmacyName,
    myPharmacyPhone,
    tzChangeMode,
    homeTimeZoneId,
    lastKnownTimeZoneId,
    lockScreenPrivacy,
    appLockEnabled,
    appLockDelaySeconds,
    onboardingCompleted,
    themeMode,
    timeFormat,
    simpleMode,
    soundEnabled,
    reducedMotion,
    easyModeEnabled,
    easyHelperName,
    easyHelperPhone,
    easyNotifyHelperOnMissed,
    easyAutoReadAloud,
    scanAskBeforeUpload,
    lastBackupDate,
    backupNudgeDismissedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_name')) {
      context.handle(
        _ownerNameMeta,
        ownerName.isAcceptableOrUnknown(data['owner_name']!, _ownerNameMeta),
      );
    }
    if (data.containsKey('day_start_minutes')) {
      context.handle(
        _dayStartMinutesMeta,
        dayStartMinutes.isAcceptableOrUnknown(
          data['day_start_minutes']!,
          _dayStartMinutesMeta,
        ),
      );
    }
    if (data.containsKey('default_morning_time')) {
      context.handle(
        _defaultMorningTimeMeta,
        defaultMorningTime.isAcceptableOrUnknown(
          data['default_morning_time']!,
          _defaultMorningTimeMeta,
        ),
      );
    }
    if (data.containsKey('default_afternoon_time')) {
      context.handle(
        _defaultAfternoonTimeMeta,
        defaultAfternoonTime.isAcceptableOrUnknown(
          data['default_afternoon_time']!,
          _defaultAfternoonTimeMeta,
        ),
      );
    }
    if (data.containsKey('default_evening_time')) {
      context.handle(
        _defaultEveningTimeMeta,
        defaultEveningTime.isAcceptableOrUnknown(
          data['default_evening_time']!,
          _defaultEveningTimeMeta,
        ),
      );
    }
    if (data.containsKey('default_night_time')) {
      context.handle(
        _defaultNightTimeMeta,
        defaultNightTime.isAcceptableOrUnknown(
          data['default_night_time']!,
          _defaultNightTimeMeta,
        ),
      );
    }
    if (data.containsKey('grace_window_minutes')) {
      context.handle(
        _graceWindowMinutesMeta,
        graceWindowMinutes.isAcceptableOrUnknown(
          data['grace_window_minutes']!,
          _graceWindowMinutesMeta,
        ),
      );
    }
    if (data.containsKey('repeat_count')) {
      context.handle(
        _repeatCountMeta,
        repeatCount.isAcceptableOrUnknown(
          data['repeat_count']!,
          _repeatCountMeta,
        ),
      );
    }
    if (data.containsKey('repeat_interval_minutes')) {
      context.handle(
        _repeatIntervalMinutesMeta,
        repeatIntervalMinutes.isAcceptableOrUnknown(
          data['repeat_interval_minutes']!,
          _repeatIntervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('reminder_sound')) {
      context.handle(
        _reminderSoundMeta,
        reminderSound.isAcceptableOrUnknown(
          data['reminder_sound']!,
          _reminderSoundMeta,
        ),
      );
    }
    if (data.containsKey('vibrate_enabled')) {
      context.handle(
        _vibrateEnabledMeta,
        vibrateEnabled.isAcceptableOrUnknown(
          data['vibrate_enabled']!,
          _vibrateEnabledMeta,
        ),
      );
    }
    if (data.containsKey('refill_alerts_enabled')) {
      context.handle(
        _refillAlertsEnabledMeta,
        refillAlertsEnabled.isAcceptableOrUnknown(
          data['refill_alerts_enabled']!,
          _refillAlertsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('refill_thresholds_days')) {
      context.handle(
        _refillThresholdsDaysMeta,
        refillThresholdsDays.isAcceptableOrUnknown(
          data['refill_thresholds_days']!,
          _refillThresholdsDaysMeta,
        ),
      );
    }
    if (data.containsKey('refill_alert_time')) {
      context.handle(
        _refillAlertTimeMeta,
        refillAlertTime.isAcceptableOrUnknown(
          data['refill_alert_time']!,
          _refillAlertTimeMeta,
        ),
      );
    }
    if (data.containsKey('my_pharmacy_name')) {
      context.handle(
        _myPharmacyNameMeta,
        myPharmacyName.isAcceptableOrUnknown(
          data['my_pharmacy_name']!,
          _myPharmacyNameMeta,
        ),
      );
    }
    if (data.containsKey('my_pharmacy_phone')) {
      context.handle(
        _myPharmacyPhoneMeta,
        myPharmacyPhone.isAcceptableOrUnknown(
          data['my_pharmacy_phone']!,
          _myPharmacyPhoneMeta,
        ),
      );
    }
    if (data.containsKey('tz_change_mode')) {
      context.handle(
        _tzChangeModeMeta,
        tzChangeMode.isAcceptableOrUnknown(
          data['tz_change_mode']!,
          _tzChangeModeMeta,
        ),
      );
    }
    if (data.containsKey('home_time_zone_id')) {
      context.handle(
        _homeTimeZoneIdMeta,
        homeTimeZoneId.isAcceptableOrUnknown(
          data['home_time_zone_id']!,
          _homeTimeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('last_known_time_zone_id')) {
      context.handle(
        _lastKnownTimeZoneIdMeta,
        lastKnownTimeZoneId.isAcceptableOrUnknown(
          data['last_known_time_zone_id']!,
          _lastKnownTimeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('lock_screen_privacy')) {
      context.handle(
        _lockScreenPrivacyMeta,
        lockScreenPrivacy.isAcceptableOrUnknown(
          data['lock_screen_privacy']!,
          _lockScreenPrivacyMeta,
        ),
      );
    }
    if (data.containsKey('app_lock_enabled')) {
      context.handle(
        _appLockEnabledMeta,
        appLockEnabled.isAcceptableOrUnknown(
          data['app_lock_enabled']!,
          _appLockEnabledMeta,
        ),
      );
    }
    if (data.containsKey('app_lock_delay_seconds')) {
      context.handle(
        _appLockDelaySecondsMeta,
        appLockDelaySeconds.isAcceptableOrUnknown(
          data['app_lock_delay_seconds']!,
          _appLockDelaySecondsMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('time_format')) {
      context.handle(
        _timeFormatMeta,
        timeFormat.isAcceptableOrUnknown(data['time_format']!, _timeFormatMeta),
      );
    }
    if (data.containsKey('simple_mode')) {
      context.handle(
        _simpleModeMeta,
        simpleMode.isAcceptableOrUnknown(data['simple_mode']!, _simpleModeMeta),
      );
    }
    if (data.containsKey('sound_enabled')) {
      context.handle(
        _soundEnabledMeta,
        soundEnabled.isAcceptableOrUnknown(
          data['sound_enabled']!,
          _soundEnabledMeta,
        ),
      );
    }
    if (data.containsKey('reduced_motion')) {
      context.handle(
        _reducedMotionMeta,
        reducedMotion.isAcceptableOrUnknown(
          data['reduced_motion']!,
          _reducedMotionMeta,
        ),
      );
    }
    if (data.containsKey('easy_mode_enabled')) {
      context.handle(
        _easyModeEnabledMeta,
        easyModeEnabled.isAcceptableOrUnknown(
          data['easy_mode_enabled']!,
          _easyModeEnabledMeta,
        ),
      );
    }
    if (data.containsKey('easy_helper_name')) {
      context.handle(
        _easyHelperNameMeta,
        easyHelperName.isAcceptableOrUnknown(
          data['easy_helper_name']!,
          _easyHelperNameMeta,
        ),
      );
    }
    if (data.containsKey('easy_helper_phone')) {
      context.handle(
        _easyHelperPhoneMeta,
        easyHelperPhone.isAcceptableOrUnknown(
          data['easy_helper_phone']!,
          _easyHelperPhoneMeta,
        ),
      );
    }
    if (data.containsKey('easy_notify_helper_on_missed')) {
      context.handle(
        _easyNotifyHelperOnMissedMeta,
        easyNotifyHelperOnMissed.isAcceptableOrUnknown(
          data['easy_notify_helper_on_missed']!,
          _easyNotifyHelperOnMissedMeta,
        ),
      );
    }
    if (data.containsKey('easy_auto_read_aloud')) {
      context.handle(
        _easyAutoReadAloudMeta,
        easyAutoReadAloud.isAcceptableOrUnknown(
          data['easy_auto_read_aloud']!,
          _easyAutoReadAloudMeta,
        ),
      );
    }
    if (data.containsKey('scan_ask_before_upload')) {
      context.handle(
        _scanAskBeforeUploadMeta,
        scanAskBeforeUpload.isAcceptableOrUnknown(
          data['scan_ask_before_upload']!,
          _scanAskBeforeUploadMeta,
        ),
      );
    }
    if (data.containsKey('last_backup_date')) {
      context.handle(
        _lastBackupDateMeta,
        lastBackupDate.isAcceptableOrUnknown(
          data['last_backup_date']!,
          _lastBackupDateMeta,
        ),
      );
    }
    if (data.containsKey('backup_nudge_dismissed_at')) {
      context.handle(
        _backupNudgeDismissedAtMeta,
        backupNudgeDismissedAt.isAcceptableOrUnknown(
          data['backup_nudge_dismissed_at']!,
          _backupNudgeDismissedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ownerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_name'],
      )!,
      dayStartMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day_start_minutes'],
      )!,
      defaultMorningTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_morning_time'],
      )!,
      defaultAfternoonTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_afternoon_time'],
      )!,
      defaultEveningTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_evening_time'],
      )!,
      defaultNightTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_night_time'],
      )!,
      graceWindowMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grace_window_minutes'],
      )!,
      repeatCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_count'],
      )!,
      repeatIntervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat_interval_minutes'],
      )!,
      reminderSound: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_sound'],
      )!,
      vibrateEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}vibrate_enabled'],
      )!,
      refillAlertsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}refill_alerts_enabled'],
      )!,
      refillThresholdsDays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refill_thresholds_days'],
      )!,
      refillAlertTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refill_alert_time'],
      )!,
      myPharmacyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_pharmacy_name'],
      ),
      myPharmacyPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}my_pharmacy_phone'],
      ),
      tzChangeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tz_change_mode'],
      )!,
      homeTimeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}home_time_zone_id'],
      ),
      lastKnownTimeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_known_time_zone_id'],
      ),
      lockScreenPrivacy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_screen_privacy'],
      )!,
      appLockEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}app_lock_enabled'],
      )!,
      appLockDelaySeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_lock_delay_seconds'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      timeFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_format'],
      )!,
      simpleMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}simple_mode'],
      )!,
      soundEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_enabled'],
      )!,
      reducedMotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduced_motion'],
      )!,
      easyModeEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}easy_mode_enabled'],
      )!,
      easyHelperName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}easy_helper_name'],
      ),
      easyHelperPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}easy_helper_phone'],
      ),
      easyNotifyHelperOnMissed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}easy_notify_helper_on_missed'],
      )!,
      easyAutoReadAloud: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}easy_auto_read_aloud'],
      )!,
      scanAskBeforeUpload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scan_ask_before_upload'],
      )!,
      lastBackupDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_backup_date'],
      ),
      backupNudgeDismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}backup_nudge_dismissed_at'],
      ),
    );
  }

  @override
  $UserSettingsTable createAlias(String alias) {
    return $UserSettingsTable(attachedDatabase, alias);
  }
}

class UserSetting extends DataClass implements Insertable<UserSetting> {
  final int id;
  final String ownerName;

  /// Spec 3.21: start of logical day in minutes from midnight (02:00..06:00,
  /// default 04:00 = 240).
  final int dayStartMinutes;

  /// Quick-start default times for each slot (Spec 3.11, 8.14, 8.15).
  final String defaultMorningTime;
  final String defaultAfternoonTime;
  final String defaultEveningTime;
  final String defaultNightTime;
  final int graceWindowMinutes;

  /// Spec 3.22: repeat reminders (0..3 times, 5..30 min), sound, vibration.
  final int repeatCount;
  final int repeatIntervalMinutes;
  final String reminderSound;
  final bool vibrateEnabled;

  /// Spec 3.23: refill alerts and saved pharmacy.
  final bool refillAlertsEnabled;
  final String refillThresholdsDays;
  final String refillAlertTime;
  final String? myPharmacyName;
  final String? myPharmacyPhone;

  /// Spec 3.25: time zone change policy ('ask' | 'follow' | 'home').
  final String tzChangeMode;
  final String? homeTimeZoneId;
  final String? lastKnownTimeZoneId;

  /// Spec 3.11 / 3.16 / 3.24: privacy, security, appearance, feedback.
  final bool lockScreenPrivacy;
  final bool appLockEnabled;
  final int appLockDelaySeconds;
  final bool onboardingCompleted;
  final String themeMode;
  final String timeFormat;
  final bool simpleMode;
  final bool soundEnabled;
  final bool reducedMotion;

  /// Spec 3.27 (Phase 5B): Easy mode for older adults.
  /// Helper PIN hash & salt stay strictly in FlutterSecureStorage, never DB.
  final bool easyModeEnabled;
  final String? easyHelperName;
  final String? easyHelperPhone;
  final bool easyNotifyHelperOnMissed;
  final bool easyAutoReadAloud;

  /// Spec 3.28 (Phase 9): consent switch "Ask me every time" before sending a
  /// cropped handwritten photo for AI reading (default ON).
  final bool scanAskBeforeUpload;
  final DateTime? lastBackupDate;
  final DateTime? backupNudgeDismissedAt;
  const UserSetting({
    required this.id,
    required this.ownerName,
    required this.dayStartMinutes,
    required this.defaultMorningTime,
    required this.defaultAfternoonTime,
    required this.defaultEveningTime,
    required this.defaultNightTime,
    required this.graceWindowMinutes,
    required this.repeatCount,
    required this.repeatIntervalMinutes,
    required this.reminderSound,
    required this.vibrateEnabled,
    required this.refillAlertsEnabled,
    required this.refillThresholdsDays,
    required this.refillAlertTime,
    this.myPharmacyName,
    this.myPharmacyPhone,
    required this.tzChangeMode,
    this.homeTimeZoneId,
    this.lastKnownTimeZoneId,
    required this.lockScreenPrivacy,
    required this.appLockEnabled,
    required this.appLockDelaySeconds,
    required this.onboardingCompleted,
    required this.themeMode,
    required this.timeFormat,
    required this.simpleMode,
    required this.soundEnabled,
    required this.reducedMotion,
    required this.easyModeEnabled,
    this.easyHelperName,
    this.easyHelperPhone,
    required this.easyNotifyHelperOnMissed,
    required this.easyAutoReadAloud,
    required this.scanAskBeforeUpload,
    this.lastBackupDate,
    this.backupNudgeDismissedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_name'] = Variable<String>(ownerName);
    map['day_start_minutes'] = Variable<int>(dayStartMinutes);
    map['default_morning_time'] = Variable<String>(defaultMorningTime);
    map['default_afternoon_time'] = Variable<String>(defaultAfternoonTime);
    map['default_evening_time'] = Variable<String>(defaultEveningTime);
    map['default_night_time'] = Variable<String>(defaultNightTime);
    map['grace_window_minutes'] = Variable<int>(graceWindowMinutes);
    map['repeat_count'] = Variable<int>(repeatCount);
    map['repeat_interval_minutes'] = Variable<int>(repeatIntervalMinutes);
    map['reminder_sound'] = Variable<String>(reminderSound);
    map['vibrate_enabled'] = Variable<bool>(vibrateEnabled);
    map['refill_alerts_enabled'] = Variable<bool>(refillAlertsEnabled);
    map['refill_thresholds_days'] = Variable<String>(refillThresholdsDays);
    map['refill_alert_time'] = Variable<String>(refillAlertTime);
    if (!nullToAbsent || myPharmacyName != null) {
      map['my_pharmacy_name'] = Variable<String>(myPharmacyName);
    }
    if (!nullToAbsent || myPharmacyPhone != null) {
      map['my_pharmacy_phone'] = Variable<String>(myPharmacyPhone);
    }
    map['tz_change_mode'] = Variable<String>(tzChangeMode);
    if (!nullToAbsent || homeTimeZoneId != null) {
      map['home_time_zone_id'] = Variable<String>(homeTimeZoneId);
    }
    if (!nullToAbsent || lastKnownTimeZoneId != null) {
      map['last_known_time_zone_id'] = Variable<String>(lastKnownTimeZoneId);
    }
    map['lock_screen_privacy'] = Variable<bool>(lockScreenPrivacy);
    map['app_lock_enabled'] = Variable<bool>(appLockEnabled);
    map['app_lock_delay_seconds'] = Variable<int>(appLockDelaySeconds);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['theme_mode'] = Variable<String>(themeMode);
    map['time_format'] = Variable<String>(timeFormat);
    map['simple_mode'] = Variable<bool>(simpleMode);
    map['sound_enabled'] = Variable<bool>(soundEnabled);
    map['reduced_motion'] = Variable<bool>(reducedMotion);
    map['easy_mode_enabled'] = Variable<bool>(easyModeEnabled);
    if (!nullToAbsent || easyHelperName != null) {
      map['easy_helper_name'] = Variable<String>(easyHelperName);
    }
    if (!nullToAbsent || easyHelperPhone != null) {
      map['easy_helper_phone'] = Variable<String>(easyHelperPhone);
    }
    map['easy_notify_helper_on_missed'] = Variable<bool>(
      easyNotifyHelperOnMissed,
    );
    map['easy_auto_read_aloud'] = Variable<bool>(easyAutoReadAloud);
    map['scan_ask_before_upload'] = Variable<bool>(scanAskBeforeUpload);
    if (!nullToAbsent || lastBackupDate != null) {
      map['last_backup_date'] = Variable<DateTime>(lastBackupDate);
    }
    if (!nullToAbsent || backupNudgeDismissedAt != null) {
      map['backup_nudge_dismissed_at'] = Variable<DateTime>(
        backupNudgeDismissedAt,
      );
    }
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      id: Value(id),
      ownerName: Value(ownerName),
      dayStartMinutes: Value(dayStartMinutes),
      defaultMorningTime: Value(defaultMorningTime),
      defaultAfternoonTime: Value(defaultAfternoonTime),
      defaultEveningTime: Value(defaultEveningTime),
      defaultNightTime: Value(defaultNightTime),
      graceWindowMinutes: Value(graceWindowMinutes),
      repeatCount: Value(repeatCount),
      repeatIntervalMinutes: Value(repeatIntervalMinutes),
      reminderSound: Value(reminderSound),
      vibrateEnabled: Value(vibrateEnabled),
      refillAlertsEnabled: Value(refillAlertsEnabled),
      refillThresholdsDays: Value(refillThresholdsDays),
      refillAlertTime: Value(refillAlertTime),
      myPharmacyName: myPharmacyName == null && nullToAbsent
          ? const Value.absent()
          : Value(myPharmacyName),
      myPharmacyPhone: myPharmacyPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(myPharmacyPhone),
      tzChangeMode: Value(tzChangeMode),
      homeTimeZoneId: homeTimeZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(homeTimeZoneId),
      lastKnownTimeZoneId: lastKnownTimeZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastKnownTimeZoneId),
      lockScreenPrivacy: Value(lockScreenPrivacy),
      appLockEnabled: Value(appLockEnabled),
      appLockDelaySeconds: Value(appLockDelaySeconds),
      onboardingCompleted: Value(onboardingCompleted),
      themeMode: Value(themeMode),
      timeFormat: Value(timeFormat),
      simpleMode: Value(simpleMode),
      soundEnabled: Value(soundEnabled),
      reducedMotion: Value(reducedMotion),
      easyModeEnabled: Value(easyModeEnabled),
      easyHelperName: easyHelperName == null && nullToAbsent
          ? const Value.absent()
          : Value(easyHelperName),
      easyHelperPhone: easyHelperPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(easyHelperPhone),
      easyNotifyHelperOnMissed: Value(easyNotifyHelperOnMissed),
      easyAutoReadAloud: Value(easyAutoReadAloud),
      scanAskBeforeUpload: Value(scanAskBeforeUpload),
      lastBackupDate: lastBackupDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupDate),
      backupNudgeDismissedAt: backupNudgeDismissedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(backupNudgeDismissedAt),
    );
  }

  factory UserSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserSetting(
      id: serializer.fromJson<int>(json['id']),
      ownerName: serializer.fromJson<String>(json['ownerName']),
      dayStartMinutes: serializer.fromJson<int>(json['dayStartMinutes']),
      defaultMorningTime: serializer.fromJson<String>(
        json['defaultMorningTime'],
      ),
      defaultAfternoonTime: serializer.fromJson<String>(
        json['defaultAfternoonTime'],
      ),
      defaultEveningTime: serializer.fromJson<String>(
        json['defaultEveningTime'],
      ),
      defaultNightTime: serializer.fromJson<String>(json['defaultNightTime']),
      graceWindowMinutes: serializer.fromJson<int>(json['graceWindowMinutes']),
      repeatCount: serializer.fromJson<int>(json['repeatCount']),
      repeatIntervalMinutes: serializer.fromJson<int>(
        json['repeatIntervalMinutes'],
      ),
      reminderSound: serializer.fromJson<String>(json['reminderSound']),
      vibrateEnabled: serializer.fromJson<bool>(json['vibrateEnabled']),
      refillAlertsEnabled: serializer.fromJson<bool>(
        json['refillAlertsEnabled'],
      ),
      refillThresholdsDays: serializer.fromJson<String>(
        json['refillThresholdsDays'],
      ),
      refillAlertTime: serializer.fromJson<String>(json['refillAlertTime']),
      myPharmacyName: serializer.fromJson<String?>(json['myPharmacyName']),
      myPharmacyPhone: serializer.fromJson<String?>(json['myPharmacyPhone']),
      tzChangeMode: serializer.fromJson<String>(json['tzChangeMode']),
      homeTimeZoneId: serializer.fromJson<String?>(json['homeTimeZoneId']),
      lastKnownTimeZoneId: serializer.fromJson<String?>(
        json['lastKnownTimeZoneId'],
      ),
      lockScreenPrivacy: serializer.fromJson<bool>(json['lockScreenPrivacy']),
      appLockEnabled: serializer.fromJson<bool>(json['appLockEnabled']),
      appLockDelaySeconds: serializer.fromJson<int>(
        json['appLockDelaySeconds'],
      ),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      timeFormat: serializer.fromJson<String>(json['timeFormat']),
      simpleMode: serializer.fromJson<bool>(json['simpleMode']),
      soundEnabled: serializer.fromJson<bool>(json['soundEnabled']),
      reducedMotion: serializer.fromJson<bool>(json['reducedMotion']),
      easyModeEnabled: serializer.fromJson<bool>(json['easyModeEnabled']),
      easyHelperName: serializer.fromJson<String?>(json['easyHelperName']),
      easyHelperPhone: serializer.fromJson<String?>(json['easyHelperPhone']),
      easyNotifyHelperOnMissed: serializer.fromJson<bool>(
        json['easyNotifyHelperOnMissed'],
      ),
      easyAutoReadAloud: serializer.fromJson<bool>(json['easyAutoReadAloud']),
      scanAskBeforeUpload: serializer.fromJson<bool>(
        json['scanAskBeforeUpload'],
      ),
      lastBackupDate: serializer.fromJson<DateTime?>(json['lastBackupDate']),
      backupNudgeDismissedAt: serializer.fromJson<DateTime?>(
        json['backupNudgeDismissedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerName': serializer.toJson<String>(ownerName),
      'dayStartMinutes': serializer.toJson<int>(dayStartMinutes),
      'defaultMorningTime': serializer.toJson<String>(defaultMorningTime),
      'defaultAfternoonTime': serializer.toJson<String>(defaultAfternoonTime),
      'defaultEveningTime': serializer.toJson<String>(defaultEveningTime),
      'defaultNightTime': serializer.toJson<String>(defaultNightTime),
      'graceWindowMinutes': serializer.toJson<int>(graceWindowMinutes),
      'repeatCount': serializer.toJson<int>(repeatCount),
      'repeatIntervalMinutes': serializer.toJson<int>(repeatIntervalMinutes),
      'reminderSound': serializer.toJson<String>(reminderSound),
      'vibrateEnabled': serializer.toJson<bool>(vibrateEnabled),
      'refillAlertsEnabled': serializer.toJson<bool>(refillAlertsEnabled),
      'refillThresholdsDays': serializer.toJson<String>(refillThresholdsDays),
      'refillAlertTime': serializer.toJson<String>(refillAlertTime),
      'myPharmacyName': serializer.toJson<String?>(myPharmacyName),
      'myPharmacyPhone': serializer.toJson<String?>(myPharmacyPhone),
      'tzChangeMode': serializer.toJson<String>(tzChangeMode),
      'homeTimeZoneId': serializer.toJson<String?>(homeTimeZoneId),
      'lastKnownTimeZoneId': serializer.toJson<String?>(lastKnownTimeZoneId),
      'lockScreenPrivacy': serializer.toJson<bool>(lockScreenPrivacy),
      'appLockEnabled': serializer.toJson<bool>(appLockEnabled),
      'appLockDelaySeconds': serializer.toJson<int>(appLockDelaySeconds),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'themeMode': serializer.toJson<String>(themeMode),
      'timeFormat': serializer.toJson<String>(timeFormat),
      'simpleMode': serializer.toJson<bool>(simpleMode),
      'soundEnabled': serializer.toJson<bool>(soundEnabled),
      'reducedMotion': serializer.toJson<bool>(reducedMotion),
      'easyModeEnabled': serializer.toJson<bool>(easyModeEnabled),
      'easyHelperName': serializer.toJson<String?>(easyHelperName),
      'easyHelperPhone': serializer.toJson<String?>(easyHelperPhone),
      'easyNotifyHelperOnMissed': serializer.toJson<bool>(
        easyNotifyHelperOnMissed,
      ),
      'easyAutoReadAloud': serializer.toJson<bool>(easyAutoReadAloud),
      'scanAskBeforeUpload': serializer.toJson<bool>(scanAskBeforeUpload),
      'lastBackupDate': serializer.toJson<DateTime?>(lastBackupDate),
      'backupNudgeDismissedAt': serializer.toJson<DateTime?>(
        backupNudgeDismissedAt,
      ),
    };
  }

  UserSetting copyWith({
    int? id,
    String? ownerName,
    int? dayStartMinutes,
    String? defaultMorningTime,
    String? defaultAfternoonTime,
    String? defaultEveningTime,
    String? defaultNightTime,
    int? graceWindowMinutes,
    int? repeatCount,
    int? repeatIntervalMinutes,
    String? reminderSound,
    bool? vibrateEnabled,
    bool? refillAlertsEnabled,
    String? refillThresholdsDays,
    String? refillAlertTime,
    Value<String?> myPharmacyName = const Value.absent(),
    Value<String?> myPharmacyPhone = const Value.absent(),
    String? tzChangeMode,
    Value<String?> homeTimeZoneId = const Value.absent(),
    Value<String?> lastKnownTimeZoneId = const Value.absent(),
    bool? lockScreenPrivacy,
    bool? appLockEnabled,
    int? appLockDelaySeconds,
    bool? onboardingCompleted,
    String? themeMode,
    String? timeFormat,
    bool? simpleMode,
    bool? soundEnabled,
    bool? reducedMotion,
    bool? easyModeEnabled,
    Value<String?> easyHelperName = const Value.absent(),
    Value<String?> easyHelperPhone = const Value.absent(),
    bool? easyNotifyHelperOnMissed,
    bool? easyAutoReadAloud,
    bool? scanAskBeforeUpload,
    Value<DateTime?> lastBackupDate = const Value.absent(),
    Value<DateTime?> backupNudgeDismissedAt = const Value.absent(),
  }) => UserSetting(
    id: id ?? this.id,
    ownerName: ownerName ?? this.ownerName,
    dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
    defaultMorningTime: defaultMorningTime ?? this.defaultMorningTime,
    defaultAfternoonTime: defaultAfternoonTime ?? this.defaultAfternoonTime,
    defaultEveningTime: defaultEveningTime ?? this.defaultEveningTime,
    defaultNightTime: defaultNightTime ?? this.defaultNightTime,
    graceWindowMinutes: graceWindowMinutes ?? this.graceWindowMinutes,
    repeatCount: repeatCount ?? this.repeatCount,
    repeatIntervalMinutes: repeatIntervalMinutes ?? this.repeatIntervalMinutes,
    reminderSound: reminderSound ?? this.reminderSound,
    vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
    refillAlertsEnabled: refillAlertsEnabled ?? this.refillAlertsEnabled,
    refillThresholdsDays: refillThresholdsDays ?? this.refillThresholdsDays,
    refillAlertTime: refillAlertTime ?? this.refillAlertTime,
    myPharmacyName: myPharmacyName.present
        ? myPharmacyName.value
        : this.myPharmacyName,
    myPharmacyPhone: myPharmacyPhone.present
        ? myPharmacyPhone.value
        : this.myPharmacyPhone,
    tzChangeMode: tzChangeMode ?? this.tzChangeMode,
    homeTimeZoneId: homeTimeZoneId.present
        ? homeTimeZoneId.value
        : this.homeTimeZoneId,
    lastKnownTimeZoneId: lastKnownTimeZoneId.present
        ? lastKnownTimeZoneId.value
        : this.lastKnownTimeZoneId,
    lockScreenPrivacy: lockScreenPrivacy ?? this.lockScreenPrivacy,
    appLockEnabled: appLockEnabled ?? this.appLockEnabled,
    appLockDelaySeconds: appLockDelaySeconds ?? this.appLockDelaySeconds,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    themeMode: themeMode ?? this.themeMode,
    timeFormat: timeFormat ?? this.timeFormat,
    simpleMode: simpleMode ?? this.simpleMode,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    easyModeEnabled: easyModeEnabled ?? this.easyModeEnabled,
    easyHelperName: easyHelperName.present
        ? easyHelperName.value
        : this.easyHelperName,
    easyHelperPhone: easyHelperPhone.present
        ? easyHelperPhone.value
        : this.easyHelperPhone,
    easyNotifyHelperOnMissed:
        easyNotifyHelperOnMissed ?? this.easyNotifyHelperOnMissed,
    easyAutoReadAloud: easyAutoReadAloud ?? this.easyAutoReadAloud,
    scanAskBeforeUpload: scanAskBeforeUpload ?? this.scanAskBeforeUpload,
    lastBackupDate: lastBackupDate.present
        ? lastBackupDate.value
        : this.lastBackupDate,
    backupNudgeDismissedAt: backupNudgeDismissedAt.present
        ? backupNudgeDismissedAt.value
        : this.backupNudgeDismissedAt,
  );
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      id: data.id.present ? data.id.value : this.id,
      ownerName: data.ownerName.present ? data.ownerName.value : this.ownerName,
      dayStartMinutes: data.dayStartMinutes.present
          ? data.dayStartMinutes.value
          : this.dayStartMinutes,
      defaultMorningTime: data.defaultMorningTime.present
          ? data.defaultMorningTime.value
          : this.defaultMorningTime,
      defaultAfternoonTime: data.defaultAfternoonTime.present
          ? data.defaultAfternoonTime.value
          : this.defaultAfternoonTime,
      defaultEveningTime: data.defaultEveningTime.present
          ? data.defaultEveningTime.value
          : this.defaultEveningTime,
      defaultNightTime: data.defaultNightTime.present
          ? data.defaultNightTime.value
          : this.defaultNightTime,
      graceWindowMinutes: data.graceWindowMinutes.present
          ? data.graceWindowMinutes.value
          : this.graceWindowMinutes,
      repeatCount: data.repeatCount.present
          ? data.repeatCount.value
          : this.repeatCount,
      repeatIntervalMinutes: data.repeatIntervalMinutes.present
          ? data.repeatIntervalMinutes.value
          : this.repeatIntervalMinutes,
      reminderSound: data.reminderSound.present
          ? data.reminderSound.value
          : this.reminderSound,
      vibrateEnabled: data.vibrateEnabled.present
          ? data.vibrateEnabled.value
          : this.vibrateEnabled,
      refillAlertsEnabled: data.refillAlertsEnabled.present
          ? data.refillAlertsEnabled.value
          : this.refillAlertsEnabled,
      refillThresholdsDays: data.refillThresholdsDays.present
          ? data.refillThresholdsDays.value
          : this.refillThresholdsDays,
      refillAlertTime: data.refillAlertTime.present
          ? data.refillAlertTime.value
          : this.refillAlertTime,
      myPharmacyName: data.myPharmacyName.present
          ? data.myPharmacyName.value
          : this.myPharmacyName,
      myPharmacyPhone: data.myPharmacyPhone.present
          ? data.myPharmacyPhone.value
          : this.myPharmacyPhone,
      tzChangeMode: data.tzChangeMode.present
          ? data.tzChangeMode.value
          : this.tzChangeMode,
      homeTimeZoneId: data.homeTimeZoneId.present
          ? data.homeTimeZoneId.value
          : this.homeTimeZoneId,
      lastKnownTimeZoneId: data.lastKnownTimeZoneId.present
          ? data.lastKnownTimeZoneId.value
          : this.lastKnownTimeZoneId,
      lockScreenPrivacy: data.lockScreenPrivacy.present
          ? data.lockScreenPrivacy.value
          : this.lockScreenPrivacy,
      appLockEnabled: data.appLockEnabled.present
          ? data.appLockEnabled.value
          : this.appLockEnabled,
      appLockDelaySeconds: data.appLockDelaySeconds.present
          ? data.appLockDelaySeconds.value
          : this.appLockDelaySeconds,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      timeFormat: data.timeFormat.present
          ? data.timeFormat.value
          : this.timeFormat,
      simpleMode: data.simpleMode.present
          ? data.simpleMode.value
          : this.simpleMode,
      soundEnabled: data.soundEnabled.present
          ? data.soundEnabled.value
          : this.soundEnabled,
      reducedMotion: data.reducedMotion.present
          ? data.reducedMotion.value
          : this.reducedMotion,
      easyModeEnabled: data.easyModeEnabled.present
          ? data.easyModeEnabled.value
          : this.easyModeEnabled,
      easyHelperName: data.easyHelperName.present
          ? data.easyHelperName.value
          : this.easyHelperName,
      easyHelperPhone: data.easyHelperPhone.present
          ? data.easyHelperPhone.value
          : this.easyHelperPhone,
      easyNotifyHelperOnMissed: data.easyNotifyHelperOnMissed.present
          ? data.easyNotifyHelperOnMissed.value
          : this.easyNotifyHelperOnMissed,
      easyAutoReadAloud: data.easyAutoReadAloud.present
          ? data.easyAutoReadAloud.value
          : this.easyAutoReadAloud,
      scanAskBeforeUpload: data.scanAskBeforeUpload.present
          ? data.scanAskBeforeUpload.value
          : this.scanAskBeforeUpload,
      lastBackupDate: data.lastBackupDate.present
          ? data.lastBackupDate.value
          : this.lastBackupDate,
      backupNudgeDismissedAt: data.backupNudgeDismissedAt.present
          ? data.backupNudgeDismissedAt.value
          : this.backupNudgeDismissedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('id: $id, ')
          ..write('ownerName: $ownerName, ')
          ..write('dayStartMinutes: $dayStartMinutes, ')
          ..write('defaultMorningTime: $defaultMorningTime, ')
          ..write('defaultAfternoonTime: $defaultAfternoonTime, ')
          ..write('defaultEveningTime: $defaultEveningTime, ')
          ..write('defaultNightTime: $defaultNightTime, ')
          ..write('graceWindowMinutes: $graceWindowMinutes, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('repeatIntervalMinutes: $repeatIntervalMinutes, ')
          ..write('reminderSound: $reminderSound, ')
          ..write('vibrateEnabled: $vibrateEnabled, ')
          ..write('refillAlertsEnabled: $refillAlertsEnabled, ')
          ..write('refillThresholdsDays: $refillThresholdsDays, ')
          ..write('refillAlertTime: $refillAlertTime, ')
          ..write('myPharmacyName: $myPharmacyName, ')
          ..write('myPharmacyPhone: $myPharmacyPhone, ')
          ..write('tzChangeMode: $tzChangeMode, ')
          ..write('homeTimeZoneId: $homeTimeZoneId, ')
          ..write('lastKnownTimeZoneId: $lastKnownTimeZoneId, ')
          ..write('lockScreenPrivacy: $lockScreenPrivacy, ')
          ..write('appLockEnabled: $appLockEnabled, ')
          ..write('appLockDelaySeconds: $appLockDelaySeconds, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('themeMode: $themeMode, ')
          ..write('timeFormat: $timeFormat, ')
          ..write('simpleMode: $simpleMode, ')
          ..write('soundEnabled: $soundEnabled, ')
          ..write('reducedMotion: $reducedMotion, ')
          ..write('easyModeEnabled: $easyModeEnabled, ')
          ..write('easyHelperName: $easyHelperName, ')
          ..write('easyHelperPhone: $easyHelperPhone, ')
          ..write('easyNotifyHelperOnMissed: $easyNotifyHelperOnMissed, ')
          ..write('easyAutoReadAloud: $easyAutoReadAloud, ')
          ..write('scanAskBeforeUpload: $scanAskBeforeUpload, ')
          ..write('lastBackupDate: $lastBackupDate, ')
          ..write('backupNudgeDismissedAt: $backupNudgeDismissedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerName,
    dayStartMinutes,
    defaultMorningTime,
    defaultAfternoonTime,
    defaultEveningTime,
    defaultNightTime,
    graceWindowMinutes,
    repeatCount,
    repeatIntervalMinutes,
    reminderSound,
    vibrateEnabled,
    refillAlertsEnabled,
    refillThresholdsDays,
    refillAlertTime,
    myPharmacyName,
    myPharmacyPhone,
    tzChangeMode,
    homeTimeZoneId,
    lastKnownTimeZoneId,
    lockScreenPrivacy,
    appLockEnabled,
    appLockDelaySeconds,
    onboardingCompleted,
    themeMode,
    timeFormat,
    simpleMode,
    soundEnabled,
    reducedMotion,
    easyModeEnabled,
    easyHelperName,
    easyHelperPhone,
    easyNotifyHelperOnMissed,
    easyAutoReadAloud,
    scanAskBeforeUpload,
    lastBackupDate,
    backupNudgeDismissedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.id == this.id &&
          other.ownerName == this.ownerName &&
          other.dayStartMinutes == this.dayStartMinutes &&
          other.defaultMorningTime == this.defaultMorningTime &&
          other.defaultAfternoonTime == this.defaultAfternoonTime &&
          other.defaultEveningTime == this.defaultEveningTime &&
          other.defaultNightTime == this.defaultNightTime &&
          other.graceWindowMinutes == this.graceWindowMinutes &&
          other.repeatCount == this.repeatCount &&
          other.repeatIntervalMinutes == this.repeatIntervalMinutes &&
          other.reminderSound == this.reminderSound &&
          other.vibrateEnabled == this.vibrateEnabled &&
          other.refillAlertsEnabled == this.refillAlertsEnabled &&
          other.refillThresholdsDays == this.refillThresholdsDays &&
          other.refillAlertTime == this.refillAlertTime &&
          other.myPharmacyName == this.myPharmacyName &&
          other.myPharmacyPhone == this.myPharmacyPhone &&
          other.tzChangeMode == this.tzChangeMode &&
          other.homeTimeZoneId == this.homeTimeZoneId &&
          other.lastKnownTimeZoneId == this.lastKnownTimeZoneId &&
          other.lockScreenPrivacy == this.lockScreenPrivacy &&
          other.appLockEnabled == this.appLockEnabled &&
          other.appLockDelaySeconds == this.appLockDelaySeconds &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.themeMode == this.themeMode &&
          other.timeFormat == this.timeFormat &&
          other.simpleMode == this.simpleMode &&
          other.soundEnabled == this.soundEnabled &&
          other.reducedMotion == this.reducedMotion &&
          other.easyModeEnabled == this.easyModeEnabled &&
          other.easyHelperName == this.easyHelperName &&
          other.easyHelperPhone == this.easyHelperPhone &&
          other.easyNotifyHelperOnMissed == this.easyNotifyHelperOnMissed &&
          other.easyAutoReadAloud == this.easyAutoReadAloud &&
          other.scanAskBeforeUpload == this.scanAskBeforeUpload &&
          other.lastBackupDate == this.lastBackupDate &&
          other.backupNudgeDismissedAt == this.backupNudgeDismissedAt);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<int> id;
  final Value<String> ownerName;
  final Value<int> dayStartMinutes;
  final Value<String> defaultMorningTime;
  final Value<String> defaultAfternoonTime;
  final Value<String> defaultEveningTime;
  final Value<String> defaultNightTime;
  final Value<int> graceWindowMinutes;
  final Value<int> repeatCount;
  final Value<int> repeatIntervalMinutes;
  final Value<String> reminderSound;
  final Value<bool> vibrateEnabled;
  final Value<bool> refillAlertsEnabled;
  final Value<String> refillThresholdsDays;
  final Value<String> refillAlertTime;
  final Value<String?> myPharmacyName;
  final Value<String?> myPharmacyPhone;
  final Value<String> tzChangeMode;
  final Value<String?> homeTimeZoneId;
  final Value<String?> lastKnownTimeZoneId;
  final Value<bool> lockScreenPrivacy;
  final Value<bool> appLockEnabled;
  final Value<int> appLockDelaySeconds;
  final Value<bool> onboardingCompleted;
  final Value<String> themeMode;
  final Value<String> timeFormat;
  final Value<bool> simpleMode;
  final Value<bool> soundEnabled;
  final Value<bool> reducedMotion;
  final Value<bool> easyModeEnabled;
  final Value<String?> easyHelperName;
  final Value<String?> easyHelperPhone;
  final Value<bool> easyNotifyHelperOnMissed;
  final Value<bool> easyAutoReadAloud;
  final Value<bool> scanAskBeforeUpload;
  final Value<DateTime?> lastBackupDate;
  final Value<DateTime?> backupNudgeDismissedAt;
  const UserSettingsCompanion({
    this.id = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.dayStartMinutes = const Value.absent(),
    this.defaultMorningTime = const Value.absent(),
    this.defaultAfternoonTime = const Value.absent(),
    this.defaultEveningTime = const Value.absent(),
    this.defaultNightTime = const Value.absent(),
    this.graceWindowMinutes = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.repeatIntervalMinutes = const Value.absent(),
    this.reminderSound = const Value.absent(),
    this.vibrateEnabled = const Value.absent(),
    this.refillAlertsEnabled = const Value.absent(),
    this.refillThresholdsDays = const Value.absent(),
    this.refillAlertTime = const Value.absent(),
    this.myPharmacyName = const Value.absent(),
    this.myPharmacyPhone = const Value.absent(),
    this.tzChangeMode = const Value.absent(),
    this.homeTimeZoneId = const Value.absent(),
    this.lastKnownTimeZoneId = const Value.absent(),
    this.lockScreenPrivacy = const Value.absent(),
    this.appLockEnabled = const Value.absent(),
    this.appLockDelaySeconds = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.timeFormat = const Value.absent(),
    this.simpleMode = const Value.absent(),
    this.soundEnabled = const Value.absent(),
    this.reducedMotion = const Value.absent(),
    this.easyModeEnabled = const Value.absent(),
    this.easyHelperName = const Value.absent(),
    this.easyHelperPhone = const Value.absent(),
    this.easyNotifyHelperOnMissed = const Value.absent(),
    this.easyAutoReadAloud = const Value.absent(),
    this.scanAskBeforeUpload = const Value.absent(),
    this.lastBackupDate = const Value.absent(),
    this.backupNudgeDismissedAt = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.dayStartMinutes = const Value.absent(),
    this.defaultMorningTime = const Value.absent(),
    this.defaultAfternoonTime = const Value.absent(),
    this.defaultEveningTime = const Value.absent(),
    this.defaultNightTime = const Value.absent(),
    this.graceWindowMinutes = const Value.absent(),
    this.repeatCount = const Value.absent(),
    this.repeatIntervalMinutes = const Value.absent(),
    this.reminderSound = const Value.absent(),
    this.vibrateEnabled = const Value.absent(),
    this.refillAlertsEnabled = const Value.absent(),
    this.refillThresholdsDays = const Value.absent(),
    this.refillAlertTime = const Value.absent(),
    this.myPharmacyName = const Value.absent(),
    this.myPharmacyPhone = const Value.absent(),
    this.tzChangeMode = const Value.absent(),
    this.homeTimeZoneId = const Value.absent(),
    this.lastKnownTimeZoneId = const Value.absent(),
    this.lockScreenPrivacy = const Value.absent(),
    this.appLockEnabled = const Value.absent(),
    this.appLockDelaySeconds = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.timeFormat = const Value.absent(),
    this.simpleMode = const Value.absent(),
    this.soundEnabled = const Value.absent(),
    this.reducedMotion = const Value.absent(),
    this.easyModeEnabled = const Value.absent(),
    this.easyHelperName = const Value.absent(),
    this.easyHelperPhone = const Value.absent(),
    this.easyNotifyHelperOnMissed = const Value.absent(),
    this.easyAutoReadAloud = const Value.absent(),
    this.scanAskBeforeUpload = const Value.absent(),
    this.lastBackupDate = const Value.absent(),
    this.backupNudgeDismissedAt = const Value.absent(),
  });
  static Insertable<UserSetting> custom({
    Expression<int>? id,
    Expression<String>? ownerName,
    Expression<int>? dayStartMinutes,
    Expression<String>? defaultMorningTime,
    Expression<String>? defaultAfternoonTime,
    Expression<String>? defaultEveningTime,
    Expression<String>? defaultNightTime,
    Expression<int>? graceWindowMinutes,
    Expression<int>? repeatCount,
    Expression<int>? repeatIntervalMinutes,
    Expression<String>? reminderSound,
    Expression<bool>? vibrateEnabled,
    Expression<bool>? refillAlertsEnabled,
    Expression<String>? refillThresholdsDays,
    Expression<String>? refillAlertTime,
    Expression<String>? myPharmacyName,
    Expression<String>? myPharmacyPhone,
    Expression<String>? tzChangeMode,
    Expression<String>? homeTimeZoneId,
    Expression<String>? lastKnownTimeZoneId,
    Expression<bool>? lockScreenPrivacy,
    Expression<bool>? appLockEnabled,
    Expression<int>? appLockDelaySeconds,
    Expression<bool>? onboardingCompleted,
    Expression<String>? themeMode,
    Expression<String>? timeFormat,
    Expression<bool>? simpleMode,
    Expression<bool>? soundEnabled,
    Expression<bool>? reducedMotion,
    Expression<bool>? easyModeEnabled,
    Expression<String>? easyHelperName,
    Expression<String>? easyHelperPhone,
    Expression<bool>? easyNotifyHelperOnMissed,
    Expression<bool>? easyAutoReadAloud,
    Expression<bool>? scanAskBeforeUpload,
    Expression<DateTime>? lastBackupDate,
    Expression<DateTime>? backupNudgeDismissedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerName != null) 'owner_name': ownerName,
      if (dayStartMinutes != null) 'day_start_minutes': dayStartMinutes,
      if (defaultMorningTime != null)
        'default_morning_time': defaultMorningTime,
      if (defaultAfternoonTime != null)
        'default_afternoon_time': defaultAfternoonTime,
      if (defaultEveningTime != null)
        'default_evening_time': defaultEveningTime,
      if (defaultNightTime != null) 'default_night_time': defaultNightTime,
      if (graceWindowMinutes != null)
        'grace_window_minutes': graceWindowMinutes,
      if (repeatCount != null) 'repeat_count': repeatCount,
      if (repeatIntervalMinutes != null)
        'repeat_interval_minutes': repeatIntervalMinutes,
      if (reminderSound != null) 'reminder_sound': reminderSound,
      if (vibrateEnabled != null) 'vibrate_enabled': vibrateEnabled,
      if (refillAlertsEnabled != null)
        'refill_alerts_enabled': refillAlertsEnabled,
      if (refillThresholdsDays != null)
        'refill_thresholds_days': refillThresholdsDays,
      if (refillAlertTime != null) 'refill_alert_time': refillAlertTime,
      if (myPharmacyName != null) 'my_pharmacy_name': myPharmacyName,
      if (myPharmacyPhone != null) 'my_pharmacy_phone': myPharmacyPhone,
      if (tzChangeMode != null) 'tz_change_mode': tzChangeMode,
      if (homeTimeZoneId != null) 'home_time_zone_id': homeTimeZoneId,
      if (lastKnownTimeZoneId != null)
        'last_known_time_zone_id': lastKnownTimeZoneId,
      if (lockScreenPrivacy != null) 'lock_screen_privacy': lockScreenPrivacy,
      if (appLockEnabled != null) 'app_lock_enabled': appLockEnabled,
      if (appLockDelaySeconds != null)
        'app_lock_delay_seconds': appLockDelaySeconds,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (themeMode != null) 'theme_mode': themeMode,
      if (timeFormat != null) 'time_format': timeFormat,
      if (simpleMode != null) 'simple_mode': simpleMode,
      if (soundEnabled != null) 'sound_enabled': soundEnabled,
      if (reducedMotion != null) 'reduced_motion': reducedMotion,
      if (easyModeEnabled != null) 'easy_mode_enabled': easyModeEnabled,
      if (easyHelperName != null) 'easy_helper_name': easyHelperName,
      if (easyHelperPhone != null) 'easy_helper_phone': easyHelperPhone,
      if (easyNotifyHelperOnMissed != null)
        'easy_notify_helper_on_missed': easyNotifyHelperOnMissed,
      if (easyAutoReadAloud != null) 'easy_auto_read_aloud': easyAutoReadAloud,
      if (scanAskBeforeUpload != null)
        'scan_ask_before_upload': scanAskBeforeUpload,
      if (lastBackupDate != null) 'last_backup_date': lastBackupDate,
      if (backupNudgeDismissedAt != null)
        'backup_nudge_dismissed_at': backupNudgeDismissedAt,
    });
  }

  UserSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerName,
    Value<int>? dayStartMinutes,
    Value<String>? defaultMorningTime,
    Value<String>? defaultAfternoonTime,
    Value<String>? defaultEveningTime,
    Value<String>? defaultNightTime,
    Value<int>? graceWindowMinutes,
    Value<int>? repeatCount,
    Value<int>? repeatIntervalMinutes,
    Value<String>? reminderSound,
    Value<bool>? vibrateEnabled,
    Value<bool>? refillAlertsEnabled,
    Value<String>? refillThresholdsDays,
    Value<String>? refillAlertTime,
    Value<String?>? myPharmacyName,
    Value<String?>? myPharmacyPhone,
    Value<String>? tzChangeMode,
    Value<String?>? homeTimeZoneId,
    Value<String?>? lastKnownTimeZoneId,
    Value<bool>? lockScreenPrivacy,
    Value<bool>? appLockEnabled,
    Value<int>? appLockDelaySeconds,
    Value<bool>? onboardingCompleted,
    Value<String>? themeMode,
    Value<String>? timeFormat,
    Value<bool>? simpleMode,
    Value<bool>? soundEnabled,
    Value<bool>? reducedMotion,
    Value<bool>? easyModeEnabled,
    Value<String?>? easyHelperName,
    Value<String?>? easyHelperPhone,
    Value<bool>? easyNotifyHelperOnMissed,
    Value<bool>? easyAutoReadAloud,
    Value<bool>? scanAskBeforeUpload,
    Value<DateTime?>? lastBackupDate,
    Value<DateTime?>? backupNudgeDismissedAt,
  }) {
    return UserSettingsCompanion(
      id: id ?? this.id,
      ownerName: ownerName ?? this.ownerName,
      dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
      defaultMorningTime: defaultMorningTime ?? this.defaultMorningTime,
      defaultAfternoonTime: defaultAfternoonTime ?? this.defaultAfternoonTime,
      defaultEveningTime: defaultEveningTime ?? this.defaultEveningTime,
      defaultNightTime: defaultNightTime ?? this.defaultNightTime,
      graceWindowMinutes: graceWindowMinutes ?? this.graceWindowMinutes,
      repeatCount: repeatCount ?? this.repeatCount,
      repeatIntervalMinutes:
          repeatIntervalMinutes ?? this.repeatIntervalMinutes,
      reminderSound: reminderSound ?? this.reminderSound,
      vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
      refillAlertsEnabled: refillAlertsEnabled ?? this.refillAlertsEnabled,
      refillThresholdsDays: refillThresholdsDays ?? this.refillThresholdsDays,
      refillAlertTime: refillAlertTime ?? this.refillAlertTime,
      myPharmacyName: myPharmacyName ?? this.myPharmacyName,
      myPharmacyPhone: myPharmacyPhone ?? this.myPharmacyPhone,
      tzChangeMode: tzChangeMode ?? this.tzChangeMode,
      homeTimeZoneId: homeTimeZoneId ?? this.homeTimeZoneId,
      lastKnownTimeZoneId: lastKnownTimeZoneId ?? this.lastKnownTimeZoneId,
      lockScreenPrivacy: lockScreenPrivacy ?? this.lockScreenPrivacy,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      appLockDelaySeconds: appLockDelaySeconds ?? this.appLockDelaySeconds,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      themeMode: themeMode ?? this.themeMode,
      timeFormat: timeFormat ?? this.timeFormat,
      simpleMode: simpleMode ?? this.simpleMode,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      easyModeEnabled: easyModeEnabled ?? this.easyModeEnabled,
      easyHelperName: easyHelperName ?? this.easyHelperName,
      easyHelperPhone: easyHelperPhone ?? this.easyHelperPhone,
      easyNotifyHelperOnMissed:
          easyNotifyHelperOnMissed ?? this.easyNotifyHelperOnMissed,
      easyAutoReadAloud: easyAutoReadAloud ?? this.easyAutoReadAloud,
      scanAskBeforeUpload: scanAskBeforeUpload ?? this.scanAskBeforeUpload,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
      backupNudgeDismissedAt:
          backupNudgeDismissedAt ?? this.backupNudgeDismissedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ownerName.present) {
      map['owner_name'] = Variable<String>(ownerName.value);
    }
    if (dayStartMinutes.present) {
      map['day_start_minutes'] = Variable<int>(dayStartMinutes.value);
    }
    if (defaultMorningTime.present) {
      map['default_morning_time'] = Variable<String>(defaultMorningTime.value);
    }
    if (defaultAfternoonTime.present) {
      map['default_afternoon_time'] = Variable<String>(
        defaultAfternoonTime.value,
      );
    }
    if (defaultEveningTime.present) {
      map['default_evening_time'] = Variable<String>(defaultEveningTime.value);
    }
    if (defaultNightTime.present) {
      map['default_night_time'] = Variable<String>(defaultNightTime.value);
    }
    if (graceWindowMinutes.present) {
      map['grace_window_minutes'] = Variable<int>(graceWindowMinutes.value);
    }
    if (repeatCount.present) {
      map['repeat_count'] = Variable<int>(repeatCount.value);
    }
    if (repeatIntervalMinutes.present) {
      map['repeat_interval_minutes'] = Variable<int>(
        repeatIntervalMinutes.value,
      );
    }
    if (reminderSound.present) {
      map['reminder_sound'] = Variable<String>(reminderSound.value);
    }
    if (vibrateEnabled.present) {
      map['vibrate_enabled'] = Variable<bool>(vibrateEnabled.value);
    }
    if (refillAlertsEnabled.present) {
      map['refill_alerts_enabled'] = Variable<bool>(refillAlertsEnabled.value);
    }
    if (refillThresholdsDays.present) {
      map['refill_thresholds_days'] = Variable<String>(
        refillThresholdsDays.value,
      );
    }
    if (refillAlertTime.present) {
      map['refill_alert_time'] = Variable<String>(refillAlertTime.value);
    }
    if (myPharmacyName.present) {
      map['my_pharmacy_name'] = Variable<String>(myPharmacyName.value);
    }
    if (myPharmacyPhone.present) {
      map['my_pharmacy_phone'] = Variable<String>(myPharmacyPhone.value);
    }
    if (tzChangeMode.present) {
      map['tz_change_mode'] = Variable<String>(tzChangeMode.value);
    }
    if (homeTimeZoneId.present) {
      map['home_time_zone_id'] = Variable<String>(homeTimeZoneId.value);
    }
    if (lastKnownTimeZoneId.present) {
      map['last_known_time_zone_id'] = Variable<String>(
        lastKnownTimeZoneId.value,
      );
    }
    if (lockScreenPrivacy.present) {
      map['lock_screen_privacy'] = Variable<bool>(lockScreenPrivacy.value);
    }
    if (appLockEnabled.present) {
      map['app_lock_enabled'] = Variable<bool>(appLockEnabled.value);
    }
    if (appLockDelaySeconds.present) {
      map['app_lock_delay_seconds'] = Variable<int>(appLockDelaySeconds.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (timeFormat.present) {
      map['time_format'] = Variable<String>(timeFormat.value);
    }
    if (simpleMode.present) {
      map['simple_mode'] = Variable<bool>(simpleMode.value);
    }
    if (soundEnabled.present) {
      map['sound_enabled'] = Variable<bool>(soundEnabled.value);
    }
    if (reducedMotion.present) {
      map['reduced_motion'] = Variable<bool>(reducedMotion.value);
    }
    if (easyModeEnabled.present) {
      map['easy_mode_enabled'] = Variable<bool>(easyModeEnabled.value);
    }
    if (easyHelperName.present) {
      map['easy_helper_name'] = Variable<String>(easyHelperName.value);
    }
    if (easyHelperPhone.present) {
      map['easy_helper_phone'] = Variable<String>(easyHelperPhone.value);
    }
    if (easyNotifyHelperOnMissed.present) {
      map['easy_notify_helper_on_missed'] = Variable<bool>(
        easyNotifyHelperOnMissed.value,
      );
    }
    if (easyAutoReadAloud.present) {
      map['easy_auto_read_aloud'] = Variable<bool>(easyAutoReadAloud.value);
    }
    if (scanAskBeforeUpload.present) {
      map['scan_ask_before_upload'] = Variable<bool>(scanAskBeforeUpload.value);
    }
    if (lastBackupDate.present) {
      map['last_backup_date'] = Variable<DateTime>(lastBackupDate.value);
    }
    if (backupNudgeDismissedAt.present) {
      map['backup_nudge_dismissed_at'] = Variable<DateTime>(
        backupNudgeDismissedAt.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('id: $id, ')
          ..write('ownerName: $ownerName, ')
          ..write('dayStartMinutes: $dayStartMinutes, ')
          ..write('defaultMorningTime: $defaultMorningTime, ')
          ..write('defaultAfternoonTime: $defaultAfternoonTime, ')
          ..write('defaultEveningTime: $defaultEveningTime, ')
          ..write('defaultNightTime: $defaultNightTime, ')
          ..write('graceWindowMinutes: $graceWindowMinutes, ')
          ..write('repeatCount: $repeatCount, ')
          ..write('repeatIntervalMinutes: $repeatIntervalMinutes, ')
          ..write('reminderSound: $reminderSound, ')
          ..write('vibrateEnabled: $vibrateEnabled, ')
          ..write('refillAlertsEnabled: $refillAlertsEnabled, ')
          ..write('refillThresholdsDays: $refillThresholdsDays, ')
          ..write('refillAlertTime: $refillAlertTime, ')
          ..write('myPharmacyName: $myPharmacyName, ')
          ..write('myPharmacyPhone: $myPharmacyPhone, ')
          ..write('tzChangeMode: $tzChangeMode, ')
          ..write('homeTimeZoneId: $homeTimeZoneId, ')
          ..write('lastKnownTimeZoneId: $lastKnownTimeZoneId, ')
          ..write('lockScreenPrivacy: $lockScreenPrivacy, ')
          ..write('appLockEnabled: $appLockEnabled, ')
          ..write('appLockDelaySeconds: $appLockDelaySeconds, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('themeMode: $themeMode, ')
          ..write('timeFormat: $timeFormat, ')
          ..write('simpleMode: $simpleMode, ')
          ..write('soundEnabled: $soundEnabled, ')
          ..write('reducedMotion: $reducedMotion, ')
          ..write('easyModeEnabled: $easyModeEnabled, ')
          ..write('easyHelperName: $easyHelperName, ')
          ..write('easyHelperPhone: $easyHelperPhone, ')
          ..write('easyNotifyHelperOnMissed: $easyNotifyHelperOnMissed, ')
          ..write('easyAutoReadAloud: $easyAutoReadAloud, ')
          ..write('scanAskBeforeUpload: $scanAskBeforeUpload, ')
          ..write('lastBackupDate: $lastBackupDate, ')
          ..write('backupNudgeDismissedAt: $backupNudgeDismissedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PersonsTable persons = $PersonsTable(this);
  late final $MedicinesTable medicines = $MedicinesTable(this);
  late final $SchedulesTable schedules = $SchedulesTable(this);
  late final $DoseEventsTable doseEvents = $DoseEventsTable(this);
  late final $AsNeededLogsTable asNeededLogs = $AsNeededLogsTable(this);
  late final $UserSettingsTable userSettings = $UserSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    persons,
    medicines,
    schedules,
    doseEvents,
    asNeededLogs,
    userSettings,
  ];
}

typedef $$PersonsTableCreateCompanionBuilder =
    PersonsCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> avatar,
      Value<bool> isOwner,
      Value<String?> filledUntilDate,
      Value<DateTime?> weekRefillReminderAt,
      Value<int> followUpSlotMask,
      Value<DateTime> createdAt,
    });
typedef $$PersonsTableUpdateCompanionBuilder =
    PersonsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> avatar,
      Value<bool> isOwner,
      Value<String?> filledUntilDate,
      Value<DateTime?> weekRefillReminderAt,
      Value<int> followUpSlotMask,
      Value<DateTime> createdAt,
    });

final class $$PersonsTableReferences
    extends BaseReferences<_$AppDatabase, $PersonsTable, Person> {
  $$PersonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MedicinesTable, List<Medicine>>
  _medicinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.medicines,
    aliasName: 'persons__id__medicines__person_id',
  );

  $$MedicinesTableProcessedTableManager get medicinesRefs {
    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SchedulesTable, List<Schedule>>
  _schedulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.schedules,
    aliasName: 'persons__id__schedules__person_id',
  );

  $$SchedulesTableProcessedTableManager get schedulesRefs {
    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_schedulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DoseEventsTable, List<DoseEvent>>
  _doseEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doseEvents,
    aliasName: 'persons__id__dose_events__person_id',
  );

  $$DoseEventsTableProcessedTableManager get doseEventsRefs {
    final manager = $$DoseEventsTableTableManager(
      $_db,
      $_db.doseEvents,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AsNeededLogsTable, List<AsNeededLog>>
  _asNeededLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asNeededLogs,
    aliasName: 'persons__id__as_needed_logs__person_id',
  );

  $$AsNeededLogsTableProcessedTableManager get asNeededLogsRefs {
    final manager = $$AsNeededLogsTableTableManager(
      $_db,
      $_db.asNeededLogs,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_asNeededLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PersonsTableFilterComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOwner => $composableBuilder(
    column: $table.isOwner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filledUntilDate => $composableBuilder(
    column: $table.filledUntilDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get weekRefillReminderAt => $composableBuilder(
    column: $table.weekRefillReminderAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get followUpSlotMask => $composableBuilder(
    column: $table.followUpSlotMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> medicinesRefs(
    Expression<bool> Function($$MedicinesTableFilterComposer f) f,
  ) {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> schedulesRefs(
    Expression<bool> Function($$SchedulesTableFilterComposer f) f,
  ) {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> doseEventsRefs(
    Expression<bool> Function($$DoseEventsTableFilterComposer f) f,
  ) {
    final $$DoseEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseEvents,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseEventsTableFilterComposer(
            $db: $db,
            $table: $db.doseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asNeededLogsRefs(
    Expression<bool> Function($$AsNeededLogsTableFilterComposer f) f,
  ) {
    final $$AsNeededLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededLogs,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededLogsTableFilterComposer(
            $db: $db,
            $table: $db.asNeededLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonsTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOwner => $composableBuilder(
    column: $table.isOwner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filledUntilDate => $composableBuilder(
    column: $table.filledUntilDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get weekRefillReminderAt => $composableBuilder(
    column: $table.weekRefillReminderAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get followUpSlotMask => $composableBuilder(
    column: $table.followUpSlotMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonsTable> {
  $$PersonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<bool> get isOwner =>
      $composableBuilder(column: $table.isOwner, builder: (column) => column);

  GeneratedColumn<String> get filledUntilDate => $composableBuilder(
    column: $table.filledUntilDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get weekRefillReminderAt => $composableBuilder(
    column: $table.weekRefillReminderAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get followUpSlotMask => $composableBuilder(
    column: $table.followUpSlotMask,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> medicinesRefs<T extends Object>(
    Expression<T> Function($$MedicinesTableAnnotationComposer a) f,
  ) {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> schedulesRefs<T extends Object>(
    Expression<T> Function($$SchedulesTableAnnotationComposer a) f,
  ) {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> doseEventsRefs<T extends Object>(
    Expression<T> Function($$DoseEventsTableAnnotationComposer a) f,
  ) {
    final $$DoseEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseEvents,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.doseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asNeededLogsRefs<T extends Object>(
    Expression<T> Function($$AsNeededLogsTableAnnotationComposer a) f,
  ) {
    final $$AsNeededLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededLogs,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.asNeededLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonsTable,
          Person,
          $$PersonsTableFilterComposer,
          $$PersonsTableOrderingComposer,
          $$PersonsTableAnnotationComposer,
          $$PersonsTableCreateCompanionBuilder,
          $$PersonsTableUpdateCompanionBuilder,
          (Person, $$PersonsTableReferences),
          Person,
          PrefetchHooks Function({
            bool medicinesRefs,
            bool schedulesRefs,
            bool doseEventsRefs,
            bool asNeededLogsRefs,
          })
        > {
  $$PersonsTableTableManager(_$AppDatabase db, $PersonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<bool> isOwner = const Value.absent(),
                Value<String?> filledUntilDate = const Value.absent(),
                Value<DateTime?> weekRefillReminderAt = const Value.absent(),
                Value<int> followUpSlotMask = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PersonsCompanion(
                id: id,
                name: name,
                avatar: avatar,
                isOwner: isOwner,
                filledUntilDate: filledUntilDate,
                weekRefillReminderAt: weekRefillReminderAt,
                followUpSlotMask: followUpSlotMask,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> avatar = const Value.absent(),
                Value<bool> isOwner = const Value.absent(),
                Value<String?> filledUntilDate = const Value.absent(),
                Value<DateTime?> weekRefillReminderAt = const Value.absent(),
                Value<int> followUpSlotMask = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PersonsCompanion.insert(
                id: id,
                name: name,
                avatar: avatar,
                isOwner: isOwner,
                filledUntilDate: filledUntilDate,
                weekRefillReminderAt: weekRefillReminderAt,
                followUpSlotMask: followUpSlotMask,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PersonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                medicinesRefs = false,
                schedulesRefs = false,
                doseEventsRefs = false,
                asNeededLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicinesRefs) db.medicines,
                    if (schedulesRefs) db.schedules,
                    if (doseEventsRefs) db.doseEvents,
                    if (asNeededLogsRefs) db.asNeededLogs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (medicinesRefs)
                        await $_getPrefetchedData<
                          Person,
                          $PersonsTable,
                          Medicine
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._medicinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).medicinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (schedulesRefs)
                        await $_getPrefetchedData<
                          Person,
                          $PersonsTable,
                          Schedule
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._schedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).schedulesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (doseEventsRefs)
                        await $_getPrefetchedData<
                          Person,
                          $PersonsTable,
                          DoseEvent
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._doseEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).doseEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (asNeededLogsRefs)
                        await $_getPrefetchedData<
                          Person,
                          $PersonsTable,
                          AsNeededLog
                        >(
                          currentTable: table,
                          referencedTable: $$PersonsTableReferences
                              ._asNeededLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonsTableReferences(
                                db,
                                table,
                                p0,
                              ).asNeededLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PersonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonsTable,
      Person,
      $$PersonsTableFilterComposer,
      $$PersonsTableOrderingComposer,
      $$PersonsTableAnnotationComposer,
      $$PersonsTableCreateCompanionBuilder,
      $$PersonsTableUpdateCompanionBuilder,
      (Person, $$PersonsTableReferences),
      Person,
      PrefetchHooks Function({
        bool medicinesRefs,
        bool schedulesRefs,
        bool doseEventsRefs,
        bool asNeededLogsRefs,
      })
    >;
typedef $$MedicinesTableCreateCompanionBuilder =
    MedicinesCompanion Function({
      Value<int> id,
      required int personId,
      required String name,
      required String strength,
      required String genericName,
      required String colorHex,
      required String shape,
      Value<double> doseAmount,
      Value<String> unit,
      Value<bool> isAsNeeded,
      Value<int?> minGapHours,
      Value<int?> maxDosesPerDay,
      Value<String> instructions,
      Value<double> stockCount,
      Value<String> status,
      Value<DateTime?> pausedUntil,
      Value<String?> previousStatus,
      Value<bool> keepHomeTime,
      Value<String?> homeTimeZoneId,
      Value<int?> refillThresholdDays,
      Value<int?> lastRefillAlertThreshold,
      Value<bool> zeroStockAlertSent,
      Value<DateTime?> refillSnoozedUntil,
      Value<DateTime> createdAt,
    });
typedef $$MedicinesTableUpdateCompanionBuilder =
    MedicinesCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<String> name,
      Value<String> strength,
      Value<String> genericName,
      Value<String> colorHex,
      Value<String> shape,
      Value<double> doseAmount,
      Value<String> unit,
      Value<bool> isAsNeeded,
      Value<int?> minGapHours,
      Value<int?> maxDosesPerDay,
      Value<String> instructions,
      Value<double> stockCount,
      Value<String> status,
      Value<DateTime?> pausedUntil,
      Value<String?> previousStatus,
      Value<bool> keepHomeTime,
      Value<String?> homeTimeZoneId,
      Value<int?> refillThresholdDays,
      Value<int?> lastRefillAlertThreshold,
      Value<bool> zeroStockAlertSent,
      Value<DateTime?> refillSnoozedUntil,
      Value<DateTime> createdAt,
    });

final class $$MedicinesTableReferences
    extends BaseReferences<_$AppDatabase, $MedicinesTable, Medicine> {
  $$MedicinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('medicines__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SchedulesTable, List<Schedule>>
  _schedulesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.schedules,
    aliasName: 'medicines__id__schedules__medicine_id',
  );

  $$SchedulesTableProcessedTableManager get schedulesRefs {
    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_schedulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DoseEventsTable, List<DoseEvent>>
  _doseEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doseEvents,
    aliasName: 'medicines__id__dose_events__medicine_id',
  );

  $$DoseEventsTableProcessedTableManager get doseEventsRefs {
    final manager = $$DoseEventsTableTableManager(
      $_db,
      $_db.doseEvents,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AsNeededLogsTable, List<AsNeededLog>>
  _asNeededLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.asNeededLogs,
    aliasName: 'medicines__id__as_needed_logs__medicine_id',
  );

  $$AsNeededLogsTableProcessedTableManager get asNeededLogsRefs {
    final manager = $$AsNeededLogsTableTableManager(
      $_db,
      $_db.asNeededLogs,
    ).filter((f) => f.medicineId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_asNeededLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicinesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genericName => $composableBuilder(
    column: $table.genericName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAsNeeded => $composableBuilder(
    column: $table.isAsNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minGapHours => $composableBuilder(
    column: $table.minGapHours,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxDosesPerDay => $composableBuilder(
    column: $table.maxDosesPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stockCount => $composableBuilder(
    column: $table.stockCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get keepHomeTime => $composableBuilder(
    column: $table.keepHomeTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homeTimeZoneId => $composableBuilder(
    column: $table.homeTimeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refillThresholdDays => $composableBuilder(
    column: $table.refillThresholdDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastRefillAlertThreshold => $composableBuilder(
    column: $table.lastRefillAlertThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get zeroStockAlertSent => $composableBuilder(
    column: $table.zeroStockAlertSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get refillSnoozedUntil => $composableBuilder(
    column: $table.refillSnoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> schedulesRefs(
    Expression<bool> Function($$SchedulesTableFilterComposer f) f,
  ) {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> doseEventsRefs(
    Expression<bool> Function($$DoseEventsTableFilterComposer f) f,
  ) {
    final $$DoseEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseEvents,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseEventsTableFilterComposer(
            $db: $db,
            $table: $db.doseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> asNeededLogsRefs(
    Expression<bool> Function($$AsNeededLogsTableFilterComposer f) f,
  ) {
    final $$AsNeededLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededLogs,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededLogsTableFilterComposer(
            $db: $db,
            $table: $db.asNeededLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicinesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strength => $composableBuilder(
    column: $table.strength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genericName => $composableBuilder(
    column: $table.genericName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAsNeeded => $composableBuilder(
    column: $table.isAsNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minGapHours => $composableBuilder(
    column: $table.minGapHours,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxDosesPerDay => $composableBuilder(
    column: $table.maxDosesPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stockCount => $composableBuilder(
    column: $table.stockCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get keepHomeTime => $composableBuilder(
    column: $table.keepHomeTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homeTimeZoneId => $composableBuilder(
    column: $table.homeTimeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refillThresholdDays => $composableBuilder(
    column: $table.refillThresholdDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastRefillAlertThreshold => $composableBuilder(
    column: $table.lastRefillAlertThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get zeroStockAlertSent => $composableBuilder(
    column: $table.zeroStockAlertSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get refillSnoozedUntil => $composableBuilder(
    column: $table.refillSnoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MedicinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get strength =>
      $composableBuilder(column: $table.strength, builder: (column) => column);

  GeneratedColumn<String> get genericName => $composableBuilder(
    column: $table.genericName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get shape =>
      $composableBuilder(column: $table.shape, builder: (column) => column);

  GeneratedColumn<double> get doseAmount => $composableBuilder(
    column: $table.doseAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<bool> get isAsNeeded => $composableBuilder(
    column: $table.isAsNeeded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minGapHours => $composableBuilder(
    column: $table.minGapHours,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxDosesPerDay => $composableBuilder(
    column: $table.maxDosesPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stockCount => $composableBuilder(
    column: $table.stockCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get pausedUntil => $composableBuilder(
    column: $table.pausedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get keepHomeTime => $composableBuilder(
    column: $table.keepHomeTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get homeTimeZoneId => $composableBuilder(
    column: $table.homeTimeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refillThresholdDays => $composableBuilder(
    column: $table.refillThresholdDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastRefillAlertThreshold => $composableBuilder(
    column: $table.lastRefillAlertThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get zeroStockAlertSent => $composableBuilder(
    column: $table.zeroStockAlertSent,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get refillSnoozedUntil => $composableBuilder(
    column: $table.refillSnoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> schedulesRefs<T extends Object>(
    Expression<T> Function($$SchedulesTableAnnotationComposer a) f,
  ) {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> doseEventsRefs<T extends Object>(
    Expression<T> Function($$DoseEventsTableAnnotationComposer a) f,
  ) {
    final $$DoseEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseEvents,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.doseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> asNeededLogsRefs<T extends Object>(
    Expression<T> Function($$AsNeededLogsTableAnnotationComposer a) f,
  ) {
    final $$AsNeededLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.asNeededLogs,
      getReferencedColumn: (t) => t.medicineId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AsNeededLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.asNeededLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicinesTable,
          Medicine,
          $$MedicinesTableFilterComposer,
          $$MedicinesTableOrderingComposer,
          $$MedicinesTableAnnotationComposer,
          $$MedicinesTableCreateCompanionBuilder,
          $$MedicinesTableUpdateCompanionBuilder,
          (Medicine, $$MedicinesTableReferences),
          Medicine,
          PrefetchHooks Function({
            bool personId,
            bool schedulesRefs,
            bool doseEventsRefs,
            bool asNeededLogsRefs,
          })
        > {
  $$MedicinesTableTableManager(_$AppDatabase db, $MedicinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> strength = const Value.absent(),
                Value<String> genericName = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<String> shape = const Value.absent(),
                Value<double> doseAmount = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<bool> isAsNeeded = const Value.absent(),
                Value<int?> minGapHours = const Value.absent(),
                Value<int?> maxDosesPerDay = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<double> stockCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> pausedUntil = const Value.absent(),
                Value<String?> previousStatus = const Value.absent(),
                Value<bool> keepHomeTime = const Value.absent(),
                Value<String?> homeTimeZoneId = const Value.absent(),
                Value<int?> refillThresholdDays = const Value.absent(),
                Value<int?> lastRefillAlertThreshold = const Value.absent(),
                Value<bool> zeroStockAlertSent = const Value.absent(),
                Value<DateTime?> refillSnoozedUntil = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MedicinesCompanion(
                id: id,
                personId: personId,
                name: name,
                strength: strength,
                genericName: genericName,
                colorHex: colorHex,
                shape: shape,
                doseAmount: doseAmount,
                unit: unit,
                isAsNeeded: isAsNeeded,
                minGapHours: minGapHours,
                maxDosesPerDay: maxDosesPerDay,
                instructions: instructions,
                stockCount: stockCount,
                status: status,
                pausedUntil: pausedUntil,
                previousStatus: previousStatus,
                keepHomeTime: keepHomeTime,
                homeTimeZoneId: homeTimeZoneId,
                refillThresholdDays: refillThresholdDays,
                lastRefillAlertThreshold: lastRefillAlertThreshold,
                zeroStockAlertSent: zeroStockAlertSent,
                refillSnoozedUntil: refillSnoozedUntil,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                required String name,
                required String strength,
                required String genericName,
                required String colorHex,
                required String shape,
                Value<double> doseAmount = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<bool> isAsNeeded = const Value.absent(),
                Value<int?> minGapHours = const Value.absent(),
                Value<int?> maxDosesPerDay = const Value.absent(),
                Value<String> instructions = const Value.absent(),
                Value<double> stockCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> pausedUntil = const Value.absent(),
                Value<String?> previousStatus = const Value.absent(),
                Value<bool> keepHomeTime = const Value.absent(),
                Value<String?> homeTimeZoneId = const Value.absent(),
                Value<int?> refillThresholdDays = const Value.absent(),
                Value<int?> lastRefillAlertThreshold = const Value.absent(),
                Value<bool> zeroStockAlertSent = const Value.absent(),
                Value<DateTime?> refillSnoozedUntil = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MedicinesCompanion.insert(
                id: id,
                personId: personId,
                name: name,
                strength: strength,
                genericName: genericName,
                colorHex: colorHex,
                shape: shape,
                doseAmount: doseAmount,
                unit: unit,
                isAsNeeded: isAsNeeded,
                minGapHours: minGapHours,
                maxDosesPerDay: maxDosesPerDay,
                instructions: instructions,
                stockCount: stockCount,
                status: status,
                pausedUntil: pausedUntil,
                previousStatus: previousStatus,
                keepHomeTime: keepHomeTime,
                homeTimeZoneId: homeTimeZoneId,
                refillThresholdDays: refillThresholdDays,
                lastRefillAlertThreshold: lastRefillAlertThreshold,
                zeroStockAlertSent: zeroStockAlertSent,
                refillSnoozedUntil: refillSnoozedUntil,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MedicinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                personId = false,
                schedulesRefs = false,
                doseEventsRefs = false,
                asNeededLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (schedulesRefs) db.schedules,
                    if (doseEventsRefs) db.doseEvents,
                    if (asNeededLogsRefs) db.asNeededLogs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (personId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.personId,
                                    referencedTable: $$MedicinesTableReferences
                                        ._personIdTable(db),
                                    referencedColumn: $$MedicinesTableReferences
                                        ._personIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (schedulesRefs)
                        await $_getPrefetchedData<
                          Medicine,
                          $MedicinesTable,
                          Schedule
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._schedulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).schedulesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.medicineId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (doseEventsRefs)
                        await $_getPrefetchedData<
                          Medicine,
                          $MedicinesTable,
                          DoseEvent
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._doseEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).doseEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.medicineId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (asNeededLogsRefs)
                        await $_getPrefetchedData<
                          Medicine,
                          $MedicinesTable,
                          AsNeededLog
                        >(
                          currentTable: table,
                          referencedTable: $$MedicinesTableReferences
                              ._asNeededLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MedicinesTableReferences(
                                db,
                                table,
                                p0,
                              ).asNeededLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.medicineId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MedicinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicinesTable,
      Medicine,
      $$MedicinesTableFilterComposer,
      $$MedicinesTableOrderingComposer,
      $$MedicinesTableAnnotationComposer,
      $$MedicinesTableCreateCompanionBuilder,
      $$MedicinesTableUpdateCompanionBuilder,
      (Medicine, $$MedicinesTableReferences),
      Medicine,
      PrefetchHooks Function({
        bool personId,
        bool schedulesRefs,
        bool doseEventsRefs,
        bool asNeededLogsRefs,
      })
    >;
typedef $$SchedulesTableCreateCompanionBuilder =
    SchedulesCompanion Function({
      Value<int> id,
      required int personId,
      required int medicineId,
      required String times,
      Value<String> timeZoneId,
      Value<String> ruleType,
      Value<int?> weekdaysMask,
      Value<int?> everyN,
      Value<int?> courseDays,
      required DateTime startDate,
      Value<DateTime?> endDate,
    });
typedef $$SchedulesTableUpdateCompanionBuilder =
    SchedulesCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<int> medicineId,
      Value<String> times,
      Value<String> timeZoneId,
      Value<String> ruleType,
      Value<int?> weekdaysMask,
      Value<int?> everyN,
      Value<int?> courseDays,
      Value<DateTime> startDate,
      Value<DateTime?> endDate,
    });

final class $$SchedulesTableReferences
    extends BaseReferences<_$AppDatabase, $SchedulesTable, Schedule> {
  $$SchedulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('schedules__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) =>
      db.medicines.createAlias('schedules__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager get medicineId {
    final $_column = $_itemColumn<int>('medicine_id')!;

    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DoseEventsTable, List<DoseEvent>>
  _doseEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.doseEvents,
    aliasName: 'schedules__id__dose_events__schedule_id',
  );

  $$DoseEventsTableProcessedTableManager get doseEventsRefs {
    final manager = $$DoseEventsTableTableManager(
      $_db,
      $_db.doseEvents,
    ).filter((f) => f.scheduleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_doseEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SchedulesTableFilterComposer
    extends Composer<_$AppDatabase, $SchedulesTable> {
  $$SchedulesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleType => $composableBuilder(
    column: $table.ruleType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyN => $composableBuilder(
    column: $table.everyN,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get courseDays => $composableBuilder(
    column: $table.courseDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> doseEventsRefs(
    Expression<bool> Function($$DoseEventsTableFilterComposer f) f,
  ) {
    final $$DoseEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseEvents,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseEventsTableFilterComposer(
            $db: $db,
            $table: $db.doseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchedulesTableOrderingComposer
    extends Composer<_$AppDatabase, $SchedulesTable> {
  $$SchedulesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get times => $composableBuilder(
    column: $table.times,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleType => $composableBuilder(
    column: $table.ruleType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyN => $composableBuilder(
    column: $table.everyN,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get courseDays => $composableBuilder(
    column: $table.courseDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SchedulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SchedulesTable> {
  $$SchedulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get times =>
      $composableBuilder(column: $table.times, builder: (column) => column);

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ruleType =>
      $composableBuilder(column: $table.ruleType, builder: (column) => column);

  GeneratedColumn<int> get weekdaysMask => $composableBuilder(
    column: $table.weekdaysMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get everyN =>
      $composableBuilder(column: $table.everyN, builder: (column) => column);

  GeneratedColumn<int> get courseDays => $composableBuilder(
    column: $table.courseDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> doseEventsRefs<T extends Object>(
    Expression<T> Function($$DoseEventsTableAnnotationComposer a) f,
  ) {
    final $$DoseEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.doseEvents,
      getReferencedColumn: (t) => t.scheduleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DoseEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.doseEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SchedulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SchedulesTable,
          Schedule,
          $$SchedulesTableFilterComposer,
          $$SchedulesTableOrderingComposer,
          $$SchedulesTableAnnotationComposer,
          $$SchedulesTableCreateCompanionBuilder,
          $$SchedulesTableUpdateCompanionBuilder,
          (Schedule, $$SchedulesTableReferences),
          Schedule,
          PrefetchHooks Function({
            bool personId,
            bool medicineId,
            bool doseEventsRefs,
          })
        > {
  $$SchedulesTableTableManager(_$AppDatabase db, $SchedulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SchedulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SchedulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SchedulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int> medicineId = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<String> ruleType = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> everyN = const Value.absent(),
                Value<int?> courseDays = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
              }) => SchedulesCompanion(
                id: id,
                personId: personId,
                medicineId: medicineId,
                times: times,
                timeZoneId: timeZoneId,
                ruleType: ruleType,
                weekdaysMask: weekdaysMask,
                everyN: everyN,
                courseDays: courseDays,
                startDate: startDate,
                endDate: endDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                required int medicineId,
                required String times,
                Value<String> timeZoneId = const Value.absent(),
                Value<String> ruleType = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> everyN = const Value.absent(),
                Value<int?> courseDays = const Value.absent(),
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
              }) => SchedulesCompanion.insert(
                id: id,
                personId: personId,
                medicineId: medicineId,
                times: times,
                timeZoneId: timeZoneId,
                ruleType: ruleType,
                weekdaysMask: weekdaysMask,
                everyN: everyN,
                courseDays: courseDays,
                startDate: startDate,
                endDate: endDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SchedulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({personId = false, medicineId = false, doseEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (doseEventsRefs) db.doseEvents],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (personId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.personId,
                                    referencedTable: $$SchedulesTableReferences
                                        ._personIdTable(db),
                                    referencedColumn: $$SchedulesTableReferences
                                        ._personIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (medicineId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.medicineId,
                                    referencedTable: $$SchedulesTableReferences
                                        ._medicineIdTable(db),
                                    referencedColumn: $$SchedulesTableReferences
                                        ._medicineIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (doseEventsRefs)
                        await $_getPrefetchedData<
                          Schedule,
                          $SchedulesTable,
                          DoseEvent
                        >(
                          currentTable: table,
                          referencedTable: $$SchedulesTableReferences
                              ._doseEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SchedulesTableReferences(
                                db,
                                table,
                                p0,
                              ).doseEventsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.scheduleId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SchedulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SchedulesTable,
      Schedule,
      $$SchedulesTableFilterComposer,
      $$SchedulesTableOrderingComposer,
      $$SchedulesTableAnnotationComposer,
      $$SchedulesTableCreateCompanionBuilder,
      $$SchedulesTableUpdateCompanionBuilder,
      (Schedule, $$SchedulesTableReferences),
      Schedule,
      PrefetchHooks Function({
        bool personId,
        bool medicineId,
        bool doseEventsRefs,
      })
    >;
typedef $$DoseEventsTableCreateCompanionBuilder =
    DoseEventsCompanion Function({
      Value<int> id,
      required int personId,
      Value<int?> scheduleId,
      required int medicineId,
      required DateTime plannedAt,
      required String logicalDate,
      Value<String> timeZoneId,
      Value<double> amount,
      Value<String> status,
      Value<DateTime?> takenAt,
      Value<DateTime?> recordedAt,
      Value<DateTime?> snoozedUntil,
      Value<bool> isEdited,
    });
typedef $$DoseEventsTableUpdateCompanionBuilder =
    DoseEventsCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<int?> scheduleId,
      Value<int> medicineId,
      Value<DateTime> plannedAt,
      Value<String> logicalDate,
      Value<String> timeZoneId,
      Value<double> amount,
      Value<String> status,
      Value<DateTime?> takenAt,
      Value<DateTime?> recordedAt,
      Value<DateTime?> snoozedUntil,
      Value<bool> isEdited,
    });

final class $$DoseEventsTableReferences
    extends BaseReferences<_$AppDatabase, $DoseEventsTable, DoseEvent> {
  $$DoseEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('dose_events__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SchedulesTable _scheduleIdTable(_$AppDatabase db) =>
      db.schedules.createAlias('dose_events__schedule_id__schedules__id');

  $$SchedulesTableProcessedTableManager? get scheduleId {
    final $_column = $_itemColumn<int>('schedule_id');
    if ($_column == null) return null;
    final manager = $$SchedulesTableTableManager(
      $_db,
      $_db.schedules,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_scheduleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) =>
      db.medicines.createAlias('dose_events__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager get medicineId {
    final $_column = $_itemColumn<int>('medicine_id')!;

    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DoseEventsTableFilterComposer
    extends Composer<_$AppDatabase, $DoseEventsTable> {
  $$DoseEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get plannedAt => $composableBuilder(
    column: $table.plannedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEdited => $composableBuilder(
    column: $table.isEdited,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SchedulesTableFilterComposer get scheduleId {
    final $$SchedulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableFilterComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $DoseEventsTable> {
  $$DoseEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get plannedAt => $composableBuilder(
    column: $table.plannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEdited => $composableBuilder(
    column: $table.isEdited,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SchedulesTableOrderingComposer get scheduleId {
    final $$SchedulesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableOrderingComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoseEventsTable> {
  $$DoseEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get plannedAt =>
      $composableBuilder(column: $table.plannedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZoneId => $composableBuilder(
    column: $table.timeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get snoozedUntil => $composableBuilder(
    column: $table.snoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEdited =>
      $composableBuilder(column: $table.isEdited, builder: (column) => column);

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SchedulesTableAnnotationComposer get scheduleId {
    final $$SchedulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.scheduleId,
      referencedTable: $db.schedules,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SchedulesTableAnnotationComposer(
            $db: $db,
            $table: $db.schedules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DoseEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoseEventsTable,
          DoseEvent,
          $$DoseEventsTableFilterComposer,
          $$DoseEventsTableOrderingComposer,
          $$DoseEventsTableAnnotationComposer,
          $$DoseEventsTableCreateCompanionBuilder,
          $$DoseEventsTableUpdateCompanionBuilder,
          (DoseEvent, $$DoseEventsTableReferences),
          DoseEvent,
          PrefetchHooks Function({
            bool personId,
            bool scheduleId,
            bool medicineId,
          })
        > {
  $$DoseEventsTableTableManager(_$AppDatabase db, $DoseEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoseEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoseEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoseEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int?> scheduleId = const Value.absent(),
                Value<int> medicineId = const Value.absent(),
                Value<DateTime> plannedAt = const Value.absent(),
                Value<String> logicalDate = const Value.absent(),
                Value<String> timeZoneId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<DateTime?> recordedAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
                Value<bool> isEdited = const Value.absent(),
              }) => DoseEventsCompanion(
                id: id,
                personId: personId,
                scheduleId: scheduleId,
                medicineId: medicineId,
                plannedAt: plannedAt,
                logicalDate: logicalDate,
                timeZoneId: timeZoneId,
                amount: amount,
                status: status,
                takenAt: takenAt,
                recordedAt: recordedAt,
                snoozedUntil: snoozedUntil,
                isEdited: isEdited,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                Value<int?> scheduleId = const Value.absent(),
                required int medicineId,
                required DateTime plannedAt,
                required String logicalDate,
                Value<String> timeZoneId = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<DateTime?> recordedAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
                Value<bool> isEdited = const Value.absent(),
              }) => DoseEventsCompanion.insert(
                id: id,
                personId: personId,
                scheduleId: scheduleId,
                medicineId: medicineId,
                plannedAt: plannedAt,
                logicalDate: logicalDate,
                timeZoneId: timeZoneId,
                amount: amount,
                status: status,
                takenAt: takenAt,
                recordedAt: recordedAt,
                snoozedUntil: snoozedUntil,
                isEdited: isEdited,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DoseEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({personId = false, scheduleId = false, medicineId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (personId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.personId,
                                    referencedTable: $$DoseEventsTableReferences
                                        ._personIdTable(db),
                                    referencedColumn:
                                        $$DoseEventsTableReferences
                                            ._personIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (scheduleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.scheduleId,
                                    referencedTable: $$DoseEventsTableReferences
                                        ._scheduleIdTable(db),
                                    referencedColumn:
                                        $$DoseEventsTableReferences
                                            ._scheduleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (medicineId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.medicineId,
                                    referencedTable: $$DoseEventsTableReferences
                                        ._medicineIdTable(db),
                                    referencedColumn:
                                        $$DoseEventsTableReferences
                                            ._medicineIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$DoseEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoseEventsTable,
      DoseEvent,
      $$DoseEventsTableFilterComposer,
      $$DoseEventsTableOrderingComposer,
      $$DoseEventsTableAnnotationComposer,
      $$DoseEventsTableCreateCompanionBuilder,
      $$DoseEventsTableUpdateCompanionBuilder,
      (DoseEvent, $$DoseEventsTableReferences),
      DoseEvent,
      PrefetchHooks Function({bool personId, bool scheduleId, bool medicineId})
    >;
typedef $$AsNeededLogsTableCreateCompanionBuilder =
    AsNeededLogsCompanion Function({
      Value<int> id,
      required int personId,
      required int medicineId,
      required DateTime loggedAt,
      required String logicalDate,
      Value<double> amount,
    });
typedef $$AsNeededLogsTableUpdateCompanionBuilder =
    AsNeededLogsCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<int> medicineId,
      Value<DateTime> loggedAt,
      Value<String> logicalDate,
      Value<double> amount,
    });

final class $$AsNeededLogsTableReferences
    extends BaseReferences<_$AppDatabase, $AsNeededLogsTable, AsNeededLog> {
  $$AsNeededLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonsTable _personIdTable(_$AppDatabase db) =>
      db.persons.createAlias('as_needed_logs__person_id__persons__id');

  $$PersonsTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$PersonsTableTableManager(
      $_db,
      $_db.persons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicinesTable _medicineIdTable(_$AppDatabase db) =>
      db.medicines.createAlias('as_needed_logs__medicine_id__medicines__id');

  $$MedicinesTableProcessedTableManager get medicineId {
    final $_column = $_itemColumn<int>('medicine_id')!;

    final manager = $$MedicinesTableTableManager(
      $_db,
      $_db.medicines,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AsNeededLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AsNeededLogsTable> {
  $$AsNeededLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonsTableFilterComposer get personId {
    final $$PersonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableFilterComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableFilterComposer get medicineId {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableFilterComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsNeededLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AsNeededLogsTable> {
  $$AsNeededLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonsTableOrderingComposer get personId {
    final $$PersonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableOrderingComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableOrderingComposer get medicineId {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableOrderingComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsNeededLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AsNeededLogsTable> {
  $$AsNeededLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<String> get logicalDate => $composableBuilder(
    column: $table.logicalDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$PersonsTableAnnotationComposer get personId {
    final $$PersonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.persons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonsTableAnnotationComposer(
            $db: $db,
            $table: $db.persons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicinesTableAnnotationComposer get medicineId {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicineId,
      referencedTable: $db.medicines,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicinesTableAnnotationComposer(
            $db: $db,
            $table: $db.medicines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AsNeededLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AsNeededLogsTable,
          AsNeededLog,
          $$AsNeededLogsTableFilterComposer,
          $$AsNeededLogsTableOrderingComposer,
          $$AsNeededLogsTableAnnotationComposer,
          $$AsNeededLogsTableCreateCompanionBuilder,
          $$AsNeededLogsTableUpdateCompanionBuilder,
          (AsNeededLog, $$AsNeededLogsTableReferences),
          AsNeededLog,
          PrefetchHooks Function({bool personId, bool medicineId})
        > {
  $$AsNeededLogsTableTableManager(_$AppDatabase db, $AsNeededLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AsNeededLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AsNeededLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AsNeededLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int> medicineId = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<String> logicalDate = const Value.absent(),
                Value<double> amount = const Value.absent(),
              }) => AsNeededLogsCompanion(
                id: id,
                personId: personId,
                medicineId: medicineId,
                loggedAt: loggedAt,
                logicalDate: logicalDate,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                required int medicineId,
                required DateTime loggedAt,
                required String logicalDate,
                Value<double> amount = const Value.absent(),
              }) => AsNeededLogsCompanion.insert(
                id: id,
                personId: personId,
                medicineId: medicineId,
                loggedAt: loggedAt,
                logicalDate: logicalDate,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AsNeededLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personId = false, medicineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personId,
                                referencedTable: $$AsNeededLogsTableReferences
                                    ._personIdTable(db),
                                referencedColumn: $$AsNeededLogsTableReferences
                                    ._personIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (medicineId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.medicineId,
                                referencedTable: $$AsNeededLogsTableReferences
                                    ._medicineIdTable(db),
                                referencedColumn: $$AsNeededLogsTableReferences
                                    ._medicineIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AsNeededLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AsNeededLogsTable,
      AsNeededLog,
      $$AsNeededLogsTableFilterComposer,
      $$AsNeededLogsTableOrderingComposer,
      $$AsNeededLogsTableAnnotationComposer,
      $$AsNeededLogsTableCreateCompanionBuilder,
      $$AsNeededLogsTableUpdateCompanionBuilder,
      (AsNeededLog, $$AsNeededLogsTableReferences),
      AsNeededLog,
      PrefetchHooks Function({bool personId, bool medicineId})
    >;
typedef $$UserSettingsTableCreateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> id,
      Value<String> ownerName,
      Value<int> dayStartMinutes,
      Value<String> defaultMorningTime,
      Value<String> defaultAfternoonTime,
      Value<String> defaultEveningTime,
      Value<String> defaultNightTime,
      Value<int> graceWindowMinutes,
      Value<int> repeatCount,
      Value<int> repeatIntervalMinutes,
      Value<String> reminderSound,
      Value<bool> vibrateEnabled,
      Value<bool> refillAlertsEnabled,
      Value<String> refillThresholdsDays,
      Value<String> refillAlertTime,
      Value<String?> myPharmacyName,
      Value<String?> myPharmacyPhone,
      Value<String> tzChangeMode,
      Value<String?> homeTimeZoneId,
      Value<String?> lastKnownTimeZoneId,
      Value<bool> lockScreenPrivacy,
      Value<bool> appLockEnabled,
      Value<int> appLockDelaySeconds,
      Value<bool> onboardingCompleted,
      Value<String> themeMode,
      Value<String> timeFormat,
      Value<bool> simpleMode,
      Value<bool> soundEnabled,
      Value<bool> reducedMotion,
      Value<bool> easyModeEnabled,
      Value<String?> easyHelperName,
      Value<String?> easyHelperPhone,
      Value<bool> easyNotifyHelperOnMissed,
      Value<bool> easyAutoReadAloud,
      Value<bool> scanAskBeforeUpload,
      Value<DateTime?> lastBackupDate,
      Value<DateTime?> backupNudgeDismissedAt,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> id,
      Value<String> ownerName,
      Value<int> dayStartMinutes,
      Value<String> defaultMorningTime,
      Value<String> defaultAfternoonTime,
      Value<String> defaultEveningTime,
      Value<String> defaultNightTime,
      Value<int> graceWindowMinutes,
      Value<int> repeatCount,
      Value<int> repeatIntervalMinutes,
      Value<String> reminderSound,
      Value<bool> vibrateEnabled,
      Value<bool> refillAlertsEnabled,
      Value<String> refillThresholdsDays,
      Value<String> refillAlertTime,
      Value<String?> myPharmacyName,
      Value<String?> myPharmacyPhone,
      Value<String> tzChangeMode,
      Value<String?> homeTimeZoneId,
      Value<String?> lastKnownTimeZoneId,
      Value<bool> lockScreenPrivacy,
      Value<bool> appLockEnabled,
      Value<int> appLockDelaySeconds,
      Value<bool> onboardingCompleted,
      Value<String> themeMode,
      Value<String> timeFormat,
      Value<bool> simpleMode,
      Value<bool> soundEnabled,
      Value<bool> reducedMotion,
      Value<bool> easyModeEnabled,
      Value<String?> easyHelperName,
      Value<String?> easyHelperPhone,
      Value<bool> easyNotifyHelperOnMissed,
      Value<bool> easyAutoReadAloud,
      Value<bool> scanAskBeforeUpload,
      Value<DateTime?> lastBackupDate,
      Value<DateTime?> backupNudgeDismissedAt,
    });

class $$UserSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dayStartMinutes => $composableBuilder(
    column: $table.dayStartMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultMorningTime => $composableBuilder(
    column: $table.defaultMorningTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultAfternoonTime => $composableBuilder(
    column: $table.defaultAfternoonTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultEveningTime => $composableBuilder(
    column: $table.defaultEveningTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultNightTime => $composableBuilder(
    column: $table.defaultNightTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graceWindowMinutes => $composableBuilder(
    column: $table.graceWindowMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeatIntervalMinutes => $composableBuilder(
    column: $table.repeatIntervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderSound => $composableBuilder(
    column: $table.reminderSound,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get vibrateEnabled => $composableBuilder(
    column: $table.vibrateEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get refillAlertsEnabled => $composableBuilder(
    column: $table.refillAlertsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refillThresholdsDays => $composableBuilder(
    column: $table.refillThresholdsDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refillAlertTime => $composableBuilder(
    column: $table.refillAlertTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myPharmacyName => $composableBuilder(
    column: $table.myPharmacyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get myPharmacyPhone => $composableBuilder(
    column: $table.myPharmacyPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tzChangeMode => $composableBuilder(
    column: $table.tzChangeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get homeTimeZoneId => $composableBuilder(
    column: $table.homeTimeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastKnownTimeZoneId => $composableBuilder(
    column: $table.lastKnownTimeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockScreenPrivacy => $composableBuilder(
    column: $table.lockScreenPrivacy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get appLockEnabled => $composableBuilder(
    column: $table.appLockEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appLockDelaySeconds => $composableBuilder(
    column: $table.appLockDelaySeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get simpleMode => $composableBuilder(
    column: $table.simpleMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reducedMotion => $composableBuilder(
    column: $table.reducedMotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get easyModeEnabled => $composableBuilder(
    column: $table.easyModeEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get easyHelperName => $composableBuilder(
    column: $table.easyHelperName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get easyHelperPhone => $composableBuilder(
    column: $table.easyHelperPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get easyNotifyHelperOnMissed => $composableBuilder(
    column: $table.easyNotifyHelperOnMissed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get easyAutoReadAloud => $composableBuilder(
    column: $table.easyAutoReadAloud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scanAskBeforeUpload => $composableBuilder(
    column: $table.scanAskBeforeUpload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBackupDate => $composableBuilder(
    column: $table.lastBackupDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get backupNudgeDismissedAt => $composableBuilder(
    column: $table.backupNudgeDismissedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerName => $composableBuilder(
    column: $table.ownerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dayStartMinutes => $composableBuilder(
    column: $table.dayStartMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultMorningTime => $composableBuilder(
    column: $table.defaultMorningTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultAfternoonTime => $composableBuilder(
    column: $table.defaultAfternoonTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultEveningTime => $composableBuilder(
    column: $table.defaultEveningTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultNightTime => $composableBuilder(
    column: $table.defaultNightTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graceWindowMinutes => $composableBuilder(
    column: $table.graceWindowMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeatIntervalMinutes => $composableBuilder(
    column: $table.repeatIntervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderSound => $composableBuilder(
    column: $table.reminderSound,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get vibrateEnabled => $composableBuilder(
    column: $table.vibrateEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get refillAlertsEnabled => $composableBuilder(
    column: $table.refillAlertsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refillThresholdsDays => $composableBuilder(
    column: $table.refillThresholdsDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refillAlertTime => $composableBuilder(
    column: $table.refillAlertTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myPharmacyName => $composableBuilder(
    column: $table.myPharmacyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get myPharmacyPhone => $composableBuilder(
    column: $table.myPharmacyPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tzChangeMode => $composableBuilder(
    column: $table.tzChangeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get homeTimeZoneId => $composableBuilder(
    column: $table.homeTimeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastKnownTimeZoneId => $composableBuilder(
    column: $table.lastKnownTimeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockScreenPrivacy => $composableBuilder(
    column: $table.lockScreenPrivacy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get appLockEnabled => $composableBuilder(
    column: $table.appLockEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appLockDelaySeconds => $composableBuilder(
    column: $table.appLockDelaySeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get simpleMode => $composableBuilder(
    column: $table.simpleMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reducedMotion => $composableBuilder(
    column: $table.reducedMotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get easyModeEnabled => $composableBuilder(
    column: $table.easyModeEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get easyHelperName => $composableBuilder(
    column: $table.easyHelperName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get easyHelperPhone => $composableBuilder(
    column: $table.easyHelperPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get easyNotifyHelperOnMissed => $composableBuilder(
    column: $table.easyNotifyHelperOnMissed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get easyAutoReadAloud => $composableBuilder(
    column: $table.easyAutoReadAloud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scanAskBeforeUpload => $composableBuilder(
    column: $table.scanAskBeforeUpload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBackupDate => $composableBuilder(
    column: $table.lastBackupDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get backupNudgeDismissedAt => $composableBuilder(
    column: $table.backupNudgeDismissedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserSettingsTable> {
  $$UserSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerName =>
      $composableBuilder(column: $table.ownerName, builder: (column) => column);

  GeneratedColumn<int> get dayStartMinutes => $composableBuilder(
    column: $table.dayStartMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultMorningTime => $composableBuilder(
    column: $table.defaultMorningTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultAfternoonTime => $composableBuilder(
    column: $table.defaultAfternoonTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultEveningTime => $composableBuilder(
    column: $table.defaultEveningTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultNightTime => $composableBuilder(
    column: $table.defaultNightTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get graceWindowMinutes => $composableBuilder(
    column: $table.graceWindowMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatCount => $composableBuilder(
    column: $table.repeatCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get repeatIntervalMinutes => $composableBuilder(
    column: $table.repeatIntervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reminderSound => $composableBuilder(
    column: $table.reminderSound,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get vibrateEnabled => $composableBuilder(
    column: $table.vibrateEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get refillAlertsEnabled => $composableBuilder(
    column: $table.refillAlertsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refillThresholdsDays => $composableBuilder(
    column: $table.refillThresholdsDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refillAlertTime => $composableBuilder(
    column: $table.refillAlertTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myPharmacyName => $composableBuilder(
    column: $table.myPharmacyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get myPharmacyPhone => $composableBuilder(
    column: $table.myPharmacyPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tzChangeMode => $composableBuilder(
    column: $table.tzChangeMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get homeTimeZoneId => $composableBuilder(
    column: $table.homeTimeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastKnownTimeZoneId => $composableBuilder(
    column: $table.lastKnownTimeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lockScreenPrivacy => $composableBuilder(
    column: $table.lockScreenPrivacy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get appLockEnabled => $composableBuilder(
    column: $table.appLockEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appLockDelaySeconds => $composableBuilder(
    column: $table.appLockDelaySeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get timeFormat => $composableBuilder(
    column: $table.timeFormat,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get simpleMode => $composableBuilder(
    column: $table.simpleMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reducedMotion => $composableBuilder(
    column: $table.reducedMotion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get easyModeEnabled => $composableBuilder(
    column: $table.easyModeEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get easyHelperName => $composableBuilder(
    column: $table.easyHelperName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get easyHelperPhone => $composableBuilder(
    column: $table.easyHelperPhone,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get easyNotifyHelperOnMissed => $composableBuilder(
    column: $table.easyNotifyHelperOnMissed,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get easyAutoReadAloud => $composableBuilder(
    column: $table.easyAutoReadAloud,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scanAskBeforeUpload => $composableBuilder(
    column: $table.scanAskBeforeUpload,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastBackupDate => $composableBuilder(
    column: $table.lastBackupDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get backupNudgeDismissedAt => $composableBuilder(
    column: $table.backupNudgeDismissedAt,
    builder: (column) => column,
  );
}

class $$UserSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserSettingsTable,
          UserSetting,
          $$UserSettingsTableFilterComposer,
          $$UserSettingsTableOrderingComposer,
          $$UserSettingsTableAnnotationComposer,
          $$UserSettingsTableCreateCompanionBuilder,
          $$UserSettingsTableUpdateCompanionBuilder,
          (
            UserSetting,
            BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>,
          ),
          UserSetting,
          PrefetchHooks Function()
        > {
  $$UserSettingsTableTableManager(_$AppDatabase db, $UserSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerName = const Value.absent(),
                Value<int> dayStartMinutes = const Value.absent(),
                Value<String> defaultMorningTime = const Value.absent(),
                Value<String> defaultAfternoonTime = const Value.absent(),
                Value<String> defaultEveningTime = const Value.absent(),
                Value<String> defaultNightTime = const Value.absent(),
                Value<int> graceWindowMinutes = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> repeatIntervalMinutes = const Value.absent(),
                Value<String> reminderSound = const Value.absent(),
                Value<bool> vibrateEnabled = const Value.absent(),
                Value<bool> refillAlertsEnabled = const Value.absent(),
                Value<String> refillThresholdsDays = const Value.absent(),
                Value<String> refillAlertTime = const Value.absent(),
                Value<String?> myPharmacyName = const Value.absent(),
                Value<String?> myPharmacyPhone = const Value.absent(),
                Value<String> tzChangeMode = const Value.absent(),
                Value<String?> homeTimeZoneId = const Value.absent(),
                Value<String?> lastKnownTimeZoneId = const Value.absent(),
                Value<bool> lockScreenPrivacy = const Value.absent(),
                Value<bool> appLockEnabled = const Value.absent(),
                Value<int> appLockDelaySeconds = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> timeFormat = const Value.absent(),
                Value<bool> simpleMode = const Value.absent(),
                Value<bool> soundEnabled = const Value.absent(),
                Value<bool> reducedMotion = const Value.absent(),
                Value<bool> easyModeEnabled = const Value.absent(),
                Value<String?> easyHelperName = const Value.absent(),
                Value<String?> easyHelperPhone = const Value.absent(),
                Value<bool> easyNotifyHelperOnMissed = const Value.absent(),
                Value<bool> easyAutoReadAloud = const Value.absent(),
                Value<bool> scanAskBeforeUpload = const Value.absent(),
                Value<DateTime?> lastBackupDate = const Value.absent(),
                Value<DateTime?> backupNudgeDismissedAt = const Value.absent(),
              }) => UserSettingsCompanion(
                id: id,
                ownerName: ownerName,
                dayStartMinutes: dayStartMinutes,
                defaultMorningTime: defaultMorningTime,
                defaultAfternoonTime: defaultAfternoonTime,
                defaultEveningTime: defaultEveningTime,
                defaultNightTime: defaultNightTime,
                graceWindowMinutes: graceWindowMinutes,
                repeatCount: repeatCount,
                repeatIntervalMinutes: repeatIntervalMinutes,
                reminderSound: reminderSound,
                vibrateEnabled: vibrateEnabled,
                refillAlertsEnabled: refillAlertsEnabled,
                refillThresholdsDays: refillThresholdsDays,
                refillAlertTime: refillAlertTime,
                myPharmacyName: myPharmacyName,
                myPharmacyPhone: myPharmacyPhone,
                tzChangeMode: tzChangeMode,
                homeTimeZoneId: homeTimeZoneId,
                lastKnownTimeZoneId: lastKnownTimeZoneId,
                lockScreenPrivacy: lockScreenPrivacy,
                appLockEnabled: appLockEnabled,
                appLockDelaySeconds: appLockDelaySeconds,
                onboardingCompleted: onboardingCompleted,
                themeMode: themeMode,
                timeFormat: timeFormat,
                simpleMode: simpleMode,
                soundEnabled: soundEnabled,
                reducedMotion: reducedMotion,
                easyModeEnabled: easyModeEnabled,
                easyHelperName: easyHelperName,
                easyHelperPhone: easyHelperPhone,
                easyNotifyHelperOnMissed: easyNotifyHelperOnMissed,
                easyAutoReadAloud: easyAutoReadAloud,
                scanAskBeforeUpload: scanAskBeforeUpload,
                lastBackupDate: lastBackupDate,
                backupNudgeDismissedAt: backupNudgeDismissedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerName = const Value.absent(),
                Value<int> dayStartMinutes = const Value.absent(),
                Value<String> defaultMorningTime = const Value.absent(),
                Value<String> defaultAfternoonTime = const Value.absent(),
                Value<String> defaultEveningTime = const Value.absent(),
                Value<String> defaultNightTime = const Value.absent(),
                Value<int> graceWindowMinutes = const Value.absent(),
                Value<int> repeatCount = const Value.absent(),
                Value<int> repeatIntervalMinutes = const Value.absent(),
                Value<String> reminderSound = const Value.absent(),
                Value<bool> vibrateEnabled = const Value.absent(),
                Value<bool> refillAlertsEnabled = const Value.absent(),
                Value<String> refillThresholdsDays = const Value.absent(),
                Value<String> refillAlertTime = const Value.absent(),
                Value<String?> myPharmacyName = const Value.absent(),
                Value<String?> myPharmacyPhone = const Value.absent(),
                Value<String> tzChangeMode = const Value.absent(),
                Value<String?> homeTimeZoneId = const Value.absent(),
                Value<String?> lastKnownTimeZoneId = const Value.absent(),
                Value<bool> lockScreenPrivacy = const Value.absent(),
                Value<bool> appLockEnabled = const Value.absent(),
                Value<int> appLockDelaySeconds = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> timeFormat = const Value.absent(),
                Value<bool> simpleMode = const Value.absent(),
                Value<bool> soundEnabled = const Value.absent(),
                Value<bool> reducedMotion = const Value.absent(),
                Value<bool> easyModeEnabled = const Value.absent(),
                Value<String?> easyHelperName = const Value.absent(),
                Value<String?> easyHelperPhone = const Value.absent(),
                Value<bool> easyNotifyHelperOnMissed = const Value.absent(),
                Value<bool> easyAutoReadAloud = const Value.absent(),
                Value<bool> scanAskBeforeUpload = const Value.absent(),
                Value<DateTime?> lastBackupDate = const Value.absent(),
                Value<DateTime?> backupNudgeDismissedAt = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                id: id,
                ownerName: ownerName,
                dayStartMinutes: dayStartMinutes,
                defaultMorningTime: defaultMorningTime,
                defaultAfternoonTime: defaultAfternoonTime,
                defaultEveningTime: defaultEveningTime,
                defaultNightTime: defaultNightTime,
                graceWindowMinutes: graceWindowMinutes,
                repeatCount: repeatCount,
                repeatIntervalMinutes: repeatIntervalMinutes,
                reminderSound: reminderSound,
                vibrateEnabled: vibrateEnabled,
                refillAlertsEnabled: refillAlertsEnabled,
                refillThresholdsDays: refillThresholdsDays,
                refillAlertTime: refillAlertTime,
                myPharmacyName: myPharmacyName,
                myPharmacyPhone: myPharmacyPhone,
                tzChangeMode: tzChangeMode,
                homeTimeZoneId: homeTimeZoneId,
                lastKnownTimeZoneId: lastKnownTimeZoneId,
                lockScreenPrivacy: lockScreenPrivacy,
                appLockEnabled: appLockEnabled,
                appLockDelaySeconds: appLockDelaySeconds,
                onboardingCompleted: onboardingCompleted,
                themeMode: themeMode,
                timeFormat: timeFormat,
                simpleMode: simpleMode,
                soundEnabled: soundEnabled,
                reducedMotion: reducedMotion,
                easyModeEnabled: easyModeEnabled,
                easyHelperName: easyHelperName,
                easyHelperPhone: easyHelperPhone,
                easyNotifyHelperOnMissed: easyNotifyHelperOnMissed,
                easyAutoReadAloud: easyAutoReadAloud,
                scanAskBeforeUpload: scanAskBeforeUpload,
                lastBackupDate: lastBackupDate,
                backupNudgeDismissedAt: backupNudgeDismissedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserSettingsTable,
      UserSetting,
      $$UserSettingsTableFilterComposer,
      $$UserSettingsTableOrderingComposer,
      $$UserSettingsTableAnnotationComposer,
      $$UserSettingsTableCreateCompanionBuilder,
      $$UserSettingsTableUpdateCompanionBuilder,
      (
        UserSetting,
        BaseReferences<_$AppDatabase, $UserSettingsTable, UserSetting>,
      ),
      UserSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PersonsTableTableManager get persons =>
      $$PersonsTableTableManager(_db, _db.persons);
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db, _db.medicines);
  $$SchedulesTableTableManager get schedules =>
      $$SchedulesTableTableManager(_db, _db.schedules);
  $$DoseEventsTableTableManager get doseEvents =>
      $$DoseEventsTableTableManager(_db, _db.doseEvents);
  $$AsNeededLogsTableTableManager get asNeededLogs =>
      $$AsNeededLogsTableTableManager(_db, _db.asNeededLogs);
  $$UserSettingsTableTableManager get userSettings =>
      $$UserSettingsTableTableManager(_db, _db.userSettings);
}
