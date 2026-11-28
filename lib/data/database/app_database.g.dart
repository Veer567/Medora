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
  List<GeneratedColumn> get $columns => [id, name, avatar, isOwner, createdAt];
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
  final DateTime createdAt;
  const Person({
    required this.id,
    required this.name,
    this.avatar,
    required this.isOwner,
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
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Person copyWith({
    int? id,
    String? name,
    Value<String?> avatar = const Value.absent(),
    bool? isOwner,
    DateTime? createdAt,
  }) => Person(
    id: id ?? this.id,
    name: name ?? this.name,
    avatar: avatar.present ? avatar.value : this.avatar,
    isOwner: isOwner ?? this.isOwner,
    createdAt: createdAt ?? this.createdAt,
  );
  Person copyWithCompanion(PersonsCompanion data) {
    return Person(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      isOwner: data.isOwner.present ? data.isOwner.value : this.isOwner,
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
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatar, isOwner, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Person &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.isOwner == this.isOwner &&
          other.createdAt == this.createdAt);
}

class PersonsCompanion extends UpdateCompanion<Person> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> avatar;
  final Value<bool> isOwner;
  final Value<DateTime> createdAt;
  const PersonsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PersonsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.avatar = const Value.absent(),
    this.isOwner = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Person> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<bool>? isOwner,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (isOwner != null) 'is_owner': isOwner,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PersonsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? avatar,
    Value<bool>? isOwner,
    Value<DateTime>? createdAt,
  }) {
    return PersonsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      isOwner: isOwner ?? this.isOwner,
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
    instructions,
    stockCount,
    status,
    pausedUntil,
    previousStatus,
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
  final String instructions;
  final double stockCount;
  final String status;
  final DateTime? pausedUntil;
  final String? previousStatus;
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
    required this.instructions,
    required this.stockCount,
    required this.status,
    this.pausedUntil,
    this.previousStatus,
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
    map['instructions'] = Variable<String>(instructions);
    map['stock_count'] = Variable<double>(stockCount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || pausedUntil != null) {
      map['paused_until'] = Variable<DateTime>(pausedUntil);
    }
    if (!nullToAbsent || previousStatus != null) {
      map['previous_status'] = Variable<String>(previousStatus);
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
      instructions: Value(instructions),
      stockCount: Value(stockCount),
      status: Value(status),
      pausedUntil: pausedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedUntil),
      previousStatus: previousStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(previousStatus),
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
      instructions: serializer.fromJson<String>(json['instructions']),
      stockCount: serializer.fromJson<double>(json['stockCount']),
      status: serializer.fromJson<String>(json['status']),
      pausedUntil: serializer.fromJson<DateTime?>(json['pausedUntil']),
      previousStatus: serializer.fromJson<String?>(json['previousStatus']),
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
      'instructions': serializer.toJson<String>(instructions),
      'stockCount': serializer.toJson<double>(stockCount),
      'status': serializer.toJson<String>(status),
      'pausedUntil': serializer.toJson<DateTime?>(pausedUntil),
      'previousStatus': serializer.toJson<String?>(previousStatus),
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
    String? instructions,
    double? stockCount,
    String? status,
    Value<DateTime?> pausedUntil = const Value.absent(),
    Value<String?> previousStatus = const Value.absent(),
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
    instructions: instructions ?? this.instructions,
    stockCount: stockCount ?? this.stockCount,
    status: status ?? this.status,
    pausedUntil: pausedUntil.present ? pausedUntil.value : this.pausedUntil,
    previousStatus: previousStatus.present
        ? previousStatus.value
        : this.previousStatus,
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
          ..write('instructions: $instructions, ')
          ..write('stockCount: $stockCount, ')
          ..write('status: $status, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
    instructions,
    stockCount,
    status,
    pausedUntil,
    previousStatus,
    createdAt,
  );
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
          other.instructions == this.instructions &&
          other.stockCount == this.stockCount &&
          other.status == this.status &&
          other.pausedUntil == this.pausedUntil &&
          other.previousStatus == this.previousStatus &&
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
  final Value<String> instructions;
  final Value<double> stockCount;
  final Value<String> status;
  final Value<DateTime?> pausedUntil;
  final Value<String?> previousStatus;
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
    this.instructions = const Value.absent(),
    this.stockCount = const Value.absent(),
    this.status = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.previousStatus = const Value.absent(),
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
    this.instructions = const Value.absent(),
    this.stockCount = const Value.absent(),
    this.status = const Value.absent(),
    this.pausedUntil = const Value.absent(),
    this.previousStatus = const Value.absent(),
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
    Expression<String>? instructions,
    Expression<double>? stockCount,
    Expression<String>? status,
    Expression<DateTime>? pausedUntil,
    Expression<String>? previousStatus,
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
      if (instructions != null) 'instructions': instructions,
      if (stockCount != null) 'stock_count': stockCount,
      if (status != null) 'status': status,
      if (pausedUntil != null) 'paused_until': pausedUntil,
      if (previousStatus != null) 'previous_status': previousStatus,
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
    Value<String>? instructions,
    Value<double>? stockCount,
    Value<String>? status,
    Value<DateTime?>? pausedUntil,
    Value<String?>? previousStatus,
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
      instructions: instructions ?? this.instructions,
      stockCount: stockCount ?? this.stockCount,
      status: status ?? this.status,
      pausedUntil: pausedUntil ?? this.pausedUntil,
      previousStatus: previousStatus ?? this.previousStatus,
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
          ..write('instructions: $instructions, ')
          ..write('stockCount: $stockCount, ')
          ..write('status: $status, ')
          ..write('pausedUntil: $pausedUntil, ')
          ..write('previousStatus: $previousStatus, ')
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
    medicineId,
    times,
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
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medicine_id'],
      )!,
      times: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}times'],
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
  final int medicineId;
  final String times;
  final String ruleType;
  final int? weekdaysMask;
  final int? everyN;
  final int? courseDays;
  final DateTime startDate;
  final DateTime? endDate;
  const Schedule({
    required this.id,
    required this.medicineId,
    required this.times,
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
    map['medicine_id'] = Variable<int>(medicineId);
    map['times'] = Variable<String>(times);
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
      medicineId: Value(medicineId),
      times: Value(times),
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
      medicineId: serializer.fromJson<int>(json['medicineId']),
      times: serializer.fromJson<String>(json['times']),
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
      'medicineId': serializer.toJson<int>(medicineId),
      'times': serializer.toJson<String>(times),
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
    int? medicineId,
    String? times,
    String? ruleType,
    Value<int?> weekdaysMask = const Value.absent(),
    Value<int?> everyN = const Value.absent(),
    Value<int?> courseDays = const Value.absent(),
    DateTime? startDate,
    Value<DateTime?> endDate = const Value.absent(),
  }) => Schedule(
    id: id ?? this.id,
    medicineId: medicineId ?? this.medicineId,
    times: times ?? this.times,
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
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      times: data.times.present ? data.times.value : this.times,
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
          ..write('medicineId: $medicineId, ')
          ..write('times: $times, ')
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
    medicineId,
    times,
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
          other.medicineId == this.medicineId &&
          other.times == this.times &&
          other.ruleType == this.ruleType &&
          other.weekdaysMask == this.weekdaysMask &&
          other.everyN == this.everyN &&
          other.courseDays == this.courseDays &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate);
}

