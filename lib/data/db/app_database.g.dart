// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PrayerEventsTable extends PrayerEvents
    with TableInfo<$PrayerEventsTable, PrayerEventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mysteryTypeMeta = const VerificationMeta(
    'mysteryType',
  );
  @override
  late final GeneratedColumn<String> mysteryType = GeneratedColumn<String>(
    'mystery_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _decadeIndexMeta = const VerificationMeta(
    'decadeIndex',
  );
  @override
  late final GeneratedColumn<int> decadeIndex = GeneratedColumn<int>(
    'decade_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMsMeta = const VerificationMeta(
    'completedAtMs',
  );
  @override
  late final GeneratedColumn<int> completedAtMs = GeneratedColumn<int>(
    'completed_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tzOffsetMinutesMeta = const VerificationMeta(
    'tzOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> tzOffsetMinutes = GeneratedColumn<int>(
    'tz_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mysteryType,
    decadeIndex,
    completedAtMs,
    localDate,
    tzOffsetMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerEventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mystery_type')) {
      context.handle(
        _mysteryTypeMeta,
        mysteryType.isAcceptableOrUnknown(
          data['mystery_type']!,
          _mysteryTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mysteryTypeMeta);
    }
    if (data.containsKey('decade_index')) {
      context.handle(
        _decadeIndexMeta,
        decadeIndex.isAcceptableOrUnknown(
          data['decade_index']!,
          _decadeIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_decadeIndexMeta);
    }
    if (data.containsKey('completed_at_ms')) {
      context.handle(
        _completedAtMsMeta,
        completedAtMs.isAcceptableOrUnknown(
          data['completed_at_ms']!,
          _completedAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMsMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('tz_offset_minutes')) {
      context.handle(
        _tzOffsetMinutesMeta,
        tzOffsetMinutes.isAcceptableOrUnknown(
          data['tz_offset_minutes']!,
          _tzOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tzOffsetMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerEventRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerEventRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mysteryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mystery_type'],
      )!,
      decadeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}decade_index'],
      )!,
      completedAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at_ms'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      tzOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tz_offset_minutes'],
      )!,
    );
  }

  @override
  $PrayerEventsTable createAlias(String alias) {
    return $PrayerEventsTable(attachedDatabase, alias);
  }
}