class SchedulesCompanion extends UpdateCompanion<Schedule> {
  final Value<int> id;
  final Value<int> medicineId;
  final Value<String> times;
  final Value<String> ruleType;
  final Value<int?> weekdaysMask;
  final Value<int?> everyN;
  final Value<int?> courseDays;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  const SchedulesCompanion({
    this.id = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.times = const Value.absent(),
    this.ruleType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.everyN = const Value.absent(),
    this.courseDays = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
  });
  SchedulesCompanion.insert({
    this.id = const Value.absent(),
    required int medicineId,
    required String times,
    this.ruleType = const Value.absent(),
    this.weekdaysMask = const Value.absent(),
    this.everyN = const Value.absent(),
    this.courseDays = const Value.absent(),
    required DateTime startDate,
    this.endDate = const Value.absent(),
  }) : medicineId = Value(medicineId),
       times = Value(times),
       startDate = Value(startDate);
  static Insertable<Schedule> custom({
    Expression<int>? id,
    Expression<int>? medicineId,
    Expression<String>? times,
    Expression<String>? ruleType,
    Expression<int>? weekdaysMask,
    Expression<int>? everyN,
    Expression<int>? courseDays,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicineId != null) 'medicine_id': medicineId,
      if (times != null) 'times': times,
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
    Value<int>? medicineId,
    Value<String>? times,
    Value<String>? ruleType,
    Value<int?>? weekdaysMask,
    Value<int?>? everyN,
    Value<int?>? courseDays,
    Value<DateTime>? startDate,
    Value<DateTime?>? endDate,
  }) {
    return SchedulesCompanion(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      times: times ?? this.times,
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
    if (medicineId.present) {
      map['medicine_id'] = Variable<int>(medicineId.value);
    }
    if (times.present) {
      map['times'] = Variable<String>(times.value);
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
          ..write('medicineId: $medicineId, ')
          ..write('times: $times, ')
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personId,
    scheduleId,
    medicineId,
    plannedAt,
    amount,
    status,
    takenAt,
    recordedAt,
    snoozedUntil,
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
  final double amount;
  final String status;
  final DateTime? takenAt;
  final DateTime? recordedAt;
  final DateTime? snoozedUntil;
  const DoseEvent({
    required this.id,
    required this.personId,
    this.scheduleId,
    required this.medicineId,
    required this.plannedAt,
    required this.amount,
    required this.status,
    this.takenAt,
    this.recordedAt,
    this.snoozedUntil,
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
      amount: serializer.fromJson<double>(json['amount']),
      status: serializer.fromJson<String>(json['status']),
      takenAt: serializer.fromJson<DateTime?>(json['takenAt']),
      recordedAt: serializer.fromJson<DateTime?>(json['recordedAt']),
      snoozedUntil: serializer.fromJson<DateTime?>(json['snoozedUntil']),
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
      'amount': serializer.toJson<double>(amount),
      'status': serializer.toJson<String>(status),
      'takenAt': serializer.toJson<DateTime?>(takenAt),
      'recordedAt': serializer.toJson<DateTime?>(recordedAt),
      'snoozedUntil': serializer.toJson<DateTime?>(snoozedUntil),
    };
  }

  DoseEvent copyWith({
    int? id,
    int? personId,
    Value<int?> scheduleId = const Value.absent(),
    int? medicineId,
    DateTime? plannedAt,
    double? amount,
    String? status,
    Value<DateTime?> takenAt = const Value.absent(),
    Value<DateTime?> recordedAt = const Value.absent(),
    Value<DateTime?> snoozedUntil = const Value.absent(),
  }) => DoseEvent(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    scheduleId: scheduleId.present ? scheduleId.value : this.scheduleId,
    medicineId: medicineId ?? this.medicineId,
    plannedAt: plannedAt ?? this.plannedAt,
    amount: amount ?? this.amount,
    status: status ?? this.status,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    recordedAt: recordedAt.present ? recordedAt.value : this.recordedAt,
    snoozedUntil: snoozedUntil.present ? snoozedUntil.value : this.snoozedUntil,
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
      amount: data.amount.present ? data.amount.value : this.amount,
      status: data.status.present ? data.status.value : this.status,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      snoozedUntil: data.snoozedUntil.present
          ? data.snoozedUntil.value
          : this.snoozedUntil,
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
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('snoozedUntil: $snoozedUntil')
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
    amount,
    status,
    takenAt,
    recordedAt,
    snoozedUntil,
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
          other.amount == this.amount &&
          other.status == this.status &&
          other.takenAt == this.takenAt &&
          other.recordedAt == this.recordedAt &&
          other.snoozedUntil == this.snoozedUntil);
}

class DoseEventsCompanion extends UpdateCompanion<DoseEvent> {
  final Value<int> id;
  final Value<int> personId;
  final Value<int?> scheduleId;
  final Value<int> medicineId;
  final Value<DateTime> plannedAt;
  final Value<double> amount;
  final Value<String> status;
  final Value<DateTime?> takenAt;
  final Value<DateTime?> recordedAt;
  final Value<DateTime?> snoozedUntil;
  const DoseEventsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.scheduleId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.plannedAt = const Value.absent(),
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
  });
  DoseEventsCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    this.scheduleId = const Value.absent(),
    required int medicineId,
    required DateTime plannedAt,
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.snoozedUntil = const Value.absent(),
  }) : personId = Value(personId),
       medicineId = Value(medicineId),
       plannedAt = Value(plannedAt);
  static Insertable<DoseEvent> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<int>? scheduleId,
    Expression<int>? medicineId,
    Expression<DateTime>? plannedAt,
    Expression<double>? amount,
    Expression<String>? status,
    Expression<DateTime>? takenAt,
    Expression<DateTime>? recordedAt,
    Expression<DateTime>? snoozedUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (scheduleId != null) 'schedule_id': scheduleId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (plannedAt != null) 'planned_at': plannedAt,
      if (amount != null) 'amount': amount,
      if (status != null) 'status': status,
      if (takenAt != null) 'taken_at': takenAt,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (snoozedUntil != null) 'snoozed_until': snoozedUntil,
    });
  }

  DoseEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<int?>? scheduleId,
    Value<int>? medicineId,
    Value<DateTime>? plannedAt,
    Value<double>? amount,
    Value<String>? status,
    Value<DateTime?>? takenAt,
    Value<DateTime?>? recordedAt,
    Value<DateTime?>? snoozedUntil,
  }) {
    return DoseEventsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      scheduleId: scheduleId ?? this.scheduleId,
      medicineId: medicineId ?? this.medicineId,
      plannedAt: plannedAt ?? this.plannedAt,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      recordedAt: recordedAt ?? this.recordedAt,
      snoozedUntil: snoozedUntil ?? this.snoozedUntil,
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
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('snoozedUntil: $snoozedUntil')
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
  final double amount;
  const AsNeededLog({
    required this.id,
    required this.personId,
    required this.medicineId,
    required this.loggedAt,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person_id'] = Variable<int>(personId);
    map['medicine_id'] = Variable<int>(medicineId);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  AsNeededLogsCompanion toCompanion(bool nullToAbsent) {
    return AsNeededLogsCompanion(
      id: Value(id),
      personId: Value(personId),
      medicineId: Value(medicineId),
      loggedAt: Value(loggedAt),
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
      'amount': serializer.toJson<double>(amount),
    };
  }

  AsNeededLog copyWith({
    int? id,
    int? personId,
    int? medicineId,
    DateTime? loggedAt,
    double? amount,
  }) => AsNeededLog(
    id: id ?? this.id,
    personId: personId ?? this.personId,
    medicineId: medicineId ?? this.medicineId,
    loggedAt: loggedAt ?? this.loggedAt,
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
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, personId, medicineId, loggedAt, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AsNeededLog &&
          other.id == this.id &&
          other.personId == this.personId &&
          other.medicineId == this.medicineId &&
          other.loggedAt == this.loggedAt &&
          other.amount == this.amount);
}

class AsNeededLogsCompanion extends UpdateCompanion<AsNeededLog> {
  final Value<int> id;
  final Value<int> personId;
  final Value<int> medicineId;
  final Value<DateTime> loggedAt;
  final Value<double> amount;
  const AsNeededLogsCompanion({
    this.id = const Value.absent(),
    this.personId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.amount = const Value.absent(),
  });
  AsNeededLogsCompanion.insert({
    this.id = const Value.absent(),
    required int personId,
    required int medicineId,
    required DateTime loggedAt,
    this.amount = const Value.absent(),
  }) : personId = Value(personId),
       medicineId = Value(medicineId),
       loggedAt = Value(loggedAt);
  static Insertable<AsNeededLog> custom({
    Expression<int>? id,
    Expression<int>? personId,
    Expression<int>? medicineId,
    Expression<DateTime>? loggedAt,
    Expression<double>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personId != null) 'person_id': personId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (amount != null) 'amount': amount,
    });
  }

  AsNeededLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? personId,
    Value<int>? medicineId,
    Value<DateTime>? loggedAt,
    Value<double>? amount,
  }) {
    return AsNeededLogsCompanion(
      id: id ?? this.id,
      personId: personId ?? this.personId,
      medicineId: medicineId ?? this.medicineId,
      loggedAt: loggedAt ?? this.loggedAt,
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
  static const VerificationMeta _morningSlotStartMeta = const VerificationMeta(
    'morningSlotStart',
  );
  @override
  late final GeneratedColumn<String> morningSlotStart = GeneratedColumn<String>(
    'morning_slot_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('06:00'),
  );
  static const VerificationMeta _afternoonSlotStartMeta =
      const VerificationMeta('afternoonSlotStart');
  @override
  late final GeneratedColumn<String> afternoonSlotStart =
      GeneratedColumn<String>(
        'afternoon_slot_start',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('12:00'),
      );
  static const VerificationMeta _eveningSlotStartMeta = const VerificationMeta(
    'eveningSlotStart',
  );
  @override
  late final GeneratedColumn<String> eveningSlotStart = GeneratedColumn<String>(
    'evening_slot_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('17:00'),
  );
  static const VerificationMeta _nightSlotStartMeta = const VerificationMeta(
    'nightSlotStart',
  );
  @override
  late final GeneratedColumn<String> nightSlotStart = GeneratedColumn<String>(
    'night_slot_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('21:00'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerName,
    morningSlotStart,
    afternoonSlotStart,
    eveningSlotStart,
    nightSlotStart,
    soundEnabled,
    lockScreenPrivacy,
    reducedMotion,
    graceWindowMinutes,
    lastBackupDate,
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
    if (data.containsKey('morning_slot_start')) {
      context.handle(
        _morningSlotStartMeta,
        morningSlotStart.isAcceptableOrUnknown(
          data['morning_slot_start']!,
          _morningSlotStartMeta,
        ),
      );
    }
    if (data.containsKey('afternoon_slot_start')) {
      context.handle(
        _afternoonSlotStartMeta,
        afternoonSlotStart.isAcceptableOrUnknown(
          data['afternoon_slot_start']!,
          _afternoonSlotStartMeta,
        ),
      );
    }
    if (data.containsKey('evening_slot_start')) {
      context.handle(
        _eveningSlotStartMeta,
        eveningSlotStart.isAcceptableOrUnknown(
          data['evening_slot_start']!,
          _eveningSlotStartMeta,
        ),
      );
    }
    if (data.containsKey('night_slot_start')) {
      context.handle(
        _nightSlotStartMeta,
        nightSlotStart.isAcceptableOrUnknown(
          data['night_slot_start']!,
          _nightSlotStartMeta,
        ),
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
    if (data.containsKey('lock_screen_privacy')) {
      context.handle(
        _lockScreenPrivacyMeta,
        lockScreenPrivacy.isAcceptableOrUnknown(
          data['lock_screen_privacy']!,
          _lockScreenPrivacyMeta,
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
    if (data.containsKey('grace_window_minutes')) {
      context.handle(
        _graceWindowMinutesMeta,
        graceWindowMinutes.isAcceptableOrUnknown(
          data['grace_window_minutes']!,
          _graceWindowMinutesMeta,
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
      morningSlotStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}morning_slot_start'],
      )!,
      afternoonSlotStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}afternoon_slot_start'],
      )!,
      eveningSlotStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evening_slot_start'],
      )!,
      nightSlotStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}night_slot_start'],
      )!,
      soundEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_enabled'],
      )!,
      lockScreenPrivacy: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_screen_privacy'],
      )!,
      reducedMotion: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reduced_motion'],
      )!,
      graceWindowMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grace_window_minutes'],
      )!,
      lastBackupDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_backup_date'],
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
  final String morningSlotStart;
  final String afternoonSlotStart;
  final String eveningSlotStart;
  final String nightSlotStart;
  final bool soundEnabled;
  final bool lockScreenPrivacy;
  final bool reducedMotion;
  final int graceWindowMinutes;
  final DateTime? lastBackupDate;
  const UserSetting({
    required this.id,
    required this.ownerName,
    required this.morningSlotStart,
    required this.afternoonSlotStart,
    required this.eveningSlotStart,
    required this.nightSlotStart,
    required this.soundEnabled,
    required this.lockScreenPrivacy,
    required this.reducedMotion,
    required this.graceWindowMinutes,
    this.lastBackupDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['owner_name'] = Variable<String>(ownerName);
    map['morning_slot_start'] = Variable<String>(morningSlotStart);
    map['afternoon_slot_start'] = Variable<String>(afternoonSlotStart);
    map['evening_slot_start'] = Variable<String>(eveningSlotStart);
    map['night_slot_start'] = Variable<String>(nightSlotStart);
    map['sound_enabled'] = Variable<bool>(soundEnabled);
    map['lock_screen_privacy'] = Variable<bool>(lockScreenPrivacy);
    map['reduced_motion'] = Variable<bool>(reducedMotion);
    map['grace_window_minutes'] = Variable<int>(graceWindowMinutes);
    if (!nullToAbsent || lastBackupDate != null) {
      map['last_backup_date'] = Variable<DateTime>(lastBackupDate);
    }
    return map;
  }

  UserSettingsCompanion toCompanion(bool nullToAbsent) {
    return UserSettingsCompanion(
      id: Value(id),
      ownerName: Value(ownerName),
      morningSlotStart: Value(morningSlotStart),
      afternoonSlotStart: Value(afternoonSlotStart),
      eveningSlotStart: Value(eveningSlotStart),
      nightSlotStart: Value(nightSlotStart),
      soundEnabled: Value(soundEnabled),
      lockScreenPrivacy: Value(lockScreenPrivacy),
      reducedMotion: Value(reducedMotion),
      graceWindowMinutes: Value(graceWindowMinutes),
      lastBackupDate: lastBackupDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBackupDate),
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
      morningSlotStart: serializer.fromJson<String>(json['morningSlotStart']),
      afternoonSlotStart: serializer.fromJson<String>(
        json['afternoonSlotStart'],
      ),
      eveningSlotStart: serializer.fromJson<String>(json['eveningSlotStart']),
      nightSlotStart: serializer.fromJson<String>(json['nightSlotStart']),
      soundEnabled: serializer.fromJson<bool>(json['soundEnabled']),
      lockScreenPrivacy: serializer.fromJson<bool>(json['lockScreenPrivacy']),
      reducedMotion: serializer.fromJson<bool>(json['reducedMotion']),
      graceWindowMinutes: serializer.fromJson<int>(json['graceWindowMinutes']),
      lastBackupDate: serializer.fromJson<DateTime?>(json['lastBackupDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ownerName': serializer.toJson<String>(ownerName),
      'morningSlotStart': serializer.toJson<String>(morningSlotStart),
      'afternoonSlotStart': serializer.toJson<String>(afternoonSlotStart),
      'eveningSlotStart': serializer.toJson<String>(eveningSlotStart),
      'nightSlotStart': serializer.toJson<String>(nightSlotStart),
      'soundEnabled': serializer.toJson<bool>(soundEnabled),
      'lockScreenPrivacy': serializer.toJson<bool>(lockScreenPrivacy),
      'reducedMotion': serializer.toJson<bool>(reducedMotion),
      'graceWindowMinutes': serializer.toJson<int>(graceWindowMinutes),
      'lastBackupDate': serializer.toJson<DateTime?>(lastBackupDate),
    };
  }

  UserSetting copyWith({
    int? id,
    String? ownerName,
    String? morningSlotStart,
    String? afternoonSlotStart,
    String? eveningSlotStart,
    String? nightSlotStart,
    bool? soundEnabled,
    bool? lockScreenPrivacy,
    bool? reducedMotion,
    int? graceWindowMinutes,
    Value<DateTime?> lastBackupDate = const Value.absent(),
  }) => UserSetting(
    id: id ?? this.id,
    ownerName: ownerName ?? this.ownerName,
    morningSlotStart: morningSlotStart ?? this.morningSlotStart,
    afternoonSlotStart: afternoonSlotStart ?? this.afternoonSlotStart,
    eveningSlotStart: eveningSlotStart ?? this.eveningSlotStart,
    nightSlotStart: nightSlotStart ?? this.nightSlotStart,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    lockScreenPrivacy: lockScreenPrivacy ?? this.lockScreenPrivacy,
    reducedMotion: reducedMotion ?? this.reducedMotion,
    graceWindowMinutes: graceWindowMinutes ?? this.graceWindowMinutes,
    lastBackupDate: lastBackupDate.present
        ? lastBackupDate.value
        : this.lastBackupDate,
  );
  UserSetting copyWithCompanion(UserSettingsCompanion data) {
    return UserSetting(
      id: data.id.present ? data.id.value : this.id,
      ownerName: data.ownerName.present ? data.ownerName.value : this.ownerName,
      morningSlotStart: data.morningSlotStart.present
          ? data.morningSlotStart.value
          : this.morningSlotStart,
      afternoonSlotStart: data.afternoonSlotStart.present
          ? data.afternoonSlotStart.value
          : this.afternoonSlotStart,
      eveningSlotStart: data.eveningSlotStart.present
          ? data.eveningSlotStart.value
          : this.eveningSlotStart,
      nightSlotStart: data.nightSlotStart.present
          ? data.nightSlotStart.value
          : this.nightSlotStart,
      soundEnabled: data.soundEnabled.present
          ? data.soundEnabled.value
          : this.soundEnabled,
      lockScreenPrivacy: data.lockScreenPrivacy.present
          ? data.lockScreenPrivacy.value
          : this.lockScreenPrivacy,
      reducedMotion: data.reducedMotion.present
          ? data.reducedMotion.value
          : this.reducedMotion,
      graceWindowMinutes: data.graceWindowMinutes.present
          ? data.graceWindowMinutes.value
          : this.graceWindowMinutes,
      lastBackupDate: data.lastBackupDate.present
          ? data.lastBackupDate.value
          : this.lastBackupDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserSetting(')
          ..write('id: $id, ')
          ..write('ownerName: $ownerName, ')
          ..write('morningSlotStart: $morningSlotStart, ')
          ..write('afternoonSlotStart: $afternoonSlotStart, ')
          ..write('eveningSlotStart: $eveningSlotStart, ')
          ..write('nightSlotStart: $nightSlotStart, ')
          ..write('soundEnabled: $soundEnabled, ')
          ..write('lockScreenPrivacy: $lockScreenPrivacy, ')
          ..write('reducedMotion: $reducedMotion, ')
          ..write('graceWindowMinutes: $graceWindowMinutes, ')
          ..write('lastBackupDate: $lastBackupDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerName,
    morningSlotStart,
    afternoonSlotStart,
    eveningSlotStart,
    nightSlotStart,
    soundEnabled,
    lockScreenPrivacy,
    reducedMotion,
    graceWindowMinutes,
    lastBackupDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserSetting &&
          other.id == this.id &&
          other.ownerName == this.ownerName &&
          other.morningSlotStart == this.morningSlotStart &&
          other.afternoonSlotStart == this.afternoonSlotStart &&
          other.eveningSlotStart == this.eveningSlotStart &&
          other.nightSlotStart == this.nightSlotStart &&
          other.soundEnabled == this.soundEnabled &&
          other.lockScreenPrivacy == this.lockScreenPrivacy &&
          other.reducedMotion == this.reducedMotion &&
          other.graceWindowMinutes == this.graceWindowMinutes &&
          other.lastBackupDate == this.lastBackupDate);
}

class UserSettingsCompanion extends UpdateCompanion<UserSetting> {
  final Value<int> id;
  final Value<String> ownerName;
  final Value<String> morningSlotStart;
  final Value<String> afternoonSlotStart;
  final Value<String> eveningSlotStart;
  final Value<String> nightSlotStart;
  final Value<bool> soundEnabled;
  final Value<bool> lockScreenPrivacy;
  final Value<bool> reducedMotion;
  final Value<int> graceWindowMinutes;
  final Value<DateTime?> lastBackupDate;
  const UserSettingsCompanion({
    this.id = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.morningSlotStart = const Value.absent(),
    this.afternoonSlotStart = const Value.absent(),
    this.eveningSlotStart = const Value.absent(),
    this.nightSlotStart = const Value.absent(),
    this.soundEnabled = const Value.absent(),
    this.lockScreenPrivacy = const Value.absent(),
    this.reducedMotion = const Value.absent(),
    this.graceWindowMinutes = const Value.absent(),
    this.lastBackupDate = const Value.absent(),
  });
  UserSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerName = const Value.absent(),
    this.morningSlotStart = const Value.absent(),
    this.afternoonSlotStart = const Value.absent(),
    this.eveningSlotStart = const Value.absent(),
    this.nightSlotStart = const Value.absent(),
    this.soundEnabled = const Value.absent(),
    this.lockScreenPrivacy = const Value.absent(),
    this.reducedMotion = const Value.absent(),
    this.graceWindowMinutes = const Value.absent(),
    this.lastBackupDate = const Value.absent(),
  });
  static Insertable<UserSetting> custom({
    Expression<int>? id,
    Expression<String>? ownerName,
    Expression<String>? morningSlotStart,
    Expression<String>? afternoonSlotStart,
    Expression<String>? eveningSlotStart,
    Expression<String>? nightSlotStart,
    Expression<bool>? soundEnabled,
    Expression<bool>? lockScreenPrivacy,
    Expression<bool>? reducedMotion,
    Expression<int>? graceWindowMinutes,
    Expression<DateTime>? lastBackupDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerName != null) 'owner_name': ownerName,
      if (morningSlotStart != null) 'morning_slot_start': morningSlotStart,
      if (afternoonSlotStart != null)
        'afternoon_slot_start': afternoonSlotStart,
      if (eveningSlotStart != null) 'evening_slot_start': eveningSlotStart,
      if (nightSlotStart != null) 'night_slot_start': nightSlotStart,
      if (soundEnabled != null) 'sound_enabled': soundEnabled,
      if (lockScreenPrivacy != null) 'lock_screen_privacy': lockScreenPrivacy,
      if (reducedMotion != null) 'reduced_motion': reducedMotion,
      if (graceWindowMinutes != null)
        'grace_window_minutes': graceWindowMinutes,
      if (lastBackupDate != null) 'last_backup_date': lastBackupDate,
    });
  }

  UserSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? ownerName,
    Value<String>? morningSlotStart,
    Value<String>? afternoonSlotStart,
    Value<String>? eveningSlotStart,
    Value<String>? nightSlotStart,
    Value<bool>? soundEnabled,
    Value<bool>? lockScreenPrivacy,
    Value<bool>? reducedMotion,
    Value<int>? graceWindowMinutes,
    Value<DateTime?>? lastBackupDate,
  }) {
    return UserSettingsCompanion(
      id: id ?? this.id,
      ownerName: ownerName ?? this.ownerName,
      morningSlotStart: morningSlotStart ?? this.morningSlotStart,
      afternoonSlotStart: afternoonSlotStart ?? this.afternoonSlotStart,
      eveningSlotStart: eveningSlotStart ?? this.eveningSlotStart,
      nightSlotStart: nightSlotStart ?? this.nightSlotStart,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      lockScreenPrivacy: lockScreenPrivacy ?? this.lockScreenPrivacy,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      graceWindowMinutes: graceWindowMinutes ?? this.graceWindowMinutes,
      lastBackupDate: lastBackupDate ?? this.lastBackupDate,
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
    if (morningSlotStart.present) {
      map['morning_slot_start'] = Variable<String>(morningSlotStart.value);
    }
    if (afternoonSlotStart.present) {
      map['afternoon_slot_start'] = Variable<String>(afternoonSlotStart.value);
    }
    if (eveningSlotStart.present) {
      map['evening_slot_start'] = Variable<String>(eveningSlotStart.value);
    }
    if (nightSlotStart.present) {
      map['night_slot_start'] = Variable<String>(nightSlotStart.value);
    }
    if (soundEnabled.present) {
      map['sound_enabled'] = Variable<bool>(soundEnabled.value);
    }
    if (lockScreenPrivacy.present) {
      map['lock_screen_privacy'] = Variable<bool>(lockScreenPrivacy.value);
    }
    if (reducedMotion.present) {
      map['reduced_motion'] = Variable<bool>(reducedMotion.value);
    }
    if (graceWindowMinutes.present) {
      map['grace_window_minutes'] = Variable<int>(graceWindowMinutes.value);
    }
    if (lastBackupDate.present) {
      map['last_backup_date'] = Variable<DateTime>(lastBackupDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserSettingsCompanion(')
          ..write('id: $id, ')
          ..write('ownerName: $ownerName, ')
          ..write('morningSlotStart: $morningSlotStart, ')
          ..write('afternoonSlotStart: $afternoonSlotStart, ')
          ..write('eveningSlotStart: $eveningSlotStart, ')
          ..write('nightSlotStart: $nightSlotStart, ')
          ..write('soundEnabled: $soundEnabled, ')
          ..write('lockScreenPrivacy: $lockScreenPrivacy, ')
          ..write('reducedMotion: $reducedMotion, ')
          ..write('graceWindowMinutes: $graceWindowMinutes, ')
          ..write('lastBackupDate: $lastBackupDate')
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
      Value<DateTime> createdAt,
    });
typedef $$PersonsTableUpdateCompanionBuilder =
    PersonsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> avatar,
      Value<bool> isOwner,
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
                Value<DateTime> createdAt = const Value.absent(),
              }) => PersonsCompanion(
                id: id,
                name: name,
                avatar: avatar,
                isOwner: isOwner,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> avatar = const Value.absent(),
                Value<bool> isOwner = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PersonsCompanion.insert(
                id: id,
                name: name,
                avatar: avatar,
                isOwner: isOwner,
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
                doseEventsRefs = false,
                asNeededLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (medicinesRefs) db.medicines,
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
      Value<String> instructions,
      Value<double> stockCount,
      Value<String> status,
      Value<DateTime?> pausedUntil,
      Value<String?> previousStatus,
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
      Value<String> instructions,
      Value<double> stockCount,
      Value<String> status,
      Value<DateTime?> pausedUntil,
      Value<String?> previousStatus,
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
                Value<String> instructions = const Value.absent(),
                Value<double> stockCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> pausedUntil = const Value.absent(),
                Value<String?> previousStatus = const Value.absent(),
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
                instructions: instructions,
                stockCount: stockCount,
                status: status,
                pausedUntil: pausedUntil,
                previousStatus: previousStatus,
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
                Value<String> instructions = const Value.absent(),
                Value<double> stockCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> pausedUntil = const Value.absent(),
                Value<String?> previousStatus = const Value.absent(),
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
                instructions: instructions,
                stockCount: stockCount,
                status: status,
                pausedUntil: pausedUntil,
                previousStatus: previousStatus,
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
      required int medicineId,
      required String times,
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
      Value<int> medicineId,
      Value<String> times,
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
          PrefetchHooks Function({bool medicineId, bool doseEventsRefs})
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
                Value<int> medicineId = const Value.absent(),
                Value<String> times = const Value.absent(),
                Value<String> ruleType = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> everyN = const Value.absent(),
                Value<int?> courseDays = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
              }) => SchedulesCompanion(
                id: id,
                medicineId: medicineId,
                times: times,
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
                required int medicineId,
                required String times,
                Value<String> ruleType = const Value.absent(),
                Value<int?> weekdaysMask = const Value.absent(),
                Value<int?> everyN = const Value.absent(),
                Value<int?> courseDays = const Value.absent(),
                required DateTime startDate,
                Value<DateTime?> endDate = const Value.absent(),
              }) => SchedulesCompanion.insert(
                id: id,
                medicineId: medicineId,
                times: times,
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
              ({medicineId = false, doseEventsRefs = false}) {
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
      PrefetchHooks Function({bool medicineId, bool doseEventsRefs})
    >;
typedef $$DoseEventsTableCreateCompanionBuilder =
    DoseEventsCompanion Function({
      Value<int> id,
      required int personId,
      Value<int?> scheduleId,
      required int medicineId,
      required DateTime plannedAt,
      Value<double> amount,
      Value<String> status,
      Value<DateTime?> takenAt,
      Value<DateTime?> recordedAt,
      Value<DateTime?> snoozedUntil,
    });
typedef $$DoseEventsTableUpdateCompanionBuilder =
    DoseEventsCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<int?> scheduleId,
      Value<int> medicineId,
      Value<DateTime> plannedAt,
      Value<double> amount,
      Value<String> status,
      Value<DateTime?> takenAt,
      Value<DateTime?> recordedAt,
      Value<DateTime?> snoozedUntil,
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
                Value<double> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<DateTime?> recordedAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
              }) => DoseEventsCompanion(
                id: id,
                personId: personId,
                scheduleId: scheduleId,
                medicineId: medicineId,
                plannedAt: plannedAt,
                amount: amount,
                status: status,
                takenAt: takenAt,
                recordedAt: recordedAt,
                snoozedUntil: snoozedUntil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                Value<int?> scheduleId = const Value.absent(),
                required int medicineId,
                required DateTime plannedAt,
                Value<double> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> takenAt = const Value.absent(),
                Value<DateTime?> recordedAt = const Value.absent(),
                Value<DateTime?> snoozedUntil = const Value.absent(),
              }) => DoseEventsCompanion.insert(
                id: id,
                personId: personId,
                scheduleId: scheduleId,
                medicineId: medicineId,
                plannedAt: plannedAt,
                amount: amount,
                status: status,
                takenAt: takenAt,
                recordedAt: recordedAt,
                snoozedUntil: snoozedUntil,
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
      Value<double> amount,
    });
typedef $$AsNeededLogsTableUpdateCompanionBuilder =
    AsNeededLogsCompanion Function({
      Value<int> id,
      Value<int> personId,
      Value<int> medicineId,
      Value<DateTime> loggedAt,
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
                Value<double> amount = const Value.absent(),
              }) => AsNeededLogsCompanion(
                id: id,
                personId: personId,
                medicineId: medicineId,
                loggedAt: loggedAt,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int personId,
                required int medicineId,
                required DateTime loggedAt,
                Value<double> amount = const Value.absent(),
              }) => AsNeededLogsCompanion.insert(
                id: id,
                personId: personId,
                medicineId: medicineId,
                loggedAt: loggedAt,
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
      Value<String> morningSlotStart,
      Value<String> afternoonSlotStart,
      Value<String> eveningSlotStart,
      Value<String> nightSlotStart,
      Value<bool> soundEnabled,
      Value<bool> lockScreenPrivacy,
      Value<bool> reducedMotion,
      Value<int> graceWindowMinutes,
      Value<DateTime?> lastBackupDate,
    });
typedef $$UserSettingsTableUpdateCompanionBuilder =
    UserSettingsCompanion Function({
      Value<int> id,
      Value<String> ownerName,
      Value<String> morningSlotStart,
      Value<String> afternoonSlotStart,
      Value<String> eveningSlotStart,
      Value<String> nightSlotStart,
      Value<bool> soundEnabled,
      Value<bool> lockScreenPrivacy,
      Value<bool> reducedMotion,
      Value<int> graceWindowMinutes,
      Value<DateTime?> lastBackupDate,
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

  ColumnFilters<String> get morningSlotStart => $composableBuilder(
    column: $table.morningSlotStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afternoonSlotStart => $composableBuilder(
    column: $table.afternoonSlotStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eveningSlotStart => $composableBuilder(
    column: $table.eveningSlotStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nightSlotStart => $composableBuilder(
    column: $table.nightSlotStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockScreenPrivacy => $composableBuilder(
    column: $table.lockScreenPrivacy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reducedMotion => $composableBuilder(
    column: $table.reducedMotion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get graceWindowMinutes => $composableBuilder(
    column: $table.graceWindowMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBackupDate => $composableBuilder(
    column: $table.lastBackupDate,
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

  ColumnOrderings<String> get morningSlotStart => $composableBuilder(
    column: $table.morningSlotStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afternoonSlotStart => $composableBuilder(
    column: $table.afternoonSlotStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eveningSlotStart => $composableBuilder(
    column: $table.eveningSlotStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nightSlotStart => $composableBuilder(
    column: $table.nightSlotStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockScreenPrivacy => $composableBuilder(
    column: $table.lockScreenPrivacy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reducedMotion => $composableBuilder(
    column: $table.reducedMotion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get graceWindowMinutes => $composableBuilder(
    column: $table.graceWindowMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBackupDate => $composableBuilder(
    column: $table.lastBackupDate,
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

  GeneratedColumn<String> get morningSlotStart => $composableBuilder(
    column: $table.morningSlotStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afternoonSlotStart => $composableBuilder(
    column: $table.afternoonSlotStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eveningSlotStart => $composableBuilder(
    column: $table.eveningSlotStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nightSlotStart => $composableBuilder(
    column: $table.nightSlotStart,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get soundEnabled => $composableBuilder(
    column: $table.soundEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lockScreenPrivacy => $composableBuilder(
    column: $table.lockScreenPrivacy,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reducedMotion => $composableBuilder(
    column: $table.reducedMotion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get graceWindowMinutes => $composableBuilder(
    column: $table.graceWindowMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastBackupDate => $composableBuilder(
    column: $table.lastBackupDate,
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
                Value<String> morningSlotStart = const Value.absent(),
                Value<String> afternoonSlotStart = const Value.absent(),
                Value<String> eveningSlotStart = const Value.absent(),
                Value<String> nightSlotStart = const Value.absent(),
                Value<bool> soundEnabled = const Value.absent(),
                Value<bool> lockScreenPrivacy = const Value.absent(),
                Value<bool> reducedMotion = const Value.absent(),
                Value<int> graceWindowMinutes = const Value.absent(),
                Value<DateTime?> lastBackupDate = const Value.absent(),
              }) => UserSettingsCompanion(
                id: id,
                ownerName: ownerName,
                morningSlotStart: morningSlotStart,
                afternoonSlotStart: afternoonSlotStart,
                eveningSlotStart: eveningSlotStart,
                nightSlotStart: nightSlotStart,
                soundEnabled: soundEnabled,
                lockScreenPrivacy: lockScreenPrivacy,
                reducedMotion: reducedMotion,
                graceWindowMinutes: graceWindowMinutes,
                lastBackupDate: lastBackupDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> ownerName = const Value.absent(),
                Value<String> morningSlotStart = const Value.absent(),
                Value<String> afternoonSlotStart = const Value.absent(),
                Value<String> eveningSlotStart = const Value.absent(),
                Value<String> nightSlotStart = const Value.absent(),
                Value<bool> soundEnabled = const Value.absent(),
                Value<bool> lockScreenPrivacy = const Value.absent(),
                Value<bool> reducedMotion = const Value.absent(),
                Value<int> graceWindowMinutes = const Value.absent(),
                Value<DateTime?> lastBackupDate = const Value.absent(),
              }) => UserSettingsCompanion.insert(
                id: id,
                ownerName: ownerName,
                morningSlotStart: morningSlotStart,
                afternoonSlotStart: afternoonSlotStart,
                eveningSlotStart: eveningSlotStart,
                nightSlotStart: nightSlotStart,
                soundEnabled: soundEnabled,
                lockScreenPrivacy: lockScreenPrivacy,
                reducedMotion: reducedMotion,
                graceWindowMinutes: graceWindowMinutes,
                lastBackupDate: lastBackupDate,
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