class PrayerEventRecord extends DataClass
    implements Insertable<PrayerEventRecord> {
  final String id;
  final String mysteryType;
  final int decadeIndex;
  final int completedAtMs;
  final String localDate;
  final int tzOffsetMinutes;
  const PrayerEventRecord({
    required this.id,
    required this.mysteryType,
    required this.decadeIndex,
    required this.completedAtMs,
    required this.localDate,
    required this.tzOffsetMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mystery_type'] = Variable<String>(mysteryType);
    map['decade_index'] = Variable<int>(decadeIndex);
    map['completed_at_ms'] = Variable<int>(completedAtMs);
    map['local_date'] = Variable<String>(localDate);
    map['tz_offset_minutes'] = Variable<int>(tzOffsetMinutes);
    return map;
  }

  PrayerEventsCompanion toCompanion(bool nullToAbsent) {
    return PrayerEventsCompanion(
      id: Value(id),
      mysteryType: Value(mysteryType),
      decadeIndex: Value(decadeIndex),
      completedAtMs: Value(completedAtMs),
      localDate: Value(localDate),
      tzOffsetMinutes: Value(tzOffsetMinutes),
    );
  }

  factory PrayerEventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerEventRecord(
      id: serializer.fromJson<String>(json['id']),
      mysteryType: serializer.fromJson<String>(json['mysteryType']),
      decadeIndex: serializer.fromJson<int>(json['decadeIndex']),
      completedAtMs: serializer.fromJson<int>(json['completedAtMs']),
      localDate: serializer.fromJson<String>(json['localDate']),
      tzOffsetMinutes: serializer.fromJson<int>(json['tzOffsetMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mysteryType': serializer.toJson<String>(mysteryType),
      'decadeIndex': serializer.toJson<int>(decadeIndex),
      'completedAtMs': serializer.toJson<int>(completedAtMs),
      'localDate': serializer.toJson<String>(localDate),
      'tzOffsetMinutes': serializer.toJson<int>(tzOffsetMinutes),
    };
  }

  PrayerEventRecord copyWith({
    String? id,
    String? mysteryType,
    int? decadeIndex,
    int? completedAtMs,
    String? localDate,
    int? tzOffsetMinutes,
  }) => PrayerEventRecord(
    id: id ?? this.id,
    mysteryType: mysteryType ?? this.mysteryType,
    decadeIndex: decadeIndex ?? this.decadeIndex,
    completedAtMs: completedAtMs ?? this.completedAtMs,
    localDate: localDate ?? this.localDate,
    tzOffsetMinutes: tzOffsetMinutes ?? this.tzOffsetMinutes,
  );
  PrayerEventRecord copyWithCompanion(PrayerEventsCompanion data) {
    return PrayerEventRecord(
      id: data.id.present ? data.id.value : this.id,
      mysteryType: data.mysteryType.present
          ? data.mysteryType.value
          : this.mysteryType,
      decadeIndex: data.decadeIndex.present
          ? data.decadeIndex.value
          : this.decadeIndex,
      completedAtMs: data.completedAtMs.present
          ? data.completedAtMs.value
          : this.completedAtMs,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      tzOffsetMinutes: data.tzOffsetMinutes.present
          ? data.tzOffsetMinutes.value
          : this.tzOffsetMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerEventRecord(')
          ..write('id: $id, ')
          ..write('mysteryType: $mysteryType, ')
          ..write('decadeIndex: $decadeIndex, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('localDate: $localDate, ')
          ..write('tzOffsetMinutes: $tzOffsetMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mysteryType,
    decadeIndex,
    completedAtMs,
    localDate,
    tzOffsetMinutes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerEventRecord &&
          other.id == this.id &&
          other.mysteryType == this.mysteryType &&
          other.decadeIndex == this.decadeIndex &&
          other.completedAtMs == this.completedAtMs &&
          other.localDate == this.localDate &&
          other.tzOffsetMinutes == this.tzOffsetMinutes);
}

class PrayerEventsCompanion extends UpdateCompanion<PrayerEventRecord> {
  final Value<String> id;
  final Value<String> mysteryType;
  final Value<int> decadeIndex;
  final Value<int> completedAtMs;
  final Value<String> localDate;
  final Value<int> tzOffsetMinutes;
  final Value<int> rowid;
  const PrayerEventsCompanion({
    this.id = const Value.absent(),
    this.mysteryType = const Value.absent(),
    this.decadeIndex = const Value.absent(),
    this.completedAtMs = const Value.absent(),
    this.localDate = const Value.absent(),
    this.tzOffsetMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrayerEventsCompanion.insert({
    required String id,
    required String mysteryType,
    required int decadeIndex,
    required int completedAtMs,
    required String localDate,
    required int tzOffsetMinutes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mysteryType = Value(mysteryType),
       decadeIndex = Value(decadeIndex),
       completedAtMs = Value(completedAtMs),
       localDate = Value(localDate),
       tzOffsetMinutes = Value(tzOffsetMinutes);
  static Insertable<PrayerEventRecord> custom({
    Expression<String>? id,
    Expression<String>? mysteryType,
    Expression<int>? decadeIndex,
    Expression<int>? completedAtMs,
    Expression<String>? localDate,
    Expression<int>? tzOffsetMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mysteryType != null) 'mystery_type': mysteryType,
      if (decadeIndex != null) 'decade_index': decadeIndex,
      if (completedAtMs != null) 'completed_at_ms': completedAtMs,
      if (localDate != null) 'local_date': localDate,
      if (tzOffsetMinutes != null) 'tz_offset_minutes': tzOffsetMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrayerEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? mysteryType,
    Value<int>? decadeIndex,
    Value<int>? completedAtMs,
    Value<String>? localDate,
    Value<int>? tzOffsetMinutes,
    Value<int>? rowid,
  }) {
    return PrayerEventsCompanion(
      id: id ?? this.id,
      mysteryType: mysteryType ?? this.mysteryType,
      decadeIndex: decadeIndex ?? this.decadeIndex,
      completedAtMs: completedAtMs ?? this.completedAtMs,
      localDate: localDate ?? this.localDate,
      tzOffsetMinutes: tzOffsetMinutes ?? this.tzOffsetMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mysteryType.present) {
      map['mystery_type'] = Variable<String>(mysteryType.value);
    }
    if (decadeIndex.present) {
      map['decade_index'] = Variable<int>(decadeIndex.value);
    }
    if (completedAtMs.present) {
      map['completed_at_ms'] = Variable<int>(completedAtMs.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (tzOffsetMinutes.present) {
      map['tz_offset_minutes'] = Variable<int>(tzOffsetMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerEventsCompanion(')
          ..write('id: $id, ')
          ..write('mysteryType: $mysteryType, ')
          ..write('decadeIndex: $decadeIndex, ')
          ..write('completedAtMs: $completedAtMs, ')
          ..write('localDate: $localDate, ')
          ..write('tzOffsetMinutes: $tzOffsetMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrayerSessionsTable extends PrayerSessions
    with TableInfo<$PrayerSessionsTable, PrayerSessionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrayerSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mysteryMeta = const VerificationMeta(
    'mystery',
  );
  @override
  late final GeneratedColumn<String> mystery = GeneratedColumn<String>(
    'mystery',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepIndexMeta = const VerificationMeta(
    'stepIndex',
  );
  @override
  late final GeneratedColumn<int> stepIndex = GeneratedColumn<int>(
    'step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedLocalDateMeta = const VerificationMeta(
    'startedLocalDate',
  );
  @override
  late final GeneratedColumn<String> startedLocalDate = GeneratedColumn<String>(
    'started_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mystery,
    stepIndex,
    startedLocalDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prayer_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrayerSessionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mystery')) {
      context.handle(
        _mysteryMeta,
        mystery.isAcceptableOrUnknown(data['mystery']!, _mysteryMeta),
      );
    } else if (isInserting) {
      context.missing(_mysteryMeta);
    }
    if (data.containsKey('step_index')) {
      context.handle(
        _stepIndexMeta,
        stepIndex.isAcceptableOrUnknown(data['step_index']!, _stepIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIndexMeta);
    }
    if (data.containsKey('started_local_date')) {
      context.handle(
        _startedLocalDateMeta,
        startedLocalDate.isAcceptableOrUnknown(
          data['started_local_date']!,
          _startedLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedLocalDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrayerSessionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrayerSessionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mystery: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mystery'],
      )!,
      stepIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_index'],
      )!,
      startedLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_local_date'],
      )!,
    );
  }

  @override
  $PrayerSessionsTable createAlias(String alias) {
    return $PrayerSessionsTable(attachedDatabase, alias);
  }
}

class PrayerSessionRecord extends DataClass
    implements Insertable<PrayerSessionRecord> {
  final int id;
  final String mystery;
  final int stepIndex;
  final String startedLocalDate;
  const PrayerSessionRecord({
    required this.id,
    required this.mystery,
    required this.stepIndex,
    required this.startedLocalDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mystery'] = Variable<String>(mystery);
    map['step_index'] = Variable<int>(stepIndex);
    map['started_local_date'] = Variable<String>(startedLocalDate);
    return map;
  }

  PrayerSessionsCompanion toCompanion(bool nullToAbsent) {
    return PrayerSessionsCompanion(
      id: Value(id),
      mystery: Value(mystery),
      stepIndex: Value(stepIndex),
      startedLocalDate: Value(startedLocalDate),
    );
  }

  factory PrayerSessionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrayerSessionRecord(
      id: serializer.fromJson<int>(json['id']),
      mystery: serializer.fromJson<String>(json['mystery']),
      stepIndex: serializer.fromJson<int>(json['stepIndex']),
      startedLocalDate: serializer.fromJson<String>(json['startedLocalDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mystery': serializer.toJson<String>(mystery),
      'stepIndex': serializer.toJson<int>(stepIndex),
      'startedLocalDate': serializer.toJson<String>(startedLocalDate),
    };
  }

  PrayerSessionRecord copyWith({
    int? id,
    String? mystery,
    int? stepIndex,
    String? startedLocalDate,
  }) => PrayerSessionRecord(
    id: id ?? this.id,
    mystery: mystery ?? this.mystery,
    stepIndex: stepIndex ?? this.stepIndex,
    startedLocalDate: startedLocalDate ?? this.startedLocalDate,
  );
  PrayerSessionRecord copyWithCompanion(PrayerSessionsCompanion data) {
    return PrayerSessionRecord(
      id: data.id.present ? data.id.value : this.id,
      mystery: data.mystery.present ? data.mystery.value : this.mystery,
      stepIndex: data.stepIndex.present ? data.stepIndex.value : this.stepIndex,
      startedLocalDate: data.startedLocalDate.present
          ? data.startedLocalDate.value
          : this.startedLocalDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrayerSessionRecord(')
          ..write('id: $id, ')
          ..write('mystery: $mystery, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('startedLocalDate: $startedLocalDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, mystery, stepIndex, startedLocalDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrayerSessionRecord &&
          other.id == this.id &&
          other.mystery == this.mystery &&
          other.stepIndex == this.stepIndex &&
          other.startedLocalDate == this.startedLocalDate);
}

class PrayerSessionsCompanion extends UpdateCompanion<PrayerSessionRecord> {
  final Value<int> id;
  final Value<String> mystery;
  final Value<int> stepIndex;
  final Value<String> startedLocalDate;
  const PrayerSessionsCompanion({
    this.id = const Value.absent(),
    this.mystery = const Value.absent(),
    this.stepIndex = const Value.absent(),
    this.startedLocalDate = const Value.absent(),
  });
  PrayerSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String mystery,
    required int stepIndex,
    required String startedLocalDate,
  }) : mystery = Value(mystery),
       stepIndex = Value(stepIndex),
       startedLocalDate = Value(startedLocalDate);
  static Insertable<PrayerSessionRecord> custom({
    Expression<int>? id,
    Expression<String>? mystery,
    Expression<int>? stepIndex,
    Expression<String>? startedLocalDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mystery != null) 'mystery': mystery,
      if (stepIndex != null) 'step_index': stepIndex,
      if (startedLocalDate != null) 'started_local_date': startedLocalDate,
    });
  }

  PrayerSessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? mystery,
    Value<int>? stepIndex,
    Value<String>? startedLocalDate,
  }) {
    return PrayerSessionsCompanion(
      id: id ?? this.id,
      mystery: mystery ?? this.mystery,
      stepIndex: stepIndex ?? this.stepIndex,
      startedLocalDate: startedLocalDate ?? this.startedLocalDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mystery.present) {
      map['mystery'] = Variable<String>(mystery.value);
    }
    if (stepIndex.present) {
      map['step_index'] = Variable<int>(stepIndex.value);
    }
    if (startedLocalDate.present) {
      map['started_local_date'] = Variable<String>(startedLocalDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrayerSessionsCompanion(')
          ..write('id: $id, ')
          ..write('mystery: $mystery, ')
          ..write('stepIndex: $stepIndex, ')
          ..write('startedLocalDate: $startedLocalDate')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRecord(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRecord extends DataClass
    implements Insertable<AppSettingRecord> {
  final String key;
  final String value;
  const AppSettingRecord({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRecord(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRecord copyWith({String? key, String? value}) =>
      AppSettingRecord(key: key ?? this.key, value: value ?? this.value);
  AppSettingRecord copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRecord(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRecord(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRecord &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRecord> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRecord> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PrayerEventsTable prayerEvents = $PrayerEventsTable(this);
  late final $PrayerSessionsTable prayerSessions = $PrayerSessionsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    prayerEvents,
    prayerSessions,
    appSettings,
  ];
}

typedef $$PrayerEventsTableCreateCompanionBuilder =
    PrayerEventsCompanion Function({
      required String id,
      required String mysteryType,
      required int decadeIndex,
      required int completedAtMs,
      required String localDate,
      required int tzOffsetMinutes,
      Value<int> rowid,
    });
typedef $$PrayerEventsTableUpdateCompanionBuilder =
    PrayerEventsCompanion Function({
      Value<String> id,
      Value<String> mysteryType,
      Value<int> decadeIndex,
      Value<int> completedAtMs,
      Value<String> localDate,
      Value<int> tzOffsetMinutes,
      Value<int> rowid,
    });

class $$PrayerEventsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerEventsTable> {
  $$PrayerEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mysteryType => $composableBuilder(
    column: $table.mysteryType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get decadeIndex => $composableBuilder(
    column: $table.decadeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerEventsTable> {
  $$PrayerEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mysteryType => $composableBuilder(
    column: $table.mysteryType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get decadeIndex => $composableBuilder(
    column: $table.decadeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerEventsTable> {
  $$PrayerEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mysteryType => $composableBuilder(
    column: $table.mysteryType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get decadeIndex => $composableBuilder(
    column: $table.decadeIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedAtMs => $composableBuilder(
    column: $table.completedAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get tzOffsetMinutes => $composableBuilder(
    column: $table.tzOffsetMinutes,
    builder: (column) => column,
  );
}

class $$PrayerEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerEventsTable,
          PrayerEventRecord,
          $$PrayerEventsTableFilterComposer,
          $$PrayerEventsTableOrderingComposer,
          $$PrayerEventsTableAnnotationComposer,
          $$PrayerEventsTableCreateCompanionBuilder,
          $$PrayerEventsTableUpdateCompanionBuilder,
          (
            PrayerEventRecord,
            BaseReferences<
              _$AppDatabase,
              $PrayerEventsTable,
              PrayerEventRecord
            >,
          ),
          PrayerEventRecord,
          PrefetchHooks Function()
        > {
  $$PrayerEventsTableTableManager(_$AppDatabase db, $PrayerEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mysteryType = const Value.absent(),
                Value<int> decadeIndex = const Value.absent(),
                Value<int> completedAtMs = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> tzOffsetMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrayerEventsCompanion(
                id: id,
                mysteryType: mysteryType,
                decadeIndex: decadeIndex,
                completedAtMs: completedAtMs,
                localDate: localDate,
                tzOffsetMinutes: tzOffsetMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mysteryType,
                required int decadeIndex,
                required int completedAtMs,
                required String localDate,
                required int tzOffsetMinutes,
                Value<int> rowid = const Value.absent(),
              }) => PrayerEventsCompanion.insert(
                id: id,
                mysteryType: mysteryType,
                decadeIndex: decadeIndex,
                completedAtMs: completedAtMs,
                localDate: localDate,
                tzOffsetMinutes: tzOffsetMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerEventsTable, PrayerEventRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrayerEventsTable,
                    PrayerEventRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerEventsTable,
      PrayerEventRecord,
      $$PrayerEventsTableFilterComposer,
      $$PrayerEventsTableOrderingComposer,
      $$PrayerEventsTableAnnotationComposer,
      $$PrayerEventsTableCreateCompanionBuilder,
      $$PrayerEventsTableUpdateCompanionBuilder,
      (
        PrayerEventRecord,
        BaseReferences<_$AppDatabase, $PrayerEventsTable, PrayerEventRecord>,
      ),
      PrayerEventRecord,
      PrefetchHooks Function()
    >;
typedef $$PrayerSessionsTableCreateCompanionBuilder =
    PrayerSessionsCompanion Function({
      Value<int> id,
      required String mystery,
      required int stepIndex,
      required String startedLocalDate,
    });
typedef $$PrayerSessionsTableUpdateCompanionBuilder =
    PrayerSessionsCompanion Function({
      Value<int> id,
      Value<String> mystery,
      Value<int> stepIndex,
      Value<String> startedLocalDate,
    });

class $$PrayerSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $PrayerSessionsTable> {
  $$PrayerSessionsTableFilterComposer({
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

  ColumnFilters<String> get mystery => $composableBuilder(
    column: $table.mystery,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedLocalDate => $composableBuilder(
    column: $table.startedLocalDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PrayerSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrayerSessionsTable> {
  $$PrayerSessionsTableOrderingComposer({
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

  ColumnOrderings<String> get mystery => $composableBuilder(
    column: $table.mystery,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepIndex => $composableBuilder(
    column: $table.stepIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedLocalDate => $composableBuilder(
    column: $table.startedLocalDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrayerSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrayerSessionsTable> {
  $$PrayerSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mystery =>
      $composableBuilder(column: $table.mystery, builder: (column) => column);

  GeneratedColumn<int> get stepIndex =>
      $composableBuilder(column: $table.stepIndex, builder: (column) => column);

  GeneratedColumn<String> get startedLocalDate => $composableBuilder(
    column: $table.startedLocalDate,
    builder: (column) => column,
  );
}

class $$PrayerSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrayerSessionsTable,
          PrayerSessionRecord,
          $$PrayerSessionsTableFilterComposer,
          $$PrayerSessionsTableOrderingComposer,
          $$PrayerSessionsTableAnnotationComposer,
          $$PrayerSessionsTableCreateCompanionBuilder,
          $$PrayerSessionsTableUpdateCompanionBuilder,
          (
            PrayerSessionRecord,
            BaseReferences<
              _$AppDatabase,
              $PrayerSessionsTable,
              PrayerSessionRecord
            >,
          ),
          PrayerSessionRecord,
          PrefetchHooks Function()
        > {
  $$PrayerSessionsTableTableManager(
    _$AppDatabase db,
    $PrayerSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrayerSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrayerSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrayerSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> mystery = const Value.absent(),
                Value<int> stepIndex = const Value.absent(),
                Value<String> startedLocalDate = const Value.absent(),
              }) => PrayerSessionsCompanion(
                id: id,
                mystery: mystery,
                stepIndex: stepIndex,
                startedLocalDate: startedLocalDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String mystery,
                required int stepIndex,
                required String startedLocalDate,
              }) => PrayerSessionsCompanion.insert(
                id: id,
                mystery: mystery,
                stepIndex: stepIndex,
                startedLocalDate: startedLocalDate,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrayerSessionsTable, PrayerSessionRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PrayerSessionsTable,
                    PrayerSessionRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PrayerSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrayerSessionsTable,
      PrayerSessionRecord,
      $$PrayerSessionsTableFilterComposer,
      $$PrayerSessionsTableOrderingComposer,
      $$PrayerSessionsTableAnnotationComposer,
      $$PrayerSessionsTableCreateCompanionBuilder,
      $$PrayerSessionsTableUpdateCompanionBuilder,
      (
        PrayerSessionRecord,
        BaseReferences<
          _$AppDatabase,
          $PrayerSessionsTable,
          PrayerSessionRecord
        >,
      ),
      PrayerSessionRecord,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRecord,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRecord,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRecord>,
          ),
          AppSettingRecord,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRecord,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRecord,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRecord>,
      ),
      AppSettingRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PrayerEventsTableTableManager get prayerEvents =>
      $$PrayerEventsTableTableManager(_db, _db.prayerEvents);
  $$PrayerSessionsTableTableManager get prayerSessions =>
      $$PrayerSessionsTableTableManager(_db, _db.prayerSessions);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
