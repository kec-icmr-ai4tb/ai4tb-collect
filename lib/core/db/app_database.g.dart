// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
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
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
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

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(SettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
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
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ParticipantsTable extends Participants
    with TableInfo<$ParticipantsTable, ParticipantRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParticipantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteCodeMeta = const VerificationMeta(
    'siteCode',
  );
  @override
  late final GeneratedColumn<String> siteCode = GeneratedColumn<String>(
    'site_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<int> serial = GeneratedColumn<int>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _datasetIdMeta = const VerificationMeta(
    'datasetId',
  );
  @override
  late final GeneratedColumn<String> datasetId = GeneratedColumn<String>(
    'dataset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datasetSerialMeta = const VerificationMeta(
    'datasetSerial',
  );
  @override
  late final GeneratedColumn<int> datasetSerial = GeneratedColumn<int>(
    'dataset_serial',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cohortMeta = const VerificationMeta('cohort');
  @override
  late final GeneratedColumn<String> cohort = GeneratedColumn<String>(
    'cohort',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excludedMeta = const VerificationMeta(
    'excluded',
  );
  @override
  late final GeneratedColumn<bool> excluded = GeneratedColumn<bool>(
    'excluded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excluded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _excludedReasonMeta = const VerificationMeta(
    'excludedReason',
  );
  @override
  late final GeneratedColumn<String> excludedReason = GeneratedColumn<String>(
    'excluded_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excludedAtMeta = const VerificationMeta(
    'excludedAt',
  );
  @override
  late final GeneratedColumn<DateTime> excludedAt = GeneratedColumn<DateTime>(
    'excluded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excludedByMeta = const VerificationMeta(
    'excludedBy',
  );
  @override
  late final GeneratedColumn<String> excludedBy = GeneratedColumn<String>(
    'excluded_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exportedAtMeta = const VerificationMeta(
    'exportedAt',
  );
  @override
  late final GeneratedColumn<DateTime> exportedAt = GeneratedColumn<DateTime>(
    'exported_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    studyId,
    siteCode,
    serial,
    datasetId,
    datasetSerial,
    cohort,
    isTest,
    createdBy,
    createdAt,
    excluded,
    excludedReason,
    excludedAt,
    excludedBy,
    exportedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'participants';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParticipantRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
    if (data.containsKey('site_code')) {
      context.handle(
        _siteCodeMeta,
        siteCode.isAcceptableOrUnknown(data['site_code']!, _siteCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_siteCodeMeta);
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    } else if (isInserting) {
      context.missing(_serialMeta);
    }
    if (data.containsKey('dataset_id')) {
      context.handle(
        _datasetIdMeta,
        datasetId.isAcceptableOrUnknown(data['dataset_id']!, _datasetIdMeta),
      );
    }
    if (data.containsKey('dataset_serial')) {
      context.handle(
        _datasetSerialMeta,
        datasetSerial.isAcceptableOrUnknown(
          data['dataset_serial']!,
          _datasetSerialMeta,
        ),
      );
    }
    if (data.containsKey('cohort')) {
      context.handle(
        _cohortMeta,
        cohort.isAcceptableOrUnknown(data['cohort']!, _cohortMeta),
      );
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('excluded')) {
      context.handle(
        _excludedMeta,
        excluded.isAcceptableOrUnknown(data['excluded']!, _excludedMeta),
      );
    }
    if (data.containsKey('excluded_reason')) {
      context.handle(
        _excludedReasonMeta,
        excludedReason.isAcceptableOrUnknown(
          data['excluded_reason']!,
          _excludedReasonMeta,
        ),
      );
    }
    if (data.containsKey('excluded_at')) {
      context.handle(
        _excludedAtMeta,
        excludedAt.isAcceptableOrUnknown(data['excluded_at']!, _excludedAtMeta),
      );
    }
    if (data.containsKey('excluded_by')) {
      context.handle(
        _excludedByMeta,
        excludedBy.isAcceptableOrUnknown(data['excluded_by']!, _excludedByMeta),
      );
    }
    if (data.containsKey('exported_at')) {
      context.handle(
        _exportedAtMeta,
        exportedAt.isAcceptableOrUnknown(data['exported_at']!, _exportedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {studyId};
  @override
  ParticipantRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParticipantRow(
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      siteCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_code'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial'],
      )!,
      datasetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dataset_id'],
      ),
      datasetSerial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dataset_serial'],
      ),
      cohort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cohort'],
      ),
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      excluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excluded'],
      )!,
      excludedReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excluded_reason'],
      ),
      excludedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluded_at'],
      ),
      excludedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excluded_by'],
      ),
      exportedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}exported_at'],
      ),
    );
  }

  @override
  $ParticipantsTable createAlias(String alias) {
    return $ParticipantsTable(attachedDatabase, alias);
  }
}

class ParticipantRow extends DataClass implements Insertable<ParticipantRow> {
  /// The hub ID, e.g. `HUB-0001`: one series per hub.
  final String studyId;
  final String siteCode;
  final int serial;

  /// The overall dataset ID, e.g. `AI4TB-0001`: one series across all hubs, given with the study ID.
  /// Null only for a moment while an older database is upgraded.
  final String? datasetId;
  final int? datasetSerial;
  final String? cohort;
  final bool isTest;
  final String createdBy;
  final DateTime createdAt;

  /// Set aside from the dataset with a reason. The data itself is kept.
  final bool excluded;
  final String? excludedReason;
  final DateTime? excludedAt;
  final String? excludedBy;

  /// When the participant was last included in an export file.
  final DateTime? exportedAt;
  const ParticipantRow({
    required this.studyId,
    required this.siteCode,
    required this.serial,
    this.datasetId,
    this.datasetSerial,
    this.cohort,
    required this.isTest,
    required this.createdBy,
    required this.createdAt,
    required this.excluded,
    this.excludedReason,
    this.excludedAt,
    this.excludedBy,
    this.exportedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['study_id'] = Variable<String>(studyId);
    map['site_code'] = Variable<String>(siteCode);
    map['serial'] = Variable<int>(serial);
    if (!nullToAbsent || datasetId != null) {
      map['dataset_id'] = Variable<String>(datasetId);
    }
    if (!nullToAbsent || datasetSerial != null) {
      map['dataset_serial'] = Variable<int>(datasetSerial);
    }
    if (!nullToAbsent || cohort != null) {
      map['cohort'] = Variable<String>(cohort);
    }
    map['is_test'] = Variable<bool>(isTest);
    map['created_by'] = Variable<String>(createdBy);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['excluded'] = Variable<bool>(excluded);
    if (!nullToAbsent || excludedReason != null) {
      map['excluded_reason'] = Variable<String>(excludedReason);
    }
    if (!nullToAbsent || excludedAt != null) {
      map['excluded_at'] = Variable<DateTime>(excludedAt);
    }
    if (!nullToAbsent || excludedBy != null) {
      map['excluded_by'] = Variable<String>(excludedBy);
    }
    if (!nullToAbsent || exportedAt != null) {
      map['exported_at'] = Variable<DateTime>(exportedAt);
    }
    return map;
  }

  ParticipantsCompanion toCompanion(bool nullToAbsent) {
    return ParticipantsCompanion(
      studyId: Value(studyId),
      siteCode: Value(siteCode),
      serial: Value(serial),
      datasetId: datasetId == null && nullToAbsent
          ? const Value.absent()
          : Value(datasetId),
      datasetSerial: datasetSerial == null && nullToAbsent
          ? const Value.absent()
          : Value(datasetSerial),
      cohort: cohort == null && nullToAbsent
          ? const Value.absent()
          : Value(cohort),
      isTest: Value(isTest),
      createdBy: Value(createdBy),
      createdAt: Value(createdAt),
      excluded: Value(excluded),
      excludedReason: excludedReason == null && nullToAbsent
          ? const Value.absent()
          : Value(excludedReason),
      excludedAt: excludedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(excludedAt),
      excludedBy: excludedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(excludedBy),
      exportedAt: exportedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(exportedAt),
    );
  }

  factory ParticipantRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParticipantRow(
      studyId: serializer.fromJson<String>(json['studyId']),
      siteCode: serializer.fromJson<String>(json['siteCode']),
      serial: serializer.fromJson<int>(json['serial']),
      datasetId: serializer.fromJson<String?>(json['datasetId']),
      datasetSerial: serializer.fromJson<int?>(json['datasetSerial']),
      cohort: serializer.fromJson<String?>(json['cohort']),
      isTest: serializer.fromJson<bool>(json['isTest']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      excluded: serializer.fromJson<bool>(json['excluded']),
      excludedReason: serializer.fromJson<String?>(json['excludedReason']),
      excludedAt: serializer.fromJson<DateTime?>(json['excludedAt']),
      excludedBy: serializer.fromJson<String?>(json['excludedBy']),
      exportedAt: serializer.fromJson<DateTime?>(json['exportedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'studyId': serializer.toJson<String>(studyId),
      'siteCode': serializer.toJson<String>(siteCode),
      'serial': serializer.toJson<int>(serial),
      'datasetId': serializer.toJson<String?>(datasetId),
      'datasetSerial': serializer.toJson<int?>(datasetSerial),
      'cohort': serializer.toJson<String?>(cohort),
      'isTest': serializer.toJson<bool>(isTest),
      'createdBy': serializer.toJson<String>(createdBy),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'excluded': serializer.toJson<bool>(excluded),
      'excludedReason': serializer.toJson<String?>(excludedReason),
      'excludedAt': serializer.toJson<DateTime?>(excludedAt),
      'excludedBy': serializer.toJson<String?>(excludedBy),
      'exportedAt': serializer.toJson<DateTime?>(exportedAt),
    };
  }

  ParticipantRow copyWith({
    String? studyId,
    String? siteCode,
    int? serial,
    Value<String?> datasetId = const Value.absent(),
    Value<int?> datasetSerial = const Value.absent(),
    Value<String?> cohort = const Value.absent(),
    bool? isTest,
    String? createdBy,
    DateTime? createdAt,
    bool? excluded,
    Value<String?> excludedReason = const Value.absent(),
    Value<DateTime?> excludedAt = const Value.absent(),
    Value<String?> excludedBy = const Value.absent(),
    Value<DateTime?> exportedAt = const Value.absent(),
  }) => ParticipantRow(
    studyId: studyId ?? this.studyId,
    siteCode: siteCode ?? this.siteCode,
    serial: serial ?? this.serial,
    datasetId: datasetId.present ? datasetId.value : this.datasetId,
    datasetSerial: datasetSerial.present
        ? datasetSerial.value
        : this.datasetSerial,
    cohort: cohort.present ? cohort.value : this.cohort,
    isTest: isTest ?? this.isTest,
    createdBy: createdBy ?? this.createdBy,
    createdAt: createdAt ?? this.createdAt,
    excluded: excluded ?? this.excluded,
    excludedReason: excludedReason.present
        ? excludedReason.value
        : this.excludedReason,
    excludedAt: excludedAt.present ? excludedAt.value : this.excludedAt,
    excludedBy: excludedBy.present ? excludedBy.value : this.excludedBy,
    exportedAt: exportedAt.present ? exportedAt.value : this.exportedAt,
  );
  ParticipantRow copyWithCompanion(ParticipantsCompanion data) {
    return ParticipantRow(
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      siteCode: data.siteCode.present ? data.siteCode.value : this.siteCode,
      serial: data.serial.present ? data.serial.value : this.serial,
      datasetId: data.datasetId.present ? data.datasetId.value : this.datasetId,
      datasetSerial: data.datasetSerial.present
          ? data.datasetSerial.value
          : this.datasetSerial,
      cohort: data.cohort.present ? data.cohort.value : this.cohort,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      excluded: data.excluded.present ? data.excluded.value : this.excluded,
      excludedReason: data.excludedReason.present
          ? data.excludedReason.value
          : this.excludedReason,
      excludedAt: data.excludedAt.present
          ? data.excludedAt.value
          : this.excludedAt,
      excludedBy: data.excludedBy.present
          ? data.excludedBy.value
          : this.excludedBy,
      exportedAt: data.exportedAt.present
          ? data.exportedAt.value
          : this.exportedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParticipantRow(')
          ..write('studyId: $studyId, ')
          ..write('siteCode: $siteCode, ')
          ..write('serial: $serial, ')
          ..write('datasetId: $datasetId, ')
          ..write('datasetSerial: $datasetSerial, ')
          ..write('cohort: $cohort, ')
          ..write('isTest: $isTest, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('excluded: $excluded, ')
          ..write('excludedReason: $excludedReason, ')
          ..write('excludedAt: $excludedAt, ')
          ..write('excludedBy: $excludedBy, ')
          ..write('exportedAt: $exportedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    studyId,
    siteCode,
    serial,
    datasetId,
    datasetSerial,
    cohort,
    isTest,
    createdBy,
    createdAt,
    excluded,
    excludedReason,
    excludedAt,
    excludedBy,
    exportedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParticipantRow &&
          other.studyId == this.studyId &&
          other.siteCode == this.siteCode &&
          other.serial == this.serial &&
          other.datasetId == this.datasetId &&
          other.datasetSerial == this.datasetSerial &&
          other.cohort == this.cohort &&
          other.isTest == this.isTest &&
          other.createdBy == this.createdBy &&
          other.createdAt == this.createdAt &&
          other.excluded == this.excluded &&
          other.excludedReason == this.excludedReason &&
          other.excludedAt == this.excludedAt &&
          other.excludedBy == this.excludedBy &&
          other.exportedAt == this.exportedAt);
}

class ParticipantsCompanion extends UpdateCompanion<ParticipantRow> {
  final Value<String> studyId;
  final Value<String> siteCode;
  final Value<int> serial;
  final Value<String?> datasetId;
  final Value<int?> datasetSerial;
  final Value<String?> cohort;
  final Value<bool> isTest;
  final Value<String> createdBy;
  final Value<DateTime> createdAt;
  final Value<bool> excluded;
  final Value<String?> excludedReason;
  final Value<DateTime?> excludedAt;
  final Value<String?> excludedBy;
  final Value<DateTime?> exportedAt;
  final Value<int> rowid;
  const ParticipantsCompanion({
    this.studyId = const Value.absent(),
    this.siteCode = const Value.absent(),
    this.serial = const Value.absent(),
    this.datasetId = const Value.absent(),
    this.datasetSerial = const Value.absent(),
    this.cohort = const Value.absent(),
    this.isTest = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.excluded = const Value.absent(),
    this.excludedReason = const Value.absent(),
    this.excludedAt = const Value.absent(),
    this.excludedBy = const Value.absent(),
    this.exportedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ParticipantsCompanion.insert({
    required String studyId,
    required String siteCode,
    required int serial,
    this.datasetId = const Value.absent(),
    this.datasetSerial = const Value.absent(),
    this.cohort = const Value.absent(),
    required bool isTest,
    required String createdBy,
    required DateTime createdAt,
    this.excluded = const Value.absent(),
    this.excludedReason = const Value.absent(),
    this.excludedAt = const Value.absent(),
    this.excludedBy = const Value.absent(),
    this.exportedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : studyId = Value(studyId),
       siteCode = Value(siteCode),
       serial = Value(serial),
       isTest = Value(isTest),
       createdBy = Value(createdBy),
       createdAt = Value(createdAt);
  static Insertable<ParticipantRow> custom({
    Expression<String>? studyId,
    Expression<String>? siteCode,
    Expression<int>? serial,
    Expression<String>? datasetId,
    Expression<int>? datasetSerial,
    Expression<String>? cohort,
    Expression<bool>? isTest,
    Expression<String>? createdBy,
    Expression<DateTime>? createdAt,
    Expression<bool>? excluded,
    Expression<String>? excludedReason,
    Expression<DateTime>? excludedAt,
    Expression<String>? excludedBy,
    Expression<DateTime>? exportedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (studyId != null) 'study_id': studyId,
      if (siteCode != null) 'site_code': siteCode,
      if (serial != null) 'serial': serial,
      if (datasetId != null) 'dataset_id': datasetId,
      if (datasetSerial != null) 'dataset_serial': datasetSerial,
      if (cohort != null) 'cohort': cohort,
      if (isTest != null) 'is_test': isTest,
      if (createdBy != null) 'created_by': createdBy,
      if (createdAt != null) 'created_at': createdAt,
      if (excluded != null) 'excluded': excluded,
      if (excludedReason != null) 'excluded_reason': excludedReason,
      if (excludedAt != null) 'excluded_at': excludedAt,
      if (excludedBy != null) 'excluded_by': excludedBy,
      if (exportedAt != null) 'exported_at': exportedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ParticipantsCompanion copyWith({
    Value<String>? studyId,
    Value<String>? siteCode,
    Value<int>? serial,
    Value<String?>? datasetId,
    Value<int?>? datasetSerial,
    Value<String?>? cohort,
    Value<bool>? isTest,
    Value<String>? createdBy,
    Value<DateTime>? createdAt,
    Value<bool>? excluded,
    Value<String?>? excludedReason,
    Value<DateTime?>? excludedAt,
    Value<String?>? excludedBy,
    Value<DateTime?>? exportedAt,
    Value<int>? rowid,
  }) {
    return ParticipantsCompanion(
      studyId: studyId ?? this.studyId,
      siteCode: siteCode ?? this.siteCode,
      serial: serial ?? this.serial,
      datasetId: datasetId ?? this.datasetId,
      datasetSerial: datasetSerial ?? this.datasetSerial,
      cohort: cohort ?? this.cohort,
      isTest: isTest ?? this.isTest,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      excluded: excluded ?? this.excluded,
      excludedReason: excludedReason ?? this.excludedReason,
      excludedAt: excludedAt ?? this.excludedAt,
      excludedBy: excludedBy ?? this.excludedBy,
      exportedAt: exportedAt ?? this.exportedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (siteCode.present) {
      map['site_code'] = Variable<String>(siteCode.value);
    }
    if (serial.present) {
      map['serial'] = Variable<int>(serial.value);
    }
    if (datasetId.present) {
      map['dataset_id'] = Variable<String>(datasetId.value);
    }
    if (datasetSerial.present) {
      map['dataset_serial'] = Variable<int>(datasetSerial.value);
    }
    if (cohort.present) {
      map['cohort'] = Variable<String>(cohort.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (excluded.present) {
      map['excluded'] = Variable<bool>(excluded.value);
    }
    if (excludedReason.present) {
      map['excluded_reason'] = Variable<String>(excludedReason.value);
    }
    if (excludedAt.present) {
      map['excluded_at'] = Variable<DateTime>(excludedAt.value);
    }
    if (excludedBy.present) {
      map['excluded_by'] = Variable<String>(excludedBy.value);
    }
    if (exportedAt.present) {
      map['exported_at'] = Variable<DateTime>(exportedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParticipantsCompanion(')
          ..write('studyId: $studyId, ')
          ..write('siteCode: $siteCode, ')
          ..write('serial: $serial, ')
          ..write('datasetId: $datasetId, ')
          ..write('datasetSerial: $datasetSerial, ')
          ..write('cohort: $cohort, ')
          ..write('isTest: $isTest, ')
          ..write('createdBy: $createdBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('excluded: $excluded, ')
          ..write('excludedReason: $excludedReason, ')
          ..write('excludedAt: $excludedAt, ')
          ..write('excludedBy: $excludedBy, ')
          ..write('exportedAt: $exportedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IdentifiersTable extends Identifiers
    with TableInfo<$IdentifiersTable, IdentifierRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IdentifiersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [studyId, key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'identifiers';
  @override
  VerificationContext validateIntegrity(
    Insertable<IdentifierRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {studyId, key};
  @override
  IdentifierRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IdentifierRow(
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $IdentifiersTable createAlias(String alias) {
    return $IdentifiersTable(attachedDatabase, alias);
  }
}

class IdentifierRow extends DataClass implements Insertable<IdentifierRow> {
  final String studyId;
  final String key;
  final String value;
  final DateTime updatedAt;
  const IdentifierRow({
    required this.studyId,
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['study_id'] = Variable<String>(studyId);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  IdentifiersCompanion toCompanion(bool nullToAbsent) {
    return IdentifiersCompanion(
      studyId: Value(studyId),
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory IdentifierRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IdentifierRow(
      studyId: serializer.fromJson<String>(json['studyId']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'studyId': serializer.toJson<String>(studyId),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  IdentifierRow copyWith({
    String? studyId,
    String? key,
    String? value,
    DateTime? updatedAt,
  }) => IdentifierRow(
    studyId: studyId ?? this.studyId,
    key: key ?? this.key,
    value: value ?? this.value,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  IdentifierRow copyWithCompanion(IdentifiersCompanion data) {
    return IdentifierRow(
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IdentifierRow(')
          ..write('studyId: $studyId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(studyId, key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IdentifierRow &&
          other.studyId == this.studyId &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class IdentifiersCompanion extends UpdateCompanion<IdentifierRow> {
  final Value<String> studyId;
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const IdentifiersCompanion({
    this.studyId = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IdentifiersCompanion.insert({
    required String studyId,
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : studyId = Value(studyId),
       key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<IdentifierRow> custom({
    Expression<String>? studyId,
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (studyId != null) 'study_id': studyId,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IdentifiersCompanion copyWith({
    Value<String>? studyId,
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return IdentifiersCompanion(
      studyId: studyId ?? this.studyId,
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdentifiersCompanion(')
          ..write('studyId: $studyId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisitsTable extends Visits with TableInfo<$VisitsTable, VisitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
  static const VerificationMeta _formIdMeta = const VerificationMeta('formId');
  @override
  late final GeneratedColumn<String> formId = GeneratedColumn<String>(
    'form_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endReasonMeta = const VerificationMeta(
    'endReason',
  );
  @override
  late final GeneratedColumn<String> endReason = GeneratedColumn<String>(
    'end_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentStepMeta = const VerificationMeta(
    'currentStep',
  );
  @override
  late final GeneratedColumn<int> currentStep = GeneratedColumn<int>(
    'current_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siteCodeMeta = const VerificationMeta(
    'siteCode',
  );
  @override
  late final GeneratedColumn<String> siteCode = GeneratedColumn<String>(
    'site_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceModelMeta = const VerificationMeta(
    'deviceModel',
  );
  @override
  late final GeneratedColumn<String> deviceModel = GeneratedColumn<String>(
    'device_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _androidVersionMeta = const VerificationMeta(
    'androidVersion',
  );
  @override
  late final GeneratedColumn<String> androidVersion = GeneratedColumn<String>(
    'android_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operatorIdMeta = const VerificationMeta(
    'operatorId',
  );
  @override
  late final GeneratedColumn<String> operatorId = GeneratedColumn<String>(
    'operator_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studyId,
    formId,
    formVersion,
    status,
    endReason,
    currentStep,
    siteCode,
    deviceId,
    deviceModel,
    androidVersion,
    appVersion,
    operatorId,
    isTest,
    createdAt,
    updatedAt,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visits';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    }
    if (data.containsKey('form_id')) {
      context.handle(
        _formIdMeta,
        formId.isAcceptableOrUnknown(data['form_id']!, _formIdMeta),
      );
    } else if (isInserting) {
      context.missing(_formIdMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('end_reason')) {
      context.handle(
        _endReasonMeta,
        endReason.isAcceptableOrUnknown(data['end_reason']!, _endReasonMeta),
      );
    }
    if (data.containsKey('current_step')) {
      context.handle(
        _currentStepMeta,
        currentStep.isAcceptableOrUnknown(
          data['current_step']!,
          _currentStepMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentStepMeta);
    }
    if (data.containsKey('site_code')) {
      context.handle(
        _siteCodeMeta,
        siteCode.isAcceptableOrUnknown(data['site_code']!, _siteCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_siteCodeMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_model')) {
      context.handle(
        _deviceModelMeta,
        deviceModel.isAcceptableOrUnknown(
          data['device_model']!,
          _deviceModelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deviceModelMeta);
    }
    if (data.containsKey('android_version')) {
      context.handle(
        _androidVersionMeta,
        androidVersion.isAcceptableOrUnknown(
          data['android_version']!,
          _androidVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_androidVersionMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('operator_id')) {
      context.handle(
        _operatorIdMeta,
        operatorId.isAcceptableOrUnknown(data['operator_id']!, _operatorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_operatorIdMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      ),
      formId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_id'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      endReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_reason'],
      ),
      currentStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_step'],
      )!,
      siteCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}site_code'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deviceModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_model'],
      )!,
      androidVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}android_version'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      operatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator_id'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $VisitsTable createAlias(String alias) {
    return $VisitsTable(attachedDatabase, alias);
  }
}

class VisitRow extends DataClass implements Insertable<VisitRow> {
  final String id;
  final String? studyId;
  final String formId;
  final String formVersion;
  final String status;
  final String? endReason;
  final int currentStep;
  final String siteCode;
  final String deviceId;
  final String deviceModel;
  final String androidVersion;
  final String appVersion;
  final String operatorId;
  final bool isTest;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Set when the visit is finished and locked.
  final DateTime? completedAt;
  const VisitRow({
    required this.id,
    this.studyId,
    required this.formId,
    required this.formVersion,
    required this.status,
    this.endReason,
    required this.currentStep,
    required this.siteCode,
    required this.deviceId,
    required this.deviceModel,
    required this.androidVersion,
    required this.appVersion,
    required this.operatorId,
    required this.isTest,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || studyId != null) {
      map['study_id'] = Variable<String>(studyId);
    }
    map['form_id'] = Variable<String>(formId);
    map['form_version'] = Variable<String>(formVersion);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || endReason != null) {
      map['end_reason'] = Variable<String>(endReason);
    }
    map['current_step'] = Variable<int>(currentStep);
    map['site_code'] = Variable<String>(siteCode);
    map['device_id'] = Variable<String>(deviceId);
    map['device_model'] = Variable<String>(deviceModel);
    map['android_version'] = Variable<String>(androidVersion);
    map['app_version'] = Variable<String>(appVersion);
    map['operator_id'] = Variable<String>(operatorId);
    map['is_test'] = Variable<bool>(isTest);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  VisitsCompanion toCompanion(bool nullToAbsent) {
    return VisitsCompanion(
      id: Value(id),
      studyId: studyId == null && nullToAbsent
          ? const Value.absent()
          : Value(studyId),
      formId: Value(formId),
      formVersion: Value(formVersion),
      status: Value(status),
      endReason: endReason == null && nullToAbsent
          ? const Value.absent()
          : Value(endReason),
      currentStep: Value(currentStep),
      siteCode: Value(siteCode),
      deviceId: Value(deviceId),
      deviceModel: Value(deviceModel),
      androidVersion: Value(androidVersion),
      appVersion: Value(appVersion),
      operatorId: Value(operatorId),
      isTest: Value(isTest),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory VisitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitRow(
      id: serializer.fromJson<String>(json['id']),
      studyId: serializer.fromJson<String?>(json['studyId']),
      formId: serializer.fromJson<String>(json['formId']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      status: serializer.fromJson<String>(json['status']),
      endReason: serializer.fromJson<String?>(json['endReason']),
      currentStep: serializer.fromJson<int>(json['currentStep']),
      siteCode: serializer.fromJson<String>(json['siteCode']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceModel: serializer.fromJson<String>(json['deviceModel']),
      androidVersion: serializer.fromJson<String>(json['androidVersion']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      operatorId: serializer.fromJson<String>(json['operatorId']),
      isTest: serializer.fromJson<bool>(json['isTest']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'studyId': serializer.toJson<String?>(studyId),
      'formId': serializer.toJson<String>(formId),
      'formVersion': serializer.toJson<String>(formVersion),
      'status': serializer.toJson<String>(status),
      'endReason': serializer.toJson<String?>(endReason),
      'currentStep': serializer.toJson<int>(currentStep),
      'siteCode': serializer.toJson<String>(siteCode),
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceModel': serializer.toJson<String>(deviceModel),
      'androidVersion': serializer.toJson<String>(androidVersion),
      'appVersion': serializer.toJson<String>(appVersion),
      'operatorId': serializer.toJson<String>(operatorId),
      'isTest': serializer.toJson<bool>(isTest),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  VisitRow copyWith({
    String? id,
    Value<String?> studyId = const Value.absent(),
    String? formId,
    String? formVersion,
    String? status,
    Value<String?> endReason = const Value.absent(),
    int? currentStep,
    String? siteCode,
    String? deviceId,
    String? deviceModel,
    String? androidVersion,
    String? appVersion,
    String? operatorId,
    bool? isTest,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => VisitRow(
    id: id ?? this.id,
    studyId: studyId.present ? studyId.value : this.studyId,
    formId: formId ?? this.formId,
    formVersion: formVersion ?? this.formVersion,
    status: status ?? this.status,
    endReason: endReason.present ? endReason.value : this.endReason,
    currentStep: currentStep ?? this.currentStep,
    siteCode: siteCode ?? this.siteCode,
    deviceId: deviceId ?? this.deviceId,
    deviceModel: deviceModel ?? this.deviceModel,
    androidVersion: androidVersion ?? this.androidVersion,
    appVersion: appVersion ?? this.appVersion,
    operatorId: operatorId ?? this.operatorId,
    isTest: isTest ?? this.isTest,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  VisitRow copyWithCompanion(VisitsCompanion data) {
    return VisitRow(
      id: data.id.present ? data.id.value : this.id,
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      formId: data.formId.present ? data.formId.value : this.formId,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      status: data.status.present ? data.status.value : this.status,
      endReason: data.endReason.present ? data.endReason.value : this.endReason,
      currentStep: data.currentStep.present
          ? data.currentStep.value
          : this.currentStep,
      siteCode: data.siteCode.present ? data.siteCode.value : this.siteCode,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceModel: data.deviceModel.present
          ? data.deviceModel.value
          : this.deviceModel,
      androidVersion: data.androidVersion.present
          ? data.androidVersion.value
          : this.androidVersion,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      operatorId: data.operatorId.present
          ? data.operatorId.value
          : this.operatorId,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitRow(')
          ..write('id: $id, ')
          ..write('studyId: $studyId, ')
          ..write('formId: $formId, ')
          ..write('formVersion: $formVersion, ')
          ..write('status: $status, ')
          ..write('endReason: $endReason, ')
          ..write('currentStep: $currentStep, ')
          ..write('siteCode: $siteCode, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceModel: $deviceModel, ')
          ..write('androidVersion: $androidVersion, ')
          ..write('appVersion: $appVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('isTest: $isTest, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studyId,
    formId,
    formVersion,
    status,
    endReason,
    currentStep,
    siteCode,
    deviceId,
    deviceModel,
    androidVersion,
    appVersion,
    operatorId,
    isTest,
    createdAt,
    updatedAt,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitRow &&
          other.id == this.id &&
          other.studyId == this.studyId &&
          other.formId == this.formId &&
          other.formVersion == this.formVersion &&
          other.status == this.status &&
          other.endReason == this.endReason &&
          other.currentStep == this.currentStep &&
          other.siteCode == this.siteCode &&
          other.deviceId == this.deviceId &&
          other.deviceModel == this.deviceModel &&
          other.androidVersion == this.androidVersion &&
          other.appVersion == this.appVersion &&
          other.operatorId == this.operatorId &&
          other.isTest == this.isTest &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt);
}

class VisitsCompanion extends UpdateCompanion<VisitRow> {
  final Value<String> id;
  final Value<String?> studyId;
  final Value<String> formId;
  final Value<String> formVersion;
  final Value<String> status;
  final Value<String?> endReason;
  final Value<int> currentStep;
  final Value<String> siteCode;
  final Value<String> deviceId;
  final Value<String> deviceModel;
  final Value<String> androidVersion;
  final Value<String> appVersion;
  final Value<String> operatorId;
  final Value<bool> isTest;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const VisitsCompanion({
    this.id = const Value.absent(),
    this.studyId = const Value.absent(),
    this.formId = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.endReason = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.siteCode = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceModel = const Value.absent(),
    this.androidVersion = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.operatorId = const Value.absent(),
    this.isTest = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisitsCompanion.insert({
    required String id,
    this.studyId = const Value.absent(),
    required String formId,
    required String formVersion,
    required String status,
    this.endReason = const Value.absent(),
    required int currentStep,
    required String siteCode,
    required String deviceId,
    required String deviceModel,
    required String androidVersion,
    required String appVersion,
    required String operatorId,
    required bool isTest,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       formId = Value(formId),
       formVersion = Value(formVersion),
       status = Value(status),
       currentStep = Value(currentStep),
       siteCode = Value(siteCode),
       deviceId = Value(deviceId),
       deviceModel = Value(deviceModel),
       androidVersion = Value(androidVersion),
       appVersion = Value(appVersion),
       operatorId = Value(operatorId),
       isTest = Value(isTest),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<VisitRow> custom({
    Expression<String>? id,
    Expression<String>? studyId,
    Expression<String>? formId,
    Expression<String>? formVersion,
    Expression<String>? status,
    Expression<String>? endReason,
    Expression<int>? currentStep,
    Expression<String>? siteCode,
    Expression<String>? deviceId,
    Expression<String>? deviceModel,
    Expression<String>? androidVersion,
    Expression<String>? appVersion,
    Expression<String>? operatorId,
    Expression<bool>? isTest,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studyId != null) 'study_id': studyId,
      if (formId != null) 'form_id': formId,
      if (formVersion != null) 'form_version': formVersion,
      if (status != null) 'status': status,
      if (endReason != null) 'end_reason': endReason,
      if (currentStep != null) 'current_step': currentStep,
      if (siteCode != null) 'site_code': siteCode,
      if (deviceId != null) 'device_id': deviceId,
      if (deviceModel != null) 'device_model': deviceModel,
      if (androidVersion != null) 'android_version': androidVersion,
      if (appVersion != null) 'app_version': appVersion,
      if (operatorId != null) 'operator_id': operatorId,
      if (isTest != null) 'is_test': isTest,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisitsCompanion copyWith({
    Value<String>? id,
    Value<String?>? studyId,
    Value<String>? formId,
    Value<String>? formVersion,
    Value<String>? status,
    Value<String?>? endReason,
    Value<int>? currentStep,
    Value<String>? siteCode,
    Value<String>? deviceId,
    Value<String>? deviceModel,
    Value<String>? androidVersion,
    Value<String>? appVersion,
    Value<String>? operatorId,
    Value<bool>? isTest,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return VisitsCompanion(
      id: id ?? this.id,
      studyId: studyId ?? this.studyId,
      formId: formId ?? this.formId,
      formVersion: formVersion ?? this.formVersion,
      status: status ?? this.status,
      endReason: endReason ?? this.endReason,
      currentStep: currentStep ?? this.currentStep,
      siteCode: siteCode ?? this.siteCode,
      deviceId: deviceId ?? this.deviceId,
      deviceModel: deviceModel ?? this.deviceModel,
      androidVersion: androidVersion ?? this.androidVersion,
      appVersion: appVersion ?? this.appVersion,
      operatorId: operatorId ?? this.operatorId,
      isTest: isTest ?? this.isTest,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (formId.present) {
      map['form_id'] = Variable<String>(formId.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (endReason.present) {
      map['end_reason'] = Variable<String>(endReason.value);
    }
    if (currentStep.present) {
      map['current_step'] = Variable<int>(currentStep.value);
    }
    if (siteCode.present) {
      map['site_code'] = Variable<String>(siteCode.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceModel.present) {
      map['device_model'] = Variable<String>(deviceModel.value);
    }
    if (androidVersion.present) {
      map['android_version'] = Variable<String>(androidVersion.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (operatorId.present) {
      map['operator_id'] = Variable<String>(operatorId.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitsCompanion(')
          ..write('id: $id, ')
          ..write('studyId: $studyId, ')
          ..write('formId: $formId, ')
          ..write('formVersion: $formVersion, ')
          ..write('status: $status, ')
          ..write('endReason: $endReason, ')
          ..write('currentStep: $currentStep, ')
          ..write('siteCode: $siteCode, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceModel: $deviceModel, ')
          ..write('androidVersion: $androidVersion, ')
          ..write('appVersion: $appVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('isTest: $isTest, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentRecordsTable extends ConsentRecords
    with TableInfo<$ConsentRecordsTable, ConsentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES visits (id)',
    ),
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedByMeta = const VerificationMeta(
    'recordedBy',
  );
  @override
  late final GeneratedColumn<String> recordedBy = GeneratedColumn<String>(
    'recorded_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    visitId,
    formVersion,
    recordedBy,
    recordedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consent';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('recorded_by')) {
      context.handle(
        _recordedByMeta,
        recordedBy.isAcceptableOrUnknown(data['recorded_by']!, _recordedByMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedByMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {visitId};
  @override
  ConsentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsentRow(
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      recordedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorded_by'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
    );
  }

  @override
  $ConsentRecordsTable createAlias(String alias) {
    return $ConsentRecordsTable(attachedDatabase, alias);
  }
}

class ConsentRow extends DataClass implements Insertable<ConsentRow> {
  final String visitId;
  final String formVersion;
  final String recordedBy;
  final DateTime recordedAt;
  const ConsentRow({
    required this.visitId,
    required this.formVersion,
    required this.recordedBy,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['visit_id'] = Variable<String>(visitId);
    map['form_version'] = Variable<String>(formVersion);
    map['recorded_by'] = Variable<String>(recordedBy);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    return map;
  }

  ConsentRecordsCompanion toCompanion(bool nullToAbsent) {
    return ConsentRecordsCompanion(
      visitId: Value(visitId),
      formVersion: Value(formVersion),
      recordedBy: Value(recordedBy),
      recordedAt: Value(recordedAt),
    );
  }

  factory ConsentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsentRow(
      visitId: serializer.fromJson<String>(json['visitId']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      recordedBy: serializer.fromJson<String>(json['recordedBy']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'visitId': serializer.toJson<String>(visitId),
      'formVersion': serializer.toJson<String>(formVersion),
      'recordedBy': serializer.toJson<String>(recordedBy),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
    };
  }

  ConsentRow copyWith({
    String? visitId,
    String? formVersion,
    String? recordedBy,
    DateTime? recordedAt,
  }) => ConsentRow(
    visitId: visitId ?? this.visitId,
    formVersion: formVersion ?? this.formVersion,
    recordedBy: recordedBy ?? this.recordedBy,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  ConsentRow copyWithCompanion(ConsentRecordsCompanion data) {
    return ConsentRow(
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      recordedBy: data.recordedBy.present
          ? data.recordedBy.value
          : this.recordedBy,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRow(')
          ..write('visitId: $visitId, ')
          ..write('formVersion: $formVersion, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(visitId, formVersion, recordedBy, recordedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsentRow &&
          other.visitId == this.visitId &&
          other.formVersion == this.formVersion &&
          other.recordedBy == this.recordedBy &&
          other.recordedAt == this.recordedAt);
}

class ConsentRecordsCompanion extends UpdateCompanion<ConsentRow> {
  final Value<String> visitId;
  final Value<String> formVersion;
  final Value<String> recordedBy;
  final Value<DateTime> recordedAt;
  final Value<int> rowid;
  const ConsentRecordsCompanion({
    this.visitId = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.recordedBy = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentRecordsCompanion.insert({
    required String visitId,
    required String formVersion,
    required String recordedBy,
    required DateTime recordedAt,
    this.rowid = const Value.absent(),
  }) : visitId = Value(visitId),
       formVersion = Value(formVersion),
       recordedBy = Value(recordedBy),
       recordedAt = Value(recordedAt);
  static Insertable<ConsentRow> custom({
    Expression<String>? visitId,
    Expression<String>? formVersion,
    Expression<String>? recordedBy,
    Expression<DateTime>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (visitId != null) 'visit_id': visitId,
      if (formVersion != null) 'form_version': formVersion,
      if (recordedBy != null) 'recorded_by': recordedBy,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentRecordsCompanion copyWith({
    Value<String>? visitId,
    Value<String>? formVersion,
    Value<String>? recordedBy,
    Value<DateTime>? recordedAt,
    Value<int>? rowid,
  }) {
    return ConsentRecordsCompanion(
      visitId: visitId ?? this.visitId,
      formVersion: formVersion ?? this.formVersion,
      recordedBy: recordedBy ?? this.recordedBy,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (recordedBy.present) {
      map['recorded_by'] = Variable<String>(recordedBy.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentRecordsCompanion(')
          ..write('visitId: $visitId, ')
          ..write('formVersion: $formVersion, ')
          ..write('recordedBy: $recordedBy, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnswersTable extends Answers with TableInfo<$AnswersTable, AnswerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnswersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES visits (id)',
    ),
  );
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedByMeta = const VerificationMeta(
    'savedBy',
  );
  @override
  late final GeneratedColumn<String> savedBy = GeneratedColumn<String>(
    'saved_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    visitId,
    key,
    value,
    formVersion,
    createdAt,
    updatedAt,
    savedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'answers';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnswerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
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
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('saved_by')) {
      context.handle(
        _savedByMeta,
        savedBy.isAcceptableOrUnknown(data['saved_by']!, _savedByMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {visitId, key};
  @override
  AnswerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnswerRow(
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      savedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_by'],
      ),
    );
  }

  @override
  $AnswersTable createAlias(String alias) {
    return $AnswersTable(attachedDatabase, alias);
  }
}

class AnswerRow extends DataClass implements Insertable<AnswerRow> {
  final String visitId;
  final String key;
  final String? value;
  final String formVersion;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Worker who saved the current value (null for answers saved before Stage 5).
  final String? savedBy;
  const AnswerRow({
    required this.visitId,
    required this.key,
    this.value,
    required this.formVersion,
    required this.createdAt,
    required this.updatedAt,
    this.savedBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['visit_id'] = Variable<String>(visitId);
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    map['form_version'] = Variable<String>(formVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || savedBy != null) {
      map['saved_by'] = Variable<String>(savedBy);
    }
    return map;
  }

  AnswersCompanion toCompanion(bool nullToAbsent) {
    return AnswersCompanion(
      visitId: Value(visitId),
      key: Value(key),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      formVersion: Value(formVersion),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      savedBy: savedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(savedBy),
    );
  }

  factory AnswerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnswerRow(
      visitId: serializer.fromJson<String>(json['visitId']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String?>(json['value']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      savedBy: serializer.fromJson<String?>(json['savedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'visitId': serializer.toJson<String>(visitId),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String?>(value),
      'formVersion': serializer.toJson<String>(formVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'savedBy': serializer.toJson<String?>(savedBy),
    };
  }

  AnswerRow copyWith({
    String? visitId,
    String? key,
    Value<String?> value = const Value.absent(),
    String? formVersion,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<String?> savedBy = const Value.absent(),
  }) => AnswerRow(
    visitId: visitId ?? this.visitId,
    key: key ?? this.key,
    value: value.present ? value.value : this.value,
    formVersion: formVersion ?? this.formVersion,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    savedBy: savedBy.present ? savedBy.value : this.savedBy,
  );
  AnswerRow copyWithCompanion(AnswersCompanion data) {
    return AnswerRow(
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      savedBy: data.savedBy.present ? data.savedBy.value : this.savedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnswerRow(')
          ..write('visitId: $visitId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('formVersion: $formVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('savedBy: $savedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    visitId,
    key,
    value,
    formVersion,
    createdAt,
    updatedAt,
    savedBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnswerRow &&
          other.visitId == this.visitId &&
          other.key == this.key &&
          other.value == this.value &&
          other.formVersion == this.formVersion &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.savedBy == this.savedBy);
}

class AnswersCompanion extends UpdateCompanion<AnswerRow> {
  final Value<String> visitId;
  final Value<String> key;
  final Value<String?> value;
  final Value<String> formVersion;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> savedBy;
  final Value<int> rowid;
  const AnswersCompanion({
    this.visitId = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.savedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnswersCompanion.insert({
    required String visitId,
    required String key,
    this.value = const Value.absent(),
    required String formVersion,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.savedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : visitId = Value(visitId),
       key = Value(key),
       formVersion = Value(formVersion),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AnswerRow> custom({
    Expression<String>? visitId,
    Expression<String>? key,
    Expression<String>? value,
    Expression<String>? formVersion,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? savedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (visitId != null) 'visit_id': visitId,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (formVersion != null) 'form_version': formVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (savedBy != null) 'saved_by': savedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnswersCompanion copyWith({
    Value<String>? visitId,
    Value<String>? key,
    Value<String?>? value,
    Value<String>? formVersion,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<String?>? savedBy,
    Value<int>? rowid,
  }) {
    return AnswersCompanion(
      visitId: visitId ?? this.visitId,
      key: key ?? this.key,
      value: value ?? this.value,
      formVersion: formVersion ?? this.formVersion,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      savedBy: savedBy ?? this.savedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (savedBy.present) {
      map['saved_by'] = Variable<String>(savedBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnswersCompanion(')
          ..write('visitId: $visitId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('formVersion: $formVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('savedBy: $savedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioAttemptsTable extends AudioAttempts
    with TableInfo<$AudioAttemptsTable, AudioAttemptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioAttemptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES visits (id)',
    ),
  );
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptMeta = const VerificationMeta(
    'attempt',
  );
  @override
  late final GeneratedColumn<int> attempt = GeneratedColumn<int>(
    'attempt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusReasonMeta = const VerificationMeta(
    'statusReason',
  );
  @override
  late final GeneratedColumn<String> statusReason = GeneratedColumn<String>(
    'status_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusChangedAtMeta = const VerificationMeta(
    'statusChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusChangedAt =
      GeneratedColumn<DateTime>(
        'status_changed_at',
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
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operatorIdMeta = const VerificationMeta(
    'operatorId',
  );
  @override
  late final GeneratedColumn<String> operatorId = GeneratedColumn<String>(
    'operator_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceModelMeta = const VerificationMeta(
    'deviceModel',
  );
  @override
  late final GeneratedColumn<String> deviceModel = GeneratedColumn<String>(
    'device_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _androidVersionMeta = const VerificationMeta(
    'androidVersion',
  );
  @override
  late final GeneratedColumn<String> androidVersion = GeneratedColumn<String>(
    'android_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  static const VerificationMeta _environmentMeta = const VerificationMeta(
    'environment',
  );
  @override
  late final GeneratedColumn<String> environment = GeneratedColumn<String>(
    'environment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxSecondsMeta = const VerificationMeta(
    'maxSeconds',
  );
  @override
  late final GeneratedColumn<double> maxSeconds = GeneratedColumn<double>(
    'max_seconds',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopReasonMeta = const VerificationMeta(
    'stopReason',
  );
  @override
  late final GeneratedColumn<String> stopReason = GeneratedColumn<String>(
    'stop_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recorderErrorMeta = const VerificationMeta(
    'recorderError',
  );
  @override
  late final GeneratedColumn<String> recorderError = GeneratedColumn<String>(
    'recorder_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _framesMeta = const VerificationMeta('frames');
  @override
  late final GeneratedColumn<int> frames = GeneratedColumn<int>(
    'frames',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeBytesMeta = const VerificationMeta(
    'fileSizeBytes',
  );
  @override
  late final GeneratedColumn<int> fileSizeBytes = GeneratedColumn<int>(
    'file_size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatOkMeta = const VerificationMeta(
    'formatOk',
  );
  @override
  late final GeneratedColumn<bool> formatOk = GeneratedColumn<bool>(
    'format_ok',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("format_ok" IN (0, 1))',
    ),
  );
  static const VerificationMeta _headerErrorMeta = const VerificationMeta(
    'headerError',
  );
  @override
  late final GeneratedColumn<String> headerError = GeneratedColumn<String>(
    'header_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioFormatMeta = const VerificationMeta(
    'audioFormat',
  );
  @override
  late final GeneratedColumn<String> audioFormat = GeneratedColumn<String>(
    'audio_format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  @override
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bitsPerSampleMeta = const VerificationMeta(
    'bitsPerSample',
  );
  @override
  late final GeneratedColumn<int> bitsPerSample = GeneratedColumn<int>(
    'bits_per_sample',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _channelsMeta = const VerificationMeta(
    'channels',
  );
  @override
  late final GeneratedColumn<int> channels = GeneratedColumn<int>(
    'channels',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<double> durationSeconds = GeneratedColumn<double>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioSourceMeta = const VerificationMeta(
    'audioSource',
  );
  @override
  late final GeneratedColumn<String> audioSource = GeneratedColumn<String>(
    'audio_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unprocessedSupportedMeta =
      const VerificationMeta('unprocessedSupported');
  @override
  late final GeneratedColumn<bool> unprocessedSupported = GeneratedColumn<bool>(
    'unprocessed_supported',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("unprocessed_supported" IN (0, 1))',
    ),
  );
  static const VerificationMeta _autoGainMeta = const VerificationMeta(
    'autoGain',
  );
  @override
  late final GeneratedColumn<String> autoGain = GeneratedColumn<String>(
    'auto_gain',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noiseSuppressionMeta = const VerificationMeta(
    'noiseSuppression',
  );
  @override
  late final GeneratedColumn<String> noiseSuppression = GeneratedColumn<String>(
    'noise_suppression',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _echoCancellationMeta = const VerificationMeta(
    'echoCancellation',
  );
  @override
  late final GeneratedColumn<String> echoCancellation = GeneratedColumn<String>(
    'echo_cancellation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _peakDbfsMeta = const VerificationMeta(
    'peakDbfs',
  );
  @override
  late final GeneratedColumn<double> peakDbfs = GeneratedColumn<double>(
    'peak_dbfs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rmsDbfsMeta = const VerificationMeta(
    'rmsDbfs',
  );
  @override
  late final GeneratedColumn<double> rmsDbfs = GeneratedColumn<double>(
    'rms_dbfs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clippingPercentMeta = const VerificationMeta(
    'clippingPercent',
  );
  @override
  late final GeneratedColumn<double> clippingPercent = GeneratedColumn<double>(
    'clipping_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noiseDbfsMeta = const VerificationMeta(
    'noiseDbfs',
  );
  @override
  late final GeneratedColumn<double> noiseDbfs = GeneratedColumn<double>(
    'noise_dbfs',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coughCountMeta = const VerificationMeta(
    'coughCount',
  );
  @override
  late final GeneratedColumn<int> coughCount = GeneratedColumn<int>(
    'cough_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityFlagsMeta = const VerificationMeta(
    'qualityFlags',
  );
  @override
  late final GeneratedColumn<String> qualityFlags = GeneratedColumn<String>(
    'quality_flags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ambientAttemptIdMeta = const VerificationMeta(
    'ambientAttemptId',
  );
  @override
  late final GeneratedColumn<String> ambientAttemptId = GeneratedColumn<String>(
    'ambient_attempt_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    visitId,
    studyId,
    type,
    attempt,
    fileName,
    status,
    statusReason,
    statusChangedAt,
    recordedAt,
    formVersion,
    operatorId,
    deviceId,
    deviceModel,
    androidVersion,
    appVersion,
    isTest,
    environment,
    maxSeconds,
    stopReason,
    recorderError,
    frames,
    fileSizeBytes,
    sha256,
    formatOk,
    headerError,
    audioFormat,
    sampleRate,
    bitsPerSample,
    channels,
    durationSeconds,
    audioSource,
    unprocessedSupported,
    autoGain,
    noiseSuppression,
    echoCancellation,
    peakDbfs,
    rmsDbfs,
    clippingPercent,
    noiseDbfs,
    coughCount,
    quality,
    qualityFlags,
    ambientAttemptId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioAttemptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('attempt')) {
      context.handle(
        _attemptMeta,
        attempt.isAcceptableOrUnknown(data['attempt']!, _attemptMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('status_reason')) {
      context.handle(
        _statusReasonMeta,
        statusReason.isAcceptableOrUnknown(
          data['status_reason']!,
          _statusReasonMeta,
        ),
      );
    }
    if (data.containsKey('status_changed_at')) {
      context.handle(
        _statusChangedAtMeta,
        statusChangedAt.isAcceptableOrUnknown(
          data['status_changed_at']!,
          _statusChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('operator_id')) {
      context.handle(
        _operatorIdMeta,
        operatorId.isAcceptableOrUnknown(data['operator_id']!, _operatorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_operatorIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('device_model')) {
      context.handle(
        _deviceModelMeta,
        deviceModel.isAcceptableOrUnknown(
          data['device_model']!,
          _deviceModelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_deviceModelMeta);
    }
    if (data.containsKey('android_version')) {
      context.handle(
        _androidVersionMeta,
        androidVersion.isAcceptableOrUnknown(
          data['android_version']!,
          _androidVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_androidVersionMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    if (data.containsKey('environment')) {
      context.handle(
        _environmentMeta,
        environment.isAcceptableOrUnknown(
          data['environment']!,
          _environmentMeta,
        ),
      );
    }
    if (data.containsKey('max_seconds')) {
      context.handle(
        _maxSecondsMeta,
        maxSeconds.isAcceptableOrUnknown(data['max_seconds']!, _maxSecondsMeta),
      );
    } else if (isInserting) {
      context.missing(_maxSecondsMeta);
    }
    if (data.containsKey('stop_reason')) {
      context.handle(
        _stopReasonMeta,
        stopReason.isAcceptableOrUnknown(data['stop_reason']!, _stopReasonMeta),
      );
    } else if (isInserting) {
      context.missing(_stopReasonMeta);
    }
    if (data.containsKey('recorder_error')) {
      context.handle(
        _recorderErrorMeta,
        recorderError.isAcceptableOrUnknown(
          data['recorder_error']!,
          _recorderErrorMeta,
        ),
      );
    }
    if (data.containsKey('frames')) {
      context.handle(
        _framesMeta,
        frames.isAcceptableOrUnknown(data['frames']!, _framesMeta),
      );
    } else if (isInserting) {
      context.missing(_framesMeta);
    }
    if (data.containsKey('file_size_bytes')) {
      context.handle(
        _fileSizeBytesMeta,
        fileSizeBytes.isAcceptableOrUnknown(
          data['file_size_bytes']!,
          _fileSizeBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fileSizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('format_ok')) {
      context.handle(
        _formatOkMeta,
        formatOk.isAcceptableOrUnknown(data['format_ok']!, _formatOkMeta),
      );
    } else if (isInserting) {
      context.missing(_formatOkMeta);
    }
    if (data.containsKey('header_error')) {
      context.handle(
        _headerErrorMeta,
        headerError.isAcceptableOrUnknown(
          data['header_error']!,
          _headerErrorMeta,
        ),
      );
    }
    if (data.containsKey('audio_format')) {
      context.handle(
        _audioFormatMeta,
        audioFormat.isAcceptableOrUnknown(
          data['audio_format']!,
          _audioFormatMeta,
        ),
      );
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('bits_per_sample')) {
      context.handle(
        _bitsPerSampleMeta,
        bitsPerSample.isAcceptableOrUnknown(
          data['bits_per_sample']!,
          _bitsPerSampleMeta,
        ),
      );
    }
    if (data.containsKey('channels')) {
      context.handle(
        _channelsMeta,
        channels.isAcceptableOrUnknown(data['channels']!, _channelsMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('audio_source')) {
      context.handle(
        _audioSourceMeta,
        audioSource.isAcceptableOrUnknown(
          data['audio_source']!,
          _audioSourceMeta,
        ),
      );
    }
    if (data.containsKey('unprocessed_supported')) {
      context.handle(
        _unprocessedSupportedMeta,
        unprocessedSupported.isAcceptableOrUnknown(
          data['unprocessed_supported']!,
          _unprocessedSupportedMeta,
        ),
      );
    }
    if (data.containsKey('auto_gain')) {
      context.handle(
        _autoGainMeta,
        autoGain.isAcceptableOrUnknown(data['auto_gain']!, _autoGainMeta),
      );
    }
    if (data.containsKey('noise_suppression')) {
      context.handle(
        _noiseSuppressionMeta,
        noiseSuppression.isAcceptableOrUnknown(
          data['noise_suppression']!,
          _noiseSuppressionMeta,
        ),
      );
    }
    if (data.containsKey('echo_cancellation')) {
      context.handle(
        _echoCancellationMeta,
        echoCancellation.isAcceptableOrUnknown(
          data['echo_cancellation']!,
          _echoCancellationMeta,
        ),
      );
    }
    if (data.containsKey('peak_dbfs')) {
      context.handle(
        _peakDbfsMeta,
        peakDbfs.isAcceptableOrUnknown(data['peak_dbfs']!, _peakDbfsMeta),
      );
    }
    if (data.containsKey('rms_dbfs')) {
      context.handle(
        _rmsDbfsMeta,
        rmsDbfs.isAcceptableOrUnknown(data['rms_dbfs']!, _rmsDbfsMeta),
      );
    }
    if (data.containsKey('clipping_percent')) {
      context.handle(
        _clippingPercentMeta,
        clippingPercent.isAcceptableOrUnknown(
          data['clipping_percent']!,
          _clippingPercentMeta,
        ),
      );
    }
    if (data.containsKey('noise_dbfs')) {
      context.handle(
        _noiseDbfsMeta,
        noiseDbfs.isAcceptableOrUnknown(data['noise_dbfs']!, _noiseDbfsMeta),
      );
    }
    if (data.containsKey('cough_count')) {
      context.handle(
        _coughCountMeta,
        coughCount.isAcceptableOrUnknown(data['cough_count']!, _coughCountMeta),
      );
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('quality_flags')) {
      context.handle(
        _qualityFlagsMeta,
        qualityFlags.isAcceptableOrUnknown(
          data['quality_flags']!,
          _qualityFlagsMeta,
        ),
      );
    }
    if (data.containsKey('ambient_attempt_id')) {
      context.handle(
        _ambientAttemptIdMeta,
        ambientAttemptId.isAcceptableOrUnknown(
          data['ambient_attempt_id']!,
          _ambientAttemptIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AudioAttemptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioAttemptRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      attempt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      statusReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_reason'],
      ),
      statusChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_changed_at'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      operatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      deviceModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_model'],
      )!,
      androidVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}android_version'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
      environment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}environment'],
      ),
      maxSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_seconds'],
      )!,
      stopReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_reason'],
      )!,
      recorderError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recorder_error'],
      ),
      frames: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}frames'],
      )!,
      fileSizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      formatOk: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}format_ok'],
      )!,
      headerError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header_error'],
      ),
      audioFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_format'],
      ),
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      ),
      bitsPerSample: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bits_per_sample'],
      ),
      channels: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}channels'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}duration_seconds'],
      ),
      audioSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_source'],
      ),
      unprocessedSupported: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}unprocessed_supported'],
      ),
      autoGain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_gain'],
      ),
      noiseSuppression: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}noise_suppression'],
      ),
      echoCancellation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}echo_cancellation'],
      ),
      peakDbfs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peak_dbfs'],
      ),
      rmsDbfs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rms_dbfs'],
      ),
      clippingPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}clipping_percent'],
      ),
      noiseDbfs: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}noise_dbfs'],
      ),
      coughCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cough_count'],
      ),
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      ),
      qualityFlags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_flags'],
      ),
      ambientAttemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ambient_attempt_id'],
      ),
    );
  }

  @override
  $AudioAttemptsTable createAlias(String alias) {
    return $AudioAttemptsTable(attachedDatabase, alias);
  }
}

class AudioAttemptRow extends DataClass implements Insertable<AudioAttemptRow> {
  final String id;
  final String visitId;
  final String studyId;

  /// `ambient` or `solicited`.
  final String type;
  final int attempt;
  final String fileName;

  /// `pending`, `accepted`, `accepted_flagged` or `rejected`.
  final String status;
  final String? statusReason;
  final DateTime? statusChangedAt;
  final DateTime recordedAt;
  final String formVersion;
  final String operatorId;
  final String deviceId;
  final String deviceModel;
  final String androidVersion;
  final String appVersion;
  final bool isTest;

  /// What the worker ticked before recording (JSON copy of the checklist answers).
  final String? environment;
  final double maxSeconds;

  /// `max_duration`, `stopped` or `error`.
  final String stopReason;
  final String? recorderError;
  final int frames;
  final int fileSizeBytes;
  final String sha256;

  /// True when the header reads back as PCM, 44,100 Hz, 16-bit, mono.
  final bool formatOk;
  final String? headerError;
  final String? audioFormat;
  final int? sampleRate;
  final int? bitsPerSample;
  final int? channels;
  final double? durationSeconds;

  /// `UNPROCESSED` or `VOICE_RECOGNITION`.
  final String? audioSource;
  final bool? unprocessedSupported;

  /// `off`, `not_present`, `still_on` or `unknown`.
  final String? autoGain;
  final String? noiseSuppression;
  final String? echoCancellation;

  /// Null when the file is digital silence (or could not be measured).
  final double? peakDbfs;
  final double? rmsDbfs;
  final double? clippingPercent;

  /// Background level the cough was compared with (from the quiet-room sample).
  final double? noiseDbfs;
  final int? coughCount;

  /// `good`, `check` or `retry` (the traffic light).
  final String? quality;

  /// Comma-separated problems found, e.g. `too_quiet,few_coughs`.
  final String? qualityFlags;
  final String? ambientAttemptId;
  const AudioAttemptRow({
    required this.id,
    required this.visitId,
    required this.studyId,
    required this.type,
    required this.attempt,
    required this.fileName,
    required this.status,
    this.statusReason,
    this.statusChangedAt,
    required this.recordedAt,
    required this.formVersion,
    required this.operatorId,
    required this.deviceId,
    required this.deviceModel,
    required this.androidVersion,
    required this.appVersion,
    required this.isTest,
    this.environment,
    required this.maxSeconds,
    required this.stopReason,
    this.recorderError,
    required this.frames,
    required this.fileSizeBytes,
    required this.sha256,
    required this.formatOk,
    this.headerError,
    this.audioFormat,
    this.sampleRate,
    this.bitsPerSample,
    this.channels,
    this.durationSeconds,
    this.audioSource,
    this.unprocessedSupported,
    this.autoGain,
    this.noiseSuppression,
    this.echoCancellation,
    this.peakDbfs,
    this.rmsDbfs,
    this.clippingPercent,
    this.noiseDbfs,
    this.coughCount,
    this.quality,
    this.qualityFlags,
    this.ambientAttemptId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['visit_id'] = Variable<String>(visitId);
    map['study_id'] = Variable<String>(studyId);
    map['type'] = Variable<String>(type);
    map['attempt'] = Variable<int>(attempt);
    map['file_name'] = Variable<String>(fileName);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || statusReason != null) {
      map['status_reason'] = Variable<String>(statusReason);
    }
    if (!nullToAbsent || statusChangedAt != null) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['form_version'] = Variable<String>(formVersion);
    map['operator_id'] = Variable<String>(operatorId);
    map['device_id'] = Variable<String>(deviceId);
    map['device_model'] = Variable<String>(deviceModel);
    map['android_version'] = Variable<String>(androidVersion);
    map['app_version'] = Variable<String>(appVersion);
    map['is_test'] = Variable<bool>(isTest);
    if (!nullToAbsent || environment != null) {
      map['environment'] = Variable<String>(environment);
    }
    map['max_seconds'] = Variable<double>(maxSeconds);
    map['stop_reason'] = Variable<String>(stopReason);
    if (!nullToAbsent || recorderError != null) {
      map['recorder_error'] = Variable<String>(recorderError);
    }
    map['frames'] = Variable<int>(frames);
    map['file_size_bytes'] = Variable<int>(fileSizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['format_ok'] = Variable<bool>(formatOk);
    if (!nullToAbsent || headerError != null) {
      map['header_error'] = Variable<String>(headerError);
    }
    if (!nullToAbsent || audioFormat != null) {
      map['audio_format'] = Variable<String>(audioFormat);
    }
    if (!nullToAbsent || sampleRate != null) {
      map['sample_rate'] = Variable<int>(sampleRate);
    }
    if (!nullToAbsent || bitsPerSample != null) {
      map['bits_per_sample'] = Variable<int>(bitsPerSample);
    }
    if (!nullToAbsent || channels != null) {
      map['channels'] = Variable<int>(channels);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<double>(durationSeconds);
    }
    if (!nullToAbsent || audioSource != null) {
      map['audio_source'] = Variable<String>(audioSource);
    }
    if (!nullToAbsent || unprocessedSupported != null) {
      map['unprocessed_supported'] = Variable<bool>(unprocessedSupported);
    }
    if (!nullToAbsent || autoGain != null) {
      map['auto_gain'] = Variable<String>(autoGain);
    }
    if (!nullToAbsent || noiseSuppression != null) {
      map['noise_suppression'] = Variable<String>(noiseSuppression);
    }
    if (!nullToAbsent || echoCancellation != null) {
      map['echo_cancellation'] = Variable<String>(echoCancellation);
    }
    if (!nullToAbsent || peakDbfs != null) {
      map['peak_dbfs'] = Variable<double>(peakDbfs);
    }
    if (!nullToAbsent || rmsDbfs != null) {
      map['rms_dbfs'] = Variable<double>(rmsDbfs);
    }
    if (!nullToAbsent || clippingPercent != null) {
      map['clipping_percent'] = Variable<double>(clippingPercent);
    }
    if (!nullToAbsent || noiseDbfs != null) {
      map['noise_dbfs'] = Variable<double>(noiseDbfs);
    }
    if (!nullToAbsent || coughCount != null) {
      map['cough_count'] = Variable<int>(coughCount);
    }
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<String>(quality);
    }
    if (!nullToAbsent || qualityFlags != null) {
      map['quality_flags'] = Variable<String>(qualityFlags);
    }
    if (!nullToAbsent || ambientAttemptId != null) {
      map['ambient_attempt_id'] = Variable<String>(ambientAttemptId);
    }
    return map;
  }

  AudioAttemptsCompanion toCompanion(bool nullToAbsent) {
    return AudioAttemptsCompanion(
      id: Value(id),
      visitId: Value(visitId),
      studyId: Value(studyId),
      type: Value(type),
      attempt: Value(attempt),
      fileName: Value(fileName),
      status: Value(status),
      statusReason: statusReason == null && nullToAbsent
          ? const Value.absent()
          : Value(statusReason),
      statusChangedAt: statusChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusChangedAt),
      recordedAt: Value(recordedAt),
      formVersion: Value(formVersion),
      operatorId: Value(operatorId),
      deviceId: Value(deviceId),
      deviceModel: Value(deviceModel),
      androidVersion: Value(androidVersion),
      appVersion: Value(appVersion),
      isTest: Value(isTest),
      environment: environment == null && nullToAbsent
          ? const Value.absent()
          : Value(environment),
      maxSeconds: Value(maxSeconds),
      stopReason: Value(stopReason),
      recorderError: recorderError == null && nullToAbsent
          ? const Value.absent()
          : Value(recorderError),
      frames: Value(frames),
      fileSizeBytes: Value(fileSizeBytes),
      sha256: Value(sha256),
      formatOk: Value(formatOk),
      headerError: headerError == null && nullToAbsent
          ? const Value.absent()
          : Value(headerError),
      audioFormat: audioFormat == null && nullToAbsent
          ? const Value.absent()
          : Value(audioFormat),
      sampleRate: sampleRate == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRate),
      bitsPerSample: bitsPerSample == null && nullToAbsent
          ? const Value.absent()
          : Value(bitsPerSample),
      channels: channels == null && nullToAbsent
          ? const Value.absent()
          : Value(channels),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      audioSource: audioSource == null && nullToAbsent
          ? const Value.absent()
          : Value(audioSource),
      unprocessedSupported: unprocessedSupported == null && nullToAbsent
          ? const Value.absent()
          : Value(unprocessedSupported),
      autoGain: autoGain == null && nullToAbsent
          ? const Value.absent()
          : Value(autoGain),
      noiseSuppression: noiseSuppression == null && nullToAbsent
          ? const Value.absent()
          : Value(noiseSuppression),
      echoCancellation: echoCancellation == null && nullToAbsent
          ? const Value.absent()
          : Value(echoCancellation),
      peakDbfs: peakDbfs == null && nullToAbsent
          ? const Value.absent()
          : Value(peakDbfs),
      rmsDbfs: rmsDbfs == null && nullToAbsent
          ? const Value.absent()
          : Value(rmsDbfs),
      clippingPercent: clippingPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(clippingPercent),
      noiseDbfs: noiseDbfs == null && nullToAbsent
          ? const Value.absent()
          : Value(noiseDbfs),
      coughCount: coughCount == null && nullToAbsent
          ? const Value.absent()
          : Value(coughCount),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      qualityFlags: qualityFlags == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityFlags),
      ambientAttemptId: ambientAttemptId == null && nullToAbsent
          ? const Value.absent()
          : Value(ambientAttemptId),
    );
  }

  factory AudioAttemptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioAttemptRow(
      id: serializer.fromJson<String>(json['id']),
      visitId: serializer.fromJson<String>(json['visitId']),
      studyId: serializer.fromJson<String>(json['studyId']),
      type: serializer.fromJson<String>(json['type']),
      attempt: serializer.fromJson<int>(json['attempt']),
      fileName: serializer.fromJson<String>(json['fileName']),
      status: serializer.fromJson<String>(json['status']),
      statusReason: serializer.fromJson<String?>(json['statusReason']),
      statusChangedAt: serializer.fromJson<DateTime?>(json['statusChangedAt']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      operatorId: serializer.fromJson<String>(json['operatorId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      deviceModel: serializer.fromJson<String>(json['deviceModel']),
      androidVersion: serializer.fromJson<String>(json['androidVersion']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      isTest: serializer.fromJson<bool>(json['isTest']),
      environment: serializer.fromJson<String?>(json['environment']),
      maxSeconds: serializer.fromJson<double>(json['maxSeconds']),
      stopReason: serializer.fromJson<String>(json['stopReason']),
      recorderError: serializer.fromJson<String?>(json['recorderError']),
      frames: serializer.fromJson<int>(json['frames']),
      fileSizeBytes: serializer.fromJson<int>(json['fileSizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      formatOk: serializer.fromJson<bool>(json['formatOk']),
      headerError: serializer.fromJson<String?>(json['headerError']),
      audioFormat: serializer.fromJson<String?>(json['audioFormat']),
      sampleRate: serializer.fromJson<int?>(json['sampleRate']),
      bitsPerSample: serializer.fromJson<int?>(json['bitsPerSample']),
      channels: serializer.fromJson<int?>(json['channels']),
      durationSeconds: serializer.fromJson<double?>(json['durationSeconds']),
      audioSource: serializer.fromJson<String?>(json['audioSource']),
      unprocessedSupported: serializer.fromJson<bool?>(
        json['unprocessedSupported'],
      ),
      autoGain: serializer.fromJson<String?>(json['autoGain']),
      noiseSuppression: serializer.fromJson<String?>(json['noiseSuppression']),
      echoCancellation: serializer.fromJson<String?>(json['echoCancellation']),
      peakDbfs: serializer.fromJson<double?>(json['peakDbfs']),
      rmsDbfs: serializer.fromJson<double?>(json['rmsDbfs']),
      clippingPercent: serializer.fromJson<double?>(json['clippingPercent']),
      noiseDbfs: serializer.fromJson<double?>(json['noiseDbfs']),
      coughCount: serializer.fromJson<int?>(json['coughCount']),
      quality: serializer.fromJson<String?>(json['quality']),
      qualityFlags: serializer.fromJson<String?>(json['qualityFlags']),
      ambientAttemptId: serializer.fromJson<String?>(json['ambientAttemptId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'visitId': serializer.toJson<String>(visitId),
      'studyId': serializer.toJson<String>(studyId),
      'type': serializer.toJson<String>(type),
      'attempt': serializer.toJson<int>(attempt),
      'fileName': serializer.toJson<String>(fileName),
      'status': serializer.toJson<String>(status),
      'statusReason': serializer.toJson<String?>(statusReason),
      'statusChangedAt': serializer.toJson<DateTime?>(statusChangedAt),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'formVersion': serializer.toJson<String>(formVersion),
      'operatorId': serializer.toJson<String>(operatorId),
      'deviceId': serializer.toJson<String>(deviceId),
      'deviceModel': serializer.toJson<String>(deviceModel),
      'androidVersion': serializer.toJson<String>(androidVersion),
      'appVersion': serializer.toJson<String>(appVersion),
      'isTest': serializer.toJson<bool>(isTest),
      'environment': serializer.toJson<String?>(environment),
      'maxSeconds': serializer.toJson<double>(maxSeconds),
      'stopReason': serializer.toJson<String>(stopReason),
      'recorderError': serializer.toJson<String?>(recorderError),
      'frames': serializer.toJson<int>(frames),
      'fileSizeBytes': serializer.toJson<int>(fileSizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'formatOk': serializer.toJson<bool>(formatOk),
      'headerError': serializer.toJson<String?>(headerError),
      'audioFormat': serializer.toJson<String?>(audioFormat),
      'sampleRate': serializer.toJson<int?>(sampleRate),
      'bitsPerSample': serializer.toJson<int?>(bitsPerSample),
      'channels': serializer.toJson<int?>(channels),
      'durationSeconds': serializer.toJson<double?>(durationSeconds),
      'audioSource': serializer.toJson<String?>(audioSource),
      'unprocessedSupported': serializer.toJson<bool?>(unprocessedSupported),
      'autoGain': serializer.toJson<String?>(autoGain),
      'noiseSuppression': serializer.toJson<String?>(noiseSuppression),
      'echoCancellation': serializer.toJson<String?>(echoCancellation),
      'peakDbfs': serializer.toJson<double?>(peakDbfs),
      'rmsDbfs': serializer.toJson<double?>(rmsDbfs),
      'clippingPercent': serializer.toJson<double?>(clippingPercent),
      'noiseDbfs': serializer.toJson<double?>(noiseDbfs),
      'coughCount': serializer.toJson<int?>(coughCount),
      'quality': serializer.toJson<String?>(quality),
      'qualityFlags': serializer.toJson<String?>(qualityFlags),
      'ambientAttemptId': serializer.toJson<String?>(ambientAttemptId),
    };
  }

  AudioAttemptRow copyWith({
    String? id,
    String? visitId,
    String? studyId,
    String? type,
    int? attempt,
    String? fileName,
    String? status,
    Value<String?> statusReason = const Value.absent(),
    Value<DateTime?> statusChangedAt = const Value.absent(),
    DateTime? recordedAt,
    String? formVersion,
    String? operatorId,
    String? deviceId,
    String? deviceModel,
    String? androidVersion,
    String? appVersion,
    bool? isTest,
    Value<String?> environment = const Value.absent(),
    double? maxSeconds,
    String? stopReason,
    Value<String?> recorderError = const Value.absent(),
    int? frames,
    int? fileSizeBytes,
    String? sha256,
    bool? formatOk,
    Value<String?> headerError = const Value.absent(),
    Value<String?> audioFormat = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
    Value<int?> bitsPerSample = const Value.absent(),
    Value<int?> channels = const Value.absent(),
    Value<double?> durationSeconds = const Value.absent(),
    Value<String?> audioSource = const Value.absent(),
    Value<bool?> unprocessedSupported = const Value.absent(),
    Value<String?> autoGain = const Value.absent(),
    Value<String?> noiseSuppression = const Value.absent(),
    Value<String?> echoCancellation = const Value.absent(),
    Value<double?> peakDbfs = const Value.absent(),
    Value<double?> rmsDbfs = const Value.absent(),
    Value<double?> clippingPercent = const Value.absent(),
    Value<double?> noiseDbfs = const Value.absent(),
    Value<int?> coughCount = const Value.absent(),
    Value<String?> quality = const Value.absent(),
    Value<String?> qualityFlags = const Value.absent(),
    Value<String?> ambientAttemptId = const Value.absent(),
  }) => AudioAttemptRow(
    id: id ?? this.id,
    visitId: visitId ?? this.visitId,
    studyId: studyId ?? this.studyId,
    type: type ?? this.type,
    attempt: attempt ?? this.attempt,
    fileName: fileName ?? this.fileName,
    status: status ?? this.status,
    statusReason: statusReason.present ? statusReason.value : this.statusReason,
    statusChangedAt: statusChangedAt.present
        ? statusChangedAt.value
        : this.statusChangedAt,
    recordedAt: recordedAt ?? this.recordedAt,
    formVersion: formVersion ?? this.formVersion,
    operatorId: operatorId ?? this.operatorId,
    deviceId: deviceId ?? this.deviceId,
    deviceModel: deviceModel ?? this.deviceModel,
    androidVersion: androidVersion ?? this.androidVersion,
    appVersion: appVersion ?? this.appVersion,
    isTest: isTest ?? this.isTest,
    environment: environment.present ? environment.value : this.environment,
    maxSeconds: maxSeconds ?? this.maxSeconds,
    stopReason: stopReason ?? this.stopReason,
    recorderError: recorderError.present
        ? recorderError.value
        : this.recorderError,
    frames: frames ?? this.frames,
    fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
    sha256: sha256 ?? this.sha256,
    formatOk: formatOk ?? this.formatOk,
    headerError: headerError.present ? headerError.value : this.headerError,
    audioFormat: audioFormat.present ? audioFormat.value : this.audioFormat,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
    bitsPerSample: bitsPerSample.present
        ? bitsPerSample.value
        : this.bitsPerSample,
    channels: channels.present ? channels.value : this.channels,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    audioSource: audioSource.present ? audioSource.value : this.audioSource,
    unprocessedSupported: unprocessedSupported.present
        ? unprocessedSupported.value
        : this.unprocessedSupported,
    autoGain: autoGain.present ? autoGain.value : this.autoGain,
    noiseSuppression: noiseSuppression.present
        ? noiseSuppression.value
        : this.noiseSuppression,
    echoCancellation: echoCancellation.present
        ? echoCancellation.value
        : this.echoCancellation,
    peakDbfs: peakDbfs.present ? peakDbfs.value : this.peakDbfs,
    rmsDbfs: rmsDbfs.present ? rmsDbfs.value : this.rmsDbfs,
    clippingPercent: clippingPercent.present
        ? clippingPercent.value
        : this.clippingPercent,
    noiseDbfs: noiseDbfs.present ? noiseDbfs.value : this.noiseDbfs,
    coughCount: coughCount.present ? coughCount.value : this.coughCount,
    quality: quality.present ? quality.value : this.quality,
    qualityFlags: qualityFlags.present ? qualityFlags.value : this.qualityFlags,
    ambientAttemptId: ambientAttemptId.present
        ? ambientAttemptId.value
        : this.ambientAttemptId,
  );
  AudioAttemptRow copyWithCompanion(AudioAttemptsCompanion data) {
    return AudioAttemptRow(
      id: data.id.present ? data.id.value : this.id,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      type: data.type.present ? data.type.value : this.type,
      attempt: data.attempt.present ? data.attempt.value : this.attempt,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      status: data.status.present ? data.status.value : this.status,
      statusReason: data.statusReason.present
          ? data.statusReason.value
          : this.statusReason,
      statusChangedAt: data.statusChangedAt.present
          ? data.statusChangedAt.value
          : this.statusChangedAt,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      operatorId: data.operatorId.present
          ? data.operatorId.value
          : this.operatorId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      deviceModel: data.deviceModel.present
          ? data.deviceModel.value
          : this.deviceModel,
      androidVersion: data.androidVersion.present
          ? data.androidVersion.value
          : this.androidVersion,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
      environment: data.environment.present
          ? data.environment.value
          : this.environment,
      maxSeconds: data.maxSeconds.present
          ? data.maxSeconds.value
          : this.maxSeconds,
      stopReason: data.stopReason.present
          ? data.stopReason.value
          : this.stopReason,
      recorderError: data.recorderError.present
          ? data.recorderError.value
          : this.recorderError,
      frames: data.frames.present ? data.frames.value : this.frames,
      fileSizeBytes: data.fileSizeBytes.present
          ? data.fileSizeBytes.value
          : this.fileSizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      formatOk: data.formatOk.present ? data.formatOk.value : this.formatOk,
      headerError: data.headerError.present
          ? data.headerError.value
          : this.headerError,
      audioFormat: data.audioFormat.present
          ? data.audioFormat.value
          : this.audioFormat,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      bitsPerSample: data.bitsPerSample.present
          ? data.bitsPerSample.value
          : this.bitsPerSample,
      channels: data.channels.present ? data.channels.value : this.channels,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      audioSource: data.audioSource.present
          ? data.audioSource.value
          : this.audioSource,
      unprocessedSupported: data.unprocessedSupported.present
          ? data.unprocessedSupported.value
          : this.unprocessedSupported,
      autoGain: data.autoGain.present ? data.autoGain.value : this.autoGain,
      noiseSuppression: data.noiseSuppression.present
          ? data.noiseSuppression.value
          : this.noiseSuppression,
      echoCancellation: data.echoCancellation.present
          ? data.echoCancellation.value
          : this.echoCancellation,
      peakDbfs: data.peakDbfs.present ? data.peakDbfs.value : this.peakDbfs,
      rmsDbfs: data.rmsDbfs.present ? data.rmsDbfs.value : this.rmsDbfs,
      clippingPercent: data.clippingPercent.present
          ? data.clippingPercent.value
          : this.clippingPercent,
      noiseDbfs: data.noiseDbfs.present ? data.noiseDbfs.value : this.noiseDbfs,
      coughCount: data.coughCount.present
          ? data.coughCount.value
          : this.coughCount,
      quality: data.quality.present ? data.quality.value : this.quality,
      qualityFlags: data.qualityFlags.present
          ? data.qualityFlags.value
          : this.qualityFlags,
      ambientAttemptId: data.ambientAttemptId.present
          ? data.ambientAttemptId.value
          : this.ambientAttemptId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioAttemptRow(')
          ..write('id: $id, ')
          ..write('visitId: $visitId, ')
          ..write('studyId: $studyId, ')
          ..write('type: $type, ')
          ..write('attempt: $attempt, ')
          ..write('fileName: $fileName, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('formVersion: $formVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceModel: $deviceModel, ')
          ..write('androidVersion: $androidVersion, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('environment: $environment, ')
          ..write('maxSeconds: $maxSeconds, ')
          ..write('stopReason: $stopReason, ')
          ..write('recorderError: $recorderError, ')
          ..write('frames: $frames, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('formatOk: $formatOk, ')
          ..write('headerError: $headerError, ')
          ..write('audioFormat: $audioFormat, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('bitsPerSample: $bitsPerSample, ')
          ..write('channels: $channels, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('audioSource: $audioSource, ')
          ..write('unprocessedSupported: $unprocessedSupported, ')
          ..write('autoGain: $autoGain, ')
          ..write('noiseSuppression: $noiseSuppression, ')
          ..write('echoCancellation: $echoCancellation, ')
          ..write('peakDbfs: $peakDbfs, ')
          ..write('rmsDbfs: $rmsDbfs, ')
          ..write('clippingPercent: $clippingPercent, ')
          ..write('noiseDbfs: $noiseDbfs, ')
          ..write('coughCount: $coughCount, ')
          ..write('quality: $quality, ')
          ..write('qualityFlags: $qualityFlags, ')
          ..write('ambientAttemptId: $ambientAttemptId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    visitId,
    studyId,
    type,
    attempt,
    fileName,
    status,
    statusReason,
    statusChangedAt,
    recordedAt,
    formVersion,
    operatorId,
    deviceId,
    deviceModel,
    androidVersion,
    appVersion,
    isTest,
    environment,
    maxSeconds,
    stopReason,
    recorderError,
    frames,
    fileSizeBytes,
    sha256,
    formatOk,
    headerError,
    audioFormat,
    sampleRate,
    bitsPerSample,
    channels,
    durationSeconds,
    audioSource,
    unprocessedSupported,
    autoGain,
    noiseSuppression,
    echoCancellation,
    peakDbfs,
    rmsDbfs,
    clippingPercent,
    noiseDbfs,
    coughCount,
    quality,
    qualityFlags,
    ambientAttemptId,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioAttemptRow &&
          other.id == this.id &&
          other.visitId == this.visitId &&
          other.studyId == this.studyId &&
          other.type == this.type &&
          other.attempt == this.attempt &&
          other.fileName == this.fileName &&
          other.status == this.status &&
          other.statusReason == this.statusReason &&
          other.statusChangedAt == this.statusChangedAt &&
          other.recordedAt == this.recordedAt &&
          other.formVersion == this.formVersion &&
          other.operatorId == this.operatorId &&
          other.deviceId == this.deviceId &&
          other.deviceModel == this.deviceModel &&
          other.androidVersion == this.androidVersion &&
          other.appVersion == this.appVersion &&
          other.isTest == this.isTest &&
          other.environment == this.environment &&
          other.maxSeconds == this.maxSeconds &&
          other.stopReason == this.stopReason &&
          other.recorderError == this.recorderError &&
          other.frames == this.frames &&
          other.fileSizeBytes == this.fileSizeBytes &&
          other.sha256 == this.sha256 &&
          other.formatOk == this.formatOk &&
          other.headerError == this.headerError &&
          other.audioFormat == this.audioFormat &&
          other.sampleRate == this.sampleRate &&
          other.bitsPerSample == this.bitsPerSample &&
          other.channels == this.channels &&
          other.durationSeconds == this.durationSeconds &&
          other.audioSource == this.audioSource &&
          other.unprocessedSupported == this.unprocessedSupported &&
          other.autoGain == this.autoGain &&
          other.noiseSuppression == this.noiseSuppression &&
          other.echoCancellation == this.echoCancellation &&
          other.peakDbfs == this.peakDbfs &&
          other.rmsDbfs == this.rmsDbfs &&
          other.clippingPercent == this.clippingPercent &&
          other.noiseDbfs == this.noiseDbfs &&
          other.coughCount == this.coughCount &&
          other.quality == this.quality &&
          other.qualityFlags == this.qualityFlags &&
          other.ambientAttemptId == this.ambientAttemptId);
}

class AudioAttemptsCompanion extends UpdateCompanion<AudioAttemptRow> {
  final Value<String> id;
  final Value<String> visitId;
  final Value<String> studyId;
  final Value<String> type;
  final Value<int> attempt;
  final Value<String> fileName;
  final Value<String> status;
  final Value<String?> statusReason;
  final Value<DateTime?> statusChangedAt;
  final Value<DateTime> recordedAt;
  final Value<String> formVersion;
  final Value<String> operatorId;
  final Value<String> deviceId;
  final Value<String> deviceModel;
  final Value<String> androidVersion;
  final Value<String> appVersion;
  final Value<bool> isTest;
  final Value<String?> environment;
  final Value<double> maxSeconds;
  final Value<String> stopReason;
  final Value<String?> recorderError;
  final Value<int> frames;
  final Value<int> fileSizeBytes;
  final Value<String> sha256;
  final Value<bool> formatOk;
  final Value<String?> headerError;
  final Value<String?> audioFormat;
  final Value<int?> sampleRate;
  final Value<int?> bitsPerSample;
  final Value<int?> channels;
  final Value<double?> durationSeconds;
  final Value<String?> audioSource;
  final Value<bool?> unprocessedSupported;
  final Value<String?> autoGain;
  final Value<String?> noiseSuppression;
  final Value<String?> echoCancellation;
  final Value<double?> peakDbfs;
  final Value<double?> rmsDbfs;
  final Value<double?> clippingPercent;
  final Value<double?> noiseDbfs;
  final Value<int?> coughCount;
  final Value<String?> quality;
  final Value<String?> qualityFlags;
  final Value<String?> ambientAttemptId;
  final Value<int> rowid;
  const AudioAttemptsCompanion({
    this.id = const Value.absent(),
    this.visitId = const Value.absent(),
    this.studyId = const Value.absent(),
    this.type = const Value.absent(),
    this.attempt = const Value.absent(),
    this.fileName = const Value.absent(),
    this.status = const Value.absent(),
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.operatorId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.deviceModel = const Value.absent(),
    this.androidVersion = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.isTest = const Value.absent(),
    this.environment = const Value.absent(),
    this.maxSeconds = const Value.absent(),
    this.stopReason = const Value.absent(),
    this.recorderError = const Value.absent(),
    this.frames = const Value.absent(),
    this.fileSizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.formatOk = const Value.absent(),
    this.headerError = const Value.absent(),
    this.audioFormat = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.bitsPerSample = const Value.absent(),
    this.channels = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.audioSource = const Value.absent(),
    this.unprocessedSupported = const Value.absent(),
    this.autoGain = const Value.absent(),
    this.noiseSuppression = const Value.absent(),
    this.echoCancellation = const Value.absent(),
    this.peakDbfs = const Value.absent(),
    this.rmsDbfs = const Value.absent(),
    this.clippingPercent = const Value.absent(),
    this.noiseDbfs = const Value.absent(),
    this.coughCount = const Value.absent(),
    this.quality = const Value.absent(),
    this.qualityFlags = const Value.absent(),
    this.ambientAttemptId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioAttemptsCompanion.insert({
    required String id,
    required String visitId,
    required String studyId,
    required String type,
    required int attempt,
    required String fileName,
    required String status,
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    required DateTime recordedAt,
    required String formVersion,
    required String operatorId,
    required String deviceId,
    required String deviceModel,
    required String androidVersion,
    required String appVersion,
    required bool isTest,
    this.environment = const Value.absent(),
    required double maxSeconds,
    required String stopReason,
    this.recorderError = const Value.absent(),
    required int frames,
    required int fileSizeBytes,
    required String sha256,
    required bool formatOk,
    this.headerError = const Value.absent(),
    this.audioFormat = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.bitsPerSample = const Value.absent(),
    this.channels = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.audioSource = const Value.absent(),
    this.unprocessedSupported = const Value.absent(),
    this.autoGain = const Value.absent(),
    this.noiseSuppression = const Value.absent(),
    this.echoCancellation = const Value.absent(),
    this.peakDbfs = const Value.absent(),
    this.rmsDbfs = const Value.absent(),
    this.clippingPercent = const Value.absent(),
    this.noiseDbfs = const Value.absent(),
    this.coughCount = const Value.absent(),
    this.quality = const Value.absent(),
    this.qualityFlags = const Value.absent(),
    this.ambientAttemptId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       visitId = Value(visitId),
       studyId = Value(studyId),
       type = Value(type),
       attempt = Value(attempt),
       fileName = Value(fileName),
       status = Value(status),
       recordedAt = Value(recordedAt),
       formVersion = Value(formVersion),
       operatorId = Value(operatorId),
       deviceId = Value(deviceId),
       deviceModel = Value(deviceModel),
       androidVersion = Value(androidVersion),
       appVersion = Value(appVersion),
       isTest = Value(isTest),
       maxSeconds = Value(maxSeconds),
       stopReason = Value(stopReason),
       frames = Value(frames),
       fileSizeBytes = Value(fileSizeBytes),
       sha256 = Value(sha256),
       formatOk = Value(formatOk);
  static Insertable<AudioAttemptRow> custom({
    Expression<String>? id,
    Expression<String>? visitId,
    Expression<String>? studyId,
    Expression<String>? type,
    Expression<int>? attempt,
    Expression<String>? fileName,
    Expression<String>? status,
    Expression<String>? statusReason,
    Expression<DateTime>? statusChangedAt,
    Expression<DateTime>? recordedAt,
    Expression<String>? formVersion,
    Expression<String>? operatorId,
    Expression<String>? deviceId,
    Expression<String>? deviceModel,
    Expression<String>? androidVersion,
    Expression<String>? appVersion,
    Expression<bool>? isTest,
    Expression<String>? environment,
    Expression<double>? maxSeconds,
    Expression<String>? stopReason,
    Expression<String>? recorderError,
    Expression<int>? frames,
    Expression<int>? fileSizeBytes,
    Expression<String>? sha256,
    Expression<bool>? formatOk,
    Expression<String>? headerError,
    Expression<String>? audioFormat,
    Expression<int>? sampleRate,
    Expression<int>? bitsPerSample,
    Expression<int>? channels,
    Expression<double>? durationSeconds,
    Expression<String>? audioSource,
    Expression<bool>? unprocessedSupported,
    Expression<String>? autoGain,
    Expression<String>? noiseSuppression,
    Expression<String>? echoCancellation,
    Expression<double>? peakDbfs,
    Expression<double>? rmsDbfs,
    Expression<double>? clippingPercent,
    Expression<double>? noiseDbfs,
    Expression<int>? coughCount,
    Expression<String>? quality,
    Expression<String>? qualityFlags,
    Expression<String>? ambientAttemptId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (visitId != null) 'visit_id': visitId,
      if (studyId != null) 'study_id': studyId,
      if (type != null) 'type': type,
      if (attempt != null) 'attempt': attempt,
      if (fileName != null) 'file_name': fileName,
      if (status != null) 'status': status,
      if (statusReason != null) 'status_reason': statusReason,
      if (statusChangedAt != null) 'status_changed_at': statusChangedAt,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (formVersion != null) 'form_version': formVersion,
      if (operatorId != null) 'operator_id': operatorId,
      if (deviceId != null) 'device_id': deviceId,
      if (deviceModel != null) 'device_model': deviceModel,
      if (androidVersion != null) 'android_version': androidVersion,
      if (appVersion != null) 'app_version': appVersion,
      if (isTest != null) 'is_test': isTest,
      if (environment != null) 'environment': environment,
      if (maxSeconds != null) 'max_seconds': maxSeconds,
      if (stopReason != null) 'stop_reason': stopReason,
      if (recorderError != null) 'recorder_error': recorderError,
      if (frames != null) 'frames': frames,
      if (fileSizeBytes != null) 'file_size_bytes': fileSizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (formatOk != null) 'format_ok': formatOk,
      if (headerError != null) 'header_error': headerError,
      if (audioFormat != null) 'audio_format': audioFormat,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (bitsPerSample != null) 'bits_per_sample': bitsPerSample,
      if (channels != null) 'channels': channels,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (audioSource != null) 'audio_source': audioSource,
      if (unprocessedSupported != null)
        'unprocessed_supported': unprocessedSupported,
      if (autoGain != null) 'auto_gain': autoGain,
      if (noiseSuppression != null) 'noise_suppression': noiseSuppression,
      if (echoCancellation != null) 'echo_cancellation': echoCancellation,
      if (peakDbfs != null) 'peak_dbfs': peakDbfs,
      if (rmsDbfs != null) 'rms_dbfs': rmsDbfs,
      if (clippingPercent != null) 'clipping_percent': clippingPercent,
      if (noiseDbfs != null) 'noise_dbfs': noiseDbfs,
      if (coughCount != null) 'cough_count': coughCount,
      if (quality != null) 'quality': quality,
      if (qualityFlags != null) 'quality_flags': qualityFlags,
      if (ambientAttemptId != null) 'ambient_attempt_id': ambientAttemptId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioAttemptsCompanion copyWith({
    Value<String>? id,
    Value<String>? visitId,
    Value<String>? studyId,
    Value<String>? type,
    Value<int>? attempt,
    Value<String>? fileName,
    Value<String>? status,
    Value<String?>? statusReason,
    Value<DateTime?>? statusChangedAt,
    Value<DateTime>? recordedAt,
    Value<String>? formVersion,
    Value<String>? operatorId,
    Value<String>? deviceId,
    Value<String>? deviceModel,
    Value<String>? androidVersion,
    Value<String>? appVersion,
    Value<bool>? isTest,
    Value<String?>? environment,
    Value<double>? maxSeconds,
    Value<String>? stopReason,
    Value<String?>? recorderError,
    Value<int>? frames,
    Value<int>? fileSizeBytes,
    Value<String>? sha256,
    Value<bool>? formatOk,
    Value<String?>? headerError,
    Value<String?>? audioFormat,
    Value<int?>? sampleRate,
    Value<int?>? bitsPerSample,
    Value<int?>? channels,
    Value<double?>? durationSeconds,
    Value<String?>? audioSource,
    Value<bool?>? unprocessedSupported,
    Value<String?>? autoGain,
    Value<String?>? noiseSuppression,
    Value<String?>? echoCancellation,
    Value<double?>? peakDbfs,
    Value<double?>? rmsDbfs,
    Value<double?>? clippingPercent,
    Value<double?>? noiseDbfs,
    Value<int?>? coughCount,
    Value<String?>? quality,
    Value<String?>? qualityFlags,
    Value<String?>? ambientAttemptId,
    Value<int>? rowid,
  }) {
    return AudioAttemptsCompanion(
      id: id ?? this.id,
      visitId: visitId ?? this.visitId,
      studyId: studyId ?? this.studyId,
      type: type ?? this.type,
      attempt: attempt ?? this.attempt,
      fileName: fileName ?? this.fileName,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      recordedAt: recordedAt ?? this.recordedAt,
      formVersion: formVersion ?? this.formVersion,
      operatorId: operatorId ?? this.operatorId,
      deviceId: deviceId ?? this.deviceId,
      deviceModel: deviceModel ?? this.deviceModel,
      androidVersion: androidVersion ?? this.androidVersion,
      appVersion: appVersion ?? this.appVersion,
      isTest: isTest ?? this.isTest,
      environment: environment ?? this.environment,
      maxSeconds: maxSeconds ?? this.maxSeconds,
      stopReason: stopReason ?? this.stopReason,
      recorderError: recorderError ?? this.recorderError,
      frames: frames ?? this.frames,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      sha256: sha256 ?? this.sha256,
      formatOk: formatOk ?? this.formatOk,
      headerError: headerError ?? this.headerError,
      audioFormat: audioFormat ?? this.audioFormat,
      sampleRate: sampleRate ?? this.sampleRate,
      bitsPerSample: bitsPerSample ?? this.bitsPerSample,
      channels: channels ?? this.channels,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      audioSource: audioSource ?? this.audioSource,
      unprocessedSupported: unprocessedSupported ?? this.unprocessedSupported,
      autoGain: autoGain ?? this.autoGain,
      noiseSuppression: noiseSuppression ?? this.noiseSuppression,
      echoCancellation: echoCancellation ?? this.echoCancellation,
      peakDbfs: peakDbfs ?? this.peakDbfs,
      rmsDbfs: rmsDbfs ?? this.rmsDbfs,
      clippingPercent: clippingPercent ?? this.clippingPercent,
      noiseDbfs: noiseDbfs ?? this.noiseDbfs,
      coughCount: coughCount ?? this.coughCount,
      quality: quality ?? this.quality,
      qualityFlags: qualityFlags ?? this.qualityFlags,
      ambientAttemptId: ambientAttemptId ?? this.ambientAttemptId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (attempt.present) {
      map['attempt'] = Variable<int>(attempt.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusReason.present) {
      map['status_reason'] = Variable<String>(statusReason.value);
    }
    if (statusChangedAt.present) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (operatorId.present) {
      map['operator_id'] = Variable<String>(operatorId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (deviceModel.present) {
      map['device_model'] = Variable<String>(deviceModel.value);
    }
    if (androidVersion.present) {
      map['android_version'] = Variable<String>(androidVersion.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (environment.present) {
      map['environment'] = Variable<String>(environment.value);
    }
    if (maxSeconds.present) {
      map['max_seconds'] = Variable<double>(maxSeconds.value);
    }
    if (stopReason.present) {
      map['stop_reason'] = Variable<String>(stopReason.value);
    }
    if (recorderError.present) {
      map['recorder_error'] = Variable<String>(recorderError.value);
    }
    if (frames.present) {
      map['frames'] = Variable<int>(frames.value);
    }
    if (fileSizeBytes.present) {
      map['file_size_bytes'] = Variable<int>(fileSizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (formatOk.present) {
      map['format_ok'] = Variable<bool>(formatOk.value);
    }
    if (headerError.present) {
      map['header_error'] = Variable<String>(headerError.value);
    }
    if (audioFormat.present) {
      map['audio_format'] = Variable<String>(audioFormat.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (bitsPerSample.present) {
      map['bits_per_sample'] = Variable<int>(bitsPerSample.value);
    }
    if (channels.present) {
      map['channels'] = Variable<int>(channels.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<double>(durationSeconds.value);
    }
    if (audioSource.present) {
      map['audio_source'] = Variable<String>(audioSource.value);
    }
    if (unprocessedSupported.present) {
      map['unprocessed_supported'] = Variable<bool>(unprocessedSupported.value);
    }
    if (autoGain.present) {
      map['auto_gain'] = Variable<String>(autoGain.value);
    }
    if (noiseSuppression.present) {
      map['noise_suppression'] = Variable<String>(noiseSuppression.value);
    }
    if (echoCancellation.present) {
      map['echo_cancellation'] = Variable<String>(echoCancellation.value);
    }
    if (peakDbfs.present) {
      map['peak_dbfs'] = Variable<double>(peakDbfs.value);
    }
    if (rmsDbfs.present) {
      map['rms_dbfs'] = Variable<double>(rmsDbfs.value);
    }
    if (clippingPercent.present) {
      map['clipping_percent'] = Variable<double>(clippingPercent.value);
    }
    if (noiseDbfs.present) {
      map['noise_dbfs'] = Variable<double>(noiseDbfs.value);
    }
    if (coughCount.present) {
      map['cough_count'] = Variable<int>(coughCount.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (qualityFlags.present) {
      map['quality_flags'] = Variable<String>(qualityFlags.value);
    }
    if (ambientAttemptId.present) {
      map['ambient_attempt_id'] = Variable<String>(ambientAttemptId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('visitId: $visitId, ')
          ..write('studyId: $studyId, ')
          ..write('type: $type, ')
          ..write('attempt: $attempt, ')
          ..write('fileName: $fileName, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('formVersion: $formVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('deviceId: $deviceId, ')
          ..write('deviceModel: $deviceModel, ')
          ..write('androidVersion: $androidVersion, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('environment: $environment, ')
          ..write('maxSeconds: $maxSeconds, ')
          ..write('stopReason: $stopReason, ')
          ..write('recorderError: $recorderError, ')
          ..write('frames: $frames, ')
          ..write('fileSizeBytes: $fileSizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('formatOk: $formatOk, ')
          ..write('headerError: $headerError, ')
          ..write('audioFormat: $audioFormat, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('bitsPerSample: $bitsPerSample, ')
          ..write('channels: $channels, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('audioSource: $audioSource, ')
          ..write('unprocessedSupported: $unprocessedSupported, ')
          ..write('autoGain: $autoGain, ')
          ..write('noiseSuppression: $noiseSuppression, ')
          ..write('echoCancellation: $echoCancellation, ')
          ..write('peakDbfs: $peakDbfs, ')
          ..write('rmsDbfs: $rmsDbfs, ')
          ..write('clippingPercent: $clippingPercent, ')
          ..write('noiseDbfs: $noiseDbfs, ')
          ..write('coughCount: $coughCount, ')
          ..write('quality: $quality, ')
          ..write('qualityFlags: $qualityFlags, ')
          ..write('ambientAttemptId: $ambientAttemptId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $XrayFilesTable extends XrayFiles
    with TableInfo<$XrayFilesTable, XrayFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XrayFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES visits (id)',
    ),
  );
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
  static const VerificationMeta _fileNumberMeta = const VerificationMeta(
    'fileNumber',
  );
  @override
  late final GeneratedColumn<int> fileNumber = GeneratedColumn<int>(
    'file_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extensionMeta = const VerificationMeta(
    'extension',
  );
  @override
  late final GeneratedColumn<String> extension = GeneratedColumn<String>(
    'extension',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mayContainIdentifiersMeta =
      const VerificationMeta('mayContainIdentifiers');
  @override
  late final GeneratedColumn<bool> mayContainIdentifiers =
      GeneratedColumn<bool>(
        'may_contain_identifiers',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("may_contain_identifiers" IN (0, 1))',
        ),
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusReasonMeta = const VerificationMeta(
    'statusReason',
  );
  @override
  late final GeneratedColumn<String> statusReason = GeneratedColumn<String>(
    'status_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusChangedAtMeta = const VerificationMeta(
    'statusChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusChangedAt =
      GeneratedColumn<DateTime>(
        'status_changed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operatorIdMeta = const VerificationMeta(
    'operatorId',
  );
  @override
  late final GeneratedColumn<String> operatorId = GeneratedColumn<String>(
    'operator_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    visitId,
    studyId,
    fileNumber,
    fileName,
    extension,
    sourceType,
    sizeBytes,
    sha256,
    mayContainIdentifiers,
    status,
    statusReason,
    statusChangedAt,
    addedAt,
    formVersion,
    operatorId,
    isTest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xray_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<XrayFileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_visitIdMeta);
    }
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
    if (data.containsKey('file_number')) {
      context.handle(
        _fileNumberMeta,
        fileNumber.isAcceptableOrUnknown(data['file_number']!, _fileNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNumberMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('extension')) {
      context.handle(
        _extensionMeta,
        extension.isAcceptableOrUnknown(data['extension']!, _extensionMeta),
      );
    } else if (isInserting) {
      context.missing(_extensionMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('may_contain_identifiers')) {
      context.handle(
        _mayContainIdentifiersMeta,
        mayContainIdentifiers.isAcceptableOrUnknown(
          data['may_contain_identifiers']!,
          _mayContainIdentifiersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mayContainIdentifiersMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('status_reason')) {
      context.handle(
        _statusReasonMeta,
        statusReason.isAcceptableOrUnknown(
          data['status_reason']!,
          _statusReasonMeta,
        ),
      );
    }
    if (data.containsKey('status_changed_at')) {
      context.handle(
        _statusChangedAtMeta,
        statusChangedAt.isAcceptableOrUnknown(
          data['status_changed_at']!,
          _statusChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('operator_id')) {
      context.handle(
        _operatorIdMeta,
        operatorId.isAcceptableOrUnknown(data['operator_id']!, _operatorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_operatorIdMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XrayFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XrayFileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      )!,
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      fileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_number'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      extension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extension'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      mayContainIdentifiers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}may_contain_identifiers'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      statusReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_reason'],
      ),
      statusChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_changed_at'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      operatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator_id'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
    );
  }

  @override
  $XrayFilesTable createAlias(String alias) {
    return $XrayFilesTable(attachedDatabase, alias);
  }
}

class XrayFileRow extends DataClass implements Insertable<XrayFileRow> {
  final String id;
  final String visitId;
  final String studyId;
  final int fileNumber;
  final String fileName;
  final String extension;

  /// `digital_file`, `film_photo` or `screen_photo`.
  final String sourceType;
  final int sizeBytes;
  final String sha256;
  final bool mayContainIdentifiers;

  /// `kept` or `rejected`.
  final String status;
  final String? statusReason;
  final DateTime? statusChangedAt;
  final DateTime addedAt;
  final String formVersion;
  final String operatorId;
  final bool isTest;
  const XrayFileRow({
    required this.id,
    required this.visitId,
    required this.studyId,
    required this.fileNumber,
    required this.fileName,
    required this.extension,
    required this.sourceType,
    required this.sizeBytes,
    required this.sha256,
    required this.mayContainIdentifiers,
    required this.status,
    this.statusReason,
    this.statusChangedAt,
    required this.addedAt,
    required this.formVersion,
    required this.operatorId,
    required this.isTest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['visit_id'] = Variable<String>(visitId);
    map['study_id'] = Variable<String>(studyId);
    map['file_number'] = Variable<int>(fileNumber);
    map['file_name'] = Variable<String>(fileName);
    map['extension'] = Variable<String>(extension);
    map['source_type'] = Variable<String>(sourceType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    map['may_contain_identifiers'] = Variable<bool>(mayContainIdentifiers);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || statusReason != null) {
      map['status_reason'] = Variable<String>(statusReason);
    }
    if (!nullToAbsent || statusChangedAt != null) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    map['form_version'] = Variable<String>(formVersion);
    map['operator_id'] = Variable<String>(operatorId);
    map['is_test'] = Variable<bool>(isTest);
    return map;
  }

  XrayFilesCompanion toCompanion(bool nullToAbsent) {
    return XrayFilesCompanion(
      id: Value(id),
      visitId: Value(visitId),
      studyId: Value(studyId),
      fileNumber: Value(fileNumber),
      fileName: Value(fileName),
      extension: Value(extension),
      sourceType: Value(sourceType),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      mayContainIdentifiers: Value(mayContainIdentifiers),
      status: Value(status),
      statusReason: statusReason == null && nullToAbsent
          ? const Value.absent()
          : Value(statusReason),
      statusChangedAt: statusChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusChangedAt),
      addedAt: Value(addedAt),
      formVersion: Value(formVersion),
      operatorId: Value(operatorId),
      isTest: Value(isTest),
    );
  }

  factory XrayFileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XrayFileRow(
      id: serializer.fromJson<String>(json['id']),
      visitId: serializer.fromJson<String>(json['visitId']),
      studyId: serializer.fromJson<String>(json['studyId']),
      fileNumber: serializer.fromJson<int>(json['fileNumber']),
      fileName: serializer.fromJson<String>(json['fileName']),
      extension: serializer.fromJson<String>(json['extension']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      mayContainIdentifiers: serializer.fromJson<bool>(
        json['mayContainIdentifiers'],
      ),
      status: serializer.fromJson<String>(json['status']),
      statusReason: serializer.fromJson<String?>(json['statusReason']),
      statusChangedAt: serializer.fromJson<DateTime?>(json['statusChangedAt']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      operatorId: serializer.fromJson<String>(json['operatorId']),
      isTest: serializer.fromJson<bool>(json['isTest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'visitId': serializer.toJson<String>(visitId),
      'studyId': serializer.toJson<String>(studyId),
      'fileNumber': serializer.toJson<int>(fileNumber),
      'fileName': serializer.toJson<String>(fileName),
      'extension': serializer.toJson<String>(extension),
      'sourceType': serializer.toJson<String>(sourceType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'mayContainIdentifiers': serializer.toJson<bool>(mayContainIdentifiers),
      'status': serializer.toJson<String>(status),
      'statusReason': serializer.toJson<String?>(statusReason),
      'statusChangedAt': serializer.toJson<DateTime?>(statusChangedAt),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'formVersion': serializer.toJson<String>(formVersion),
      'operatorId': serializer.toJson<String>(operatorId),
      'isTest': serializer.toJson<bool>(isTest),
    };
  }

  XrayFileRow copyWith({
    String? id,
    String? visitId,
    String? studyId,
    int? fileNumber,
    String? fileName,
    String? extension,
    String? sourceType,
    int? sizeBytes,
    String? sha256,
    bool? mayContainIdentifiers,
    String? status,
    Value<String?> statusReason = const Value.absent(),
    Value<DateTime?> statusChangedAt = const Value.absent(),
    DateTime? addedAt,
    String? formVersion,
    String? operatorId,
    bool? isTest,
  }) => XrayFileRow(
    id: id ?? this.id,
    visitId: visitId ?? this.visitId,
    studyId: studyId ?? this.studyId,
    fileNumber: fileNumber ?? this.fileNumber,
    fileName: fileName ?? this.fileName,
    extension: extension ?? this.extension,
    sourceType: sourceType ?? this.sourceType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    mayContainIdentifiers: mayContainIdentifiers ?? this.mayContainIdentifiers,
    status: status ?? this.status,
    statusReason: statusReason.present ? statusReason.value : this.statusReason,
    statusChangedAt: statusChangedAt.present
        ? statusChangedAt.value
        : this.statusChangedAt,
    addedAt: addedAt ?? this.addedAt,
    formVersion: formVersion ?? this.formVersion,
    operatorId: operatorId ?? this.operatorId,
    isTest: isTest ?? this.isTest,
  );
  XrayFileRow copyWithCompanion(XrayFilesCompanion data) {
    return XrayFileRow(
      id: data.id.present ? data.id.value : this.id,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      fileNumber: data.fileNumber.present
          ? data.fileNumber.value
          : this.fileNumber,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      extension: data.extension.present ? data.extension.value : this.extension,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      mayContainIdentifiers: data.mayContainIdentifiers.present
          ? data.mayContainIdentifiers.value
          : this.mayContainIdentifiers,
      status: data.status.present ? data.status.value : this.status,
      statusReason: data.statusReason.present
          ? data.statusReason.value
          : this.statusReason,
      statusChangedAt: data.statusChangedAt.present
          ? data.statusChangedAt.value
          : this.statusChangedAt,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      operatorId: data.operatorId.present
          ? data.operatorId.value
          : this.operatorId,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XrayFileRow(')
          ..write('id: $id, ')
          ..write('visitId: $visitId, ')
          ..write('studyId: $studyId, ')
          ..write('fileNumber: $fileNumber, ')
          ..write('fileName: $fileName, ')
          ..write('extension: $extension, ')
          ..write('sourceType: $sourceType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('mayContainIdentifiers: $mayContainIdentifiers, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('formVersion: $formVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('isTest: $isTest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    visitId,
    studyId,
    fileNumber,
    fileName,
    extension,
    sourceType,
    sizeBytes,
    sha256,
    mayContainIdentifiers,
    status,
    statusReason,
    statusChangedAt,
    addedAt,
    formVersion,
    operatorId,
    isTest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XrayFileRow &&
          other.id == this.id &&
          other.visitId == this.visitId &&
          other.studyId == this.studyId &&
          other.fileNumber == this.fileNumber &&
          other.fileName == this.fileName &&
          other.extension == this.extension &&
          other.sourceType == this.sourceType &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.mayContainIdentifiers == this.mayContainIdentifiers &&
          other.status == this.status &&
          other.statusReason == this.statusReason &&
          other.statusChangedAt == this.statusChangedAt &&
          other.addedAt == this.addedAt &&
          other.formVersion == this.formVersion &&
          other.operatorId == this.operatorId &&
          other.isTest == this.isTest);
}

class XrayFilesCompanion extends UpdateCompanion<XrayFileRow> {
  final Value<String> id;
  final Value<String> visitId;
  final Value<String> studyId;
  final Value<int> fileNumber;
  final Value<String> fileName;
  final Value<String> extension;
  final Value<String> sourceType;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<bool> mayContainIdentifiers;
  final Value<String> status;
  final Value<String?> statusReason;
  final Value<DateTime?> statusChangedAt;
  final Value<DateTime> addedAt;
  final Value<String> formVersion;
  final Value<String> operatorId;
  final Value<bool> isTest;
  final Value<int> rowid;
  const XrayFilesCompanion({
    this.id = const Value.absent(),
    this.visitId = const Value.absent(),
    this.studyId = const Value.absent(),
    this.fileNumber = const Value.absent(),
    this.fileName = const Value.absent(),
    this.extension = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.mayContainIdentifiers = const Value.absent(),
    this.status = const Value.absent(),
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.operatorId = const Value.absent(),
    this.isTest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  XrayFilesCompanion.insert({
    required String id,
    required String visitId,
    required String studyId,
    required int fileNumber,
    required String fileName,
    required String extension,
    required String sourceType,
    required int sizeBytes,
    required String sha256,
    required bool mayContainIdentifiers,
    required String status,
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    required DateTime addedAt,
    required String formVersion,
    required String operatorId,
    required bool isTest,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       visitId = Value(visitId),
       studyId = Value(studyId),
       fileNumber = Value(fileNumber),
       fileName = Value(fileName),
       extension = Value(extension),
       sourceType = Value(sourceType),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256),
       mayContainIdentifiers = Value(mayContainIdentifiers),
       status = Value(status),
       addedAt = Value(addedAt),
       formVersion = Value(formVersion),
       operatorId = Value(operatorId),
       isTest = Value(isTest);
  static Insertable<XrayFileRow> custom({
    Expression<String>? id,
    Expression<String>? visitId,
    Expression<String>? studyId,
    Expression<int>? fileNumber,
    Expression<String>? fileName,
    Expression<String>? extension,
    Expression<String>? sourceType,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<bool>? mayContainIdentifiers,
    Expression<String>? status,
    Expression<String>? statusReason,
    Expression<DateTime>? statusChangedAt,
    Expression<DateTime>? addedAt,
    Expression<String>? formVersion,
    Expression<String>? operatorId,
    Expression<bool>? isTest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (visitId != null) 'visit_id': visitId,
      if (studyId != null) 'study_id': studyId,
      if (fileNumber != null) 'file_number': fileNumber,
      if (fileName != null) 'file_name': fileName,
      if (extension != null) 'extension': extension,
      if (sourceType != null) 'source_type': sourceType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (mayContainIdentifiers != null)
        'may_contain_identifiers': mayContainIdentifiers,
      if (status != null) 'status': status,
      if (statusReason != null) 'status_reason': statusReason,
      if (statusChangedAt != null) 'status_changed_at': statusChangedAt,
      if (addedAt != null) 'added_at': addedAt,
      if (formVersion != null) 'form_version': formVersion,
      if (operatorId != null) 'operator_id': operatorId,
      if (isTest != null) 'is_test': isTest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  XrayFilesCompanion copyWith({
    Value<String>? id,
    Value<String>? visitId,
    Value<String>? studyId,
    Value<int>? fileNumber,
    Value<String>? fileName,
    Value<String>? extension,
    Value<String>? sourceType,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<bool>? mayContainIdentifiers,
    Value<String>? status,
    Value<String?>? statusReason,
    Value<DateTime?>? statusChangedAt,
    Value<DateTime>? addedAt,
    Value<String>? formVersion,
    Value<String>? operatorId,
    Value<bool>? isTest,
    Value<int>? rowid,
  }) {
    return XrayFilesCompanion(
      id: id ?? this.id,
      visitId: visitId ?? this.visitId,
      studyId: studyId ?? this.studyId,
      fileNumber: fileNumber ?? this.fileNumber,
      fileName: fileName ?? this.fileName,
      extension: extension ?? this.extension,
      sourceType: sourceType ?? this.sourceType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      mayContainIdentifiers:
          mayContainIdentifiers ?? this.mayContainIdentifiers,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      addedAt: addedAt ?? this.addedAt,
      formVersion: formVersion ?? this.formVersion,
      operatorId: operatorId ?? this.operatorId,
      isTest: isTest ?? this.isTest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (fileNumber.present) {
      map['file_number'] = Variable<int>(fileNumber.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (extension.present) {
      map['extension'] = Variable<String>(extension.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (mayContainIdentifiers.present) {
      map['may_contain_identifiers'] = Variable<bool>(
        mayContainIdentifiers.value,
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusReason.present) {
      map['status_reason'] = Variable<String>(statusReason.value);
    }
    if (statusChangedAt.present) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (operatorId.present) {
      map['operator_id'] = Variable<String>(operatorId.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XrayFilesCompanion(')
          ..write('id: $id, ')
          ..write('visitId: $visitId, ')
          ..write('studyId: $studyId, ')
          ..write('fileNumber: $fileNumber, ')
          ..write('fileName: $fileName, ')
          ..write('extension: $extension, ')
          ..write('sourceType: $sourceType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('mayContainIdentifiers: $mayContainIdentifiers, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('formVersion: $formVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('isTest: $isTest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditLogTable extends AuditLog with TableInfo<$AuditLogTable, AuditRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _visitIdMeta = const VerificationMeta(
    'visitId',
  );
  @override
  late final GeneratedColumn<String> visitId = GeneratedColumn<String>(
    'visit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oldValueMeta = const VerificationMeta(
    'oldValue',
  );
  @override
  late final GeneratedColumn<String> oldValue = GeneratedColumn<String>(
    'old_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newValueMeta = const VerificationMeta(
    'newValue',
  );
  @override
  late final GeneratedColumn<String> newValue = GeneratedColumn<String>(
    'new_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _operatorIdMeta = const VerificationMeta(
    'operatorId',
  );
  @override
  late final GeneratedColumn<String> operatorId = GeneratedColumn<String>(
    'operator_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    action,
    studyId,
    visitId,
    target,
    oldValue,
    newValue,
    note,
    reason,
    formVersion,
    operatorId,
    deviceId,
    appVersion,
    isTest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    }
    if (data.containsKey('visit_id')) {
      context.handle(
        _visitIdMeta,
        visitId.isAcceptableOrUnknown(data['visit_id']!, _visitIdMeta),
      );
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('old_value')) {
      context.handle(
        _oldValueMeta,
        oldValue.isAcceptableOrUnknown(data['old_value']!, _oldValueMeta),
      );
    }
    if (data.containsKey('new_value')) {
      context.handle(
        _newValueMeta,
        newValue.isAcceptableOrUnknown(data['new_value']!, _newValueMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    }
    if (data.containsKey('operator_id')) {
      context.handle(
        _operatorIdMeta,
        operatorId.isAcceptableOrUnknown(data['operator_id']!, _operatorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_operatorIdMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      ),
      visitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_id'],
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      oldValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}old_value'],
      ),
      newValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}new_value'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      ),
      operatorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operator_id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
    );
  }

  @override
  $AuditLogTable createAlias(String alias) {
    return $AuditLogTable(attachedDatabase, alias);
  }
}

class AuditRow extends DataClass implements Insertable<AuditRow> {
  final String id;
  final DateTime at;

  /// One of [AuditActions].
  final String action;
  final String? studyId;
  final String? visitId;

  /// What changed: a question key or a file name.
  final String? target;
  final String? oldValue;
  final String? newValue;

  /// Extra detail, e.g. why a recording was set aside.
  final String? note;

  /// Why the worker made the change (a reason code).
  final String? reason;
  final String? formVersion;
  final String operatorId;
  final String deviceId;
  final String appVersion;
  final bool isTest;
  const AuditRow({
    required this.id,
    required this.at,
    required this.action,
    this.studyId,
    this.visitId,
    this.target,
    this.oldValue,
    this.newValue,
    this.note,
    this.reason,
    this.formVersion,
    required this.operatorId,
    required this.deviceId,
    required this.appVersion,
    required this.isTest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<DateTime>(at);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || studyId != null) {
      map['study_id'] = Variable<String>(studyId);
    }
    if (!nullToAbsent || visitId != null) {
      map['visit_id'] = Variable<String>(visitId);
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    if (!nullToAbsent || oldValue != null) {
      map['old_value'] = Variable<String>(oldValue);
    }
    if (!nullToAbsent || newValue != null) {
      map['new_value'] = Variable<String>(newValue);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    if (!nullToAbsent || formVersion != null) {
      map['form_version'] = Variable<String>(formVersion);
    }
    map['operator_id'] = Variable<String>(operatorId);
    map['device_id'] = Variable<String>(deviceId);
    map['app_version'] = Variable<String>(appVersion);
    map['is_test'] = Variable<bool>(isTest);
    return map;
  }

  AuditLogCompanion toCompanion(bool nullToAbsent) {
    return AuditLogCompanion(
      id: Value(id),
      at: Value(at),
      action: Value(action),
      studyId: studyId == null && nullToAbsent
          ? const Value.absent()
          : Value(studyId),
      visitId: visitId == null && nullToAbsent
          ? const Value.absent()
          : Value(visitId),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      oldValue: oldValue == null && nullToAbsent
          ? const Value.absent()
          : Value(oldValue),
      newValue: newValue == null && nullToAbsent
          ? const Value.absent()
          : Value(newValue),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      formVersion: formVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(formVersion),
      operatorId: Value(operatorId),
      deviceId: Value(deviceId),
      appVersion: Value(appVersion),
      isTest: Value(isTest),
    );
  }

  factory AuditRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditRow(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      action: serializer.fromJson<String>(json['action']),
      studyId: serializer.fromJson<String?>(json['studyId']),
      visitId: serializer.fromJson<String?>(json['visitId']),
      target: serializer.fromJson<String?>(json['target']),
      oldValue: serializer.fromJson<String?>(json['oldValue']),
      newValue: serializer.fromJson<String?>(json['newValue']),
      note: serializer.fromJson<String?>(json['note']),
      reason: serializer.fromJson<String?>(json['reason']),
      formVersion: serializer.fromJson<String?>(json['formVersion']),
      operatorId: serializer.fromJson<String>(json['operatorId']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      isTest: serializer.fromJson<bool>(json['isTest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<DateTime>(at),
      'action': serializer.toJson<String>(action),
      'studyId': serializer.toJson<String?>(studyId),
      'visitId': serializer.toJson<String?>(visitId),
      'target': serializer.toJson<String?>(target),
      'oldValue': serializer.toJson<String?>(oldValue),
      'newValue': serializer.toJson<String?>(newValue),
      'note': serializer.toJson<String?>(note),
      'reason': serializer.toJson<String?>(reason),
      'formVersion': serializer.toJson<String?>(formVersion),
      'operatorId': serializer.toJson<String>(operatorId),
      'deviceId': serializer.toJson<String>(deviceId),
      'appVersion': serializer.toJson<String>(appVersion),
      'isTest': serializer.toJson<bool>(isTest),
    };
  }

  AuditRow copyWith({
    String? id,
    DateTime? at,
    String? action,
    Value<String?> studyId = const Value.absent(),
    Value<String?> visitId = const Value.absent(),
    Value<String?> target = const Value.absent(),
    Value<String?> oldValue = const Value.absent(),
    Value<String?> newValue = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> reason = const Value.absent(),
    Value<String?> formVersion = const Value.absent(),
    String? operatorId,
    String? deviceId,
    String? appVersion,
    bool? isTest,
  }) => AuditRow(
    id: id ?? this.id,
    at: at ?? this.at,
    action: action ?? this.action,
    studyId: studyId.present ? studyId.value : this.studyId,
    visitId: visitId.present ? visitId.value : this.visitId,
    target: target.present ? target.value : this.target,
    oldValue: oldValue.present ? oldValue.value : this.oldValue,
    newValue: newValue.present ? newValue.value : this.newValue,
    note: note.present ? note.value : this.note,
    reason: reason.present ? reason.value : this.reason,
    formVersion: formVersion.present ? formVersion.value : this.formVersion,
    operatorId: operatorId ?? this.operatorId,
    deviceId: deviceId ?? this.deviceId,
    appVersion: appVersion ?? this.appVersion,
    isTest: isTest ?? this.isTest,
  );
  AuditRow copyWithCompanion(AuditLogCompanion data) {
    return AuditRow(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      action: data.action.present ? data.action.value : this.action,
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      visitId: data.visitId.present ? data.visitId.value : this.visitId,
      target: data.target.present ? data.target.value : this.target,
      oldValue: data.oldValue.present ? data.oldValue.value : this.oldValue,
      newValue: data.newValue.present ? data.newValue.value : this.newValue,
      note: data.note.present ? data.note.value : this.note,
      reason: data.reason.present ? data.reason.value : this.reason,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      operatorId: data.operatorId.present
          ? data.operatorId.value
          : this.operatorId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditRow(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('studyId: $studyId, ')
          ..write('visitId: $visitId, ')
          ..write('target: $target, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('note: $note, ')
          ..write('reason: $reason, ')
          ..write('formVersion: $formVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    at,
    action,
    studyId,
    visitId,
    target,
    oldValue,
    newValue,
    note,
    reason,
    formVersion,
    operatorId,
    deviceId,
    appVersion,
    isTest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditRow &&
          other.id == this.id &&
          other.at == this.at &&
          other.action == this.action &&
          other.studyId == this.studyId &&
          other.visitId == this.visitId &&
          other.target == this.target &&
          other.oldValue == this.oldValue &&
          other.newValue == this.newValue &&
          other.note == this.note &&
          other.reason == this.reason &&
          other.formVersion == this.formVersion &&
          other.operatorId == this.operatorId &&
          other.deviceId == this.deviceId &&
          other.appVersion == this.appVersion &&
          other.isTest == this.isTest);
}

class AuditLogCompanion extends UpdateCompanion<AuditRow> {
  final Value<String> id;
  final Value<DateTime> at;
  final Value<String> action;
  final Value<String?> studyId;
  final Value<String?> visitId;
  final Value<String?> target;
  final Value<String?> oldValue;
  final Value<String?> newValue;
  final Value<String?> note;
  final Value<String?> reason;
  final Value<String?> formVersion;
  final Value<String> operatorId;
  final Value<String> deviceId;
  final Value<String> appVersion;
  final Value<bool> isTest;
  final Value<int> rowid;
  const AuditLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.action = const Value.absent(),
    this.studyId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.target = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.note = const Value.absent(),
    this.reason = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.operatorId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.isTest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AuditLogCompanion.insert({
    required String id,
    required DateTime at,
    required String action,
    this.studyId = const Value.absent(),
    this.visitId = const Value.absent(),
    this.target = const Value.absent(),
    this.oldValue = const Value.absent(),
    this.newValue = const Value.absent(),
    this.note = const Value.absent(),
    this.reason = const Value.absent(),
    this.formVersion = const Value.absent(),
    required String operatorId,
    required String deviceId,
    required String appVersion,
    required bool isTest,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       at = Value(at),
       action = Value(action),
       operatorId = Value(operatorId),
       deviceId = Value(deviceId),
       appVersion = Value(appVersion),
       isTest = Value(isTest);
  static Insertable<AuditRow> custom({
    Expression<String>? id,
    Expression<DateTime>? at,
    Expression<String>? action,
    Expression<String>? studyId,
    Expression<String>? visitId,
    Expression<String>? target,
    Expression<String>? oldValue,
    Expression<String>? newValue,
    Expression<String>? note,
    Expression<String>? reason,
    Expression<String>? formVersion,
    Expression<String>? operatorId,
    Expression<String>? deviceId,
    Expression<String>? appVersion,
    Expression<bool>? isTest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (action != null) 'action': action,
      if (studyId != null) 'study_id': studyId,
      if (visitId != null) 'visit_id': visitId,
      if (target != null) 'target': target,
      if (oldValue != null) 'old_value': oldValue,
      if (newValue != null) 'new_value': newValue,
      if (note != null) 'note': note,
      if (reason != null) 'reason': reason,
      if (formVersion != null) 'form_version': formVersion,
      if (operatorId != null) 'operator_id': operatorId,
      if (deviceId != null) 'device_id': deviceId,
      if (appVersion != null) 'app_version': appVersion,
      if (isTest != null) 'is_test': isTest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AuditLogCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? at,
    Value<String>? action,
    Value<String?>? studyId,
    Value<String?>? visitId,
    Value<String?>? target,
    Value<String?>? oldValue,
    Value<String?>? newValue,
    Value<String?>? note,
    Value<String?>? reason,
    Value<String?>? formVersion,
    Value<String>? operatorId,
    Value<String>? deviceId,
    Value<String>? appVersion,
    Value<bool>? isTest,
    Value<int>? rowid,
  }) {
    return AuditLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      action: action ?? this.action,
      studyId: studyId ?? this.studyId,
      visitId: visitId ?? this.visitId,
      target: target ?? this.target,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      note: note ?? this.note,
      reason: reason ?? this.reason,
      formVersion: formVersion ?? this.formVersion,
      operatorId: operatorId ?? this.operatorId,
      deviceId: deviceId ?? this.deviceId,
      appVersion: appVersion ?? this.appVersion,
      isTest: isTest ?? this.isTest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (visitId.present) {
      map['visit_id'] = Variable<String>(visitId.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (oldValue.present) {
      map['old_value'] = Variable<String>(oldValue.value);
    }
    if (newValue.present) {
      map['new_value'] = Variable<String>(newValue.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (operatorId.present) {
      map['operator_id'] = Variable<String>(operatorId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('studyId: $studyId, ')
          ..write('visitId: $visitId, ')
          ..write('target: $target, ')
          ..write('oldValue: $oldValue, ')
          ..write('newValue: $newValue, ')
          ..write('note: $note, ')
          ..write('reason: $reason, ')
          ..write('formVersion: $formVersion, ')
          ..write('operatorId: $operatorId, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LabResultsTable extends LabResults
    with TableInfo<$LabResultsTable, LabResultRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LabResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
  static const VerificationMeta _testNumberMeta = const VerificationMeta(
    'testNumber',
  );
  @override
  late final GeneratedColumn<int> testNumber = GeneratedColumn<int>(
    'test_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formIdMeta = const VerificationMeta('formId');
  @override
  late final GeneratedColumn<String> formId = GeneratedColumn<String>(
    'form_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answersMeta = const VerificationMeta(
    'answers',
  );
  @override
  late final GeneratedColumn<String> answers = GeneratedColumn<String>(
    'answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusReasonMeta = const VerificationMeta(
    'statusReason',
  );
  @override
  late final GeneratedColumn<String> statusReason = GeneratedColumn<String>(
    'status_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusChangedAtMeta = const VerificationMeta(
    'statusChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusChangedAt =
      GeneratedColumn<DateTime>(
        'status_changed_at',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studyId,
    testNumber,
    formId,
    formVersion,
    answers,
    status,
    statusReason,
    statusChangedAt,
    createdAt,
    createdBy,
    updatedAt,
    deviceId,
    appVersion,
    isTest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lab_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<LabResultRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
    if (data.containsKey('test_number')) {
      context.handle(
        _testNumberMeta,
        testNumber.isAcceptableOrUnknown(data['test_number']!, _testNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_testNumberMeta);
    }
    if (data.containsKey('form_id')) {
      context.handle(
        _formIdMeta,
        formId.isAcceptableOrUnknown(data['form_id']!, _formIdMeta),
      );
    } else if (isInserting) {
      context.missing(_formIdMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('answers')) {
      context.handle(
        _answersMeta,
        answers.isAcceptableOrUnknown(data['answers']!, _answersMeta),
      );
    } else if (isInserting) {
      context.missing(_answersMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('status_reason')) {
      context.handle(
        _statusReasonMeta,
        statusReason.isAcceptableOrUnknown(
          data['status_reason']!,
          _statusReasonMeta,
        ),
      );
    }
    if (data.containsKey('status_changed_at')) {
      context.handle(
        _statusChangedAtMeta,
        statusChangedAt.isAcceptableOrUnknown(
          data['status_changed_at']!,
          _statusChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LabResultRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LabResultRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      testNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}test_number'],
      )!,
      formId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_id'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      answers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      statusReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_reason'],
      ),
      statusChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_changed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
    );
  }

  @override
  $LabResultsTable createAlias(String alias) {
    return $LabResultsTable(attachedDatabase, alias);
  }
}

class LabResultRow extends DataClass implements Insertable<LabResultRow> {
  final String id;
  final String studyId;
  final int testNumber;
  final String formId;
  final String formVersion;
  final String answers;

  /// `kept` or `rejected`.
  final String status;
  final String? statusReason;
  final DateTime? statusChangedAt;
  final DateTime createdAt;
  final String createdBy;
  final DateTime updatedAt;
  final String deviceId;
  final String appVersion;
  final bool isTest;
  const LabResultRow({
    required this.id,
    required this.studyId,
    required this.testNumber,
    required this.formId,
    required this.formVersion,
    required this.answers,
    required this.status,
    this.statusReason,
    this.statusChangedAt,
    required this.createdAt,
    required this.createdBy,
    required this.updatedAt,
    required this.deviceId,
    required this.appVersion,
    required this.isTest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['study_id'] = Variable<String>(studyId);
    map['test_number'] = Variable<int>(testNumber);
    map['form_id'] = Variable<String>(formId);
    map['form_version'] = Variable<String>(formVersion);
    map['answers'] = Variable<String>(answers);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || statusReason != null) {
      map['status_reason'] = Variable<String>(statusReason);
    }
    if (!nullToAbsent || statusChangedAt != null) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['created_by'] = Variable<String>(createdBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['device_id'] = Variable<String>(deviceId);
    map['app_version'] = Variable<String>(appVersion);
    map['is_test'] = Variable<bool>(isTest);
    return map;
  }

  LabResultsCompanion toCompanion(bool nullToAbsent) {
    return LabResultsCompanion(
      id: Value(id),
      studyId: Value(studyId),
      testNumber: Value(testNumber),
      formId: Value(formId),
      formVersion: Value(formVersion),
      answers: Value(answers),
      status: Value(status),
      statusReason: statusReason == null && nullToAbsent
          ? const Value.absent()
          : Value(statusReason),
      statusChangedAt: statusChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusChangedAt),
      createdAt: Value(createdAt),
      createdBy: Value(createdBy),
      updatedAt: Value(updatedAt),
      deviceId: Value(deviceId),
      appVersion: Value(appVersion),
      isTest: Value(isTest),
    );
  }

  factory LabResultRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LabResultRow(
      id: serializer.fromJson<String>(json['id']),
      studyId: serializer.fromJson<String>(json['studyId']),
      testNumber: serializer.fromJson<int>(json['testNumber']),
      formId: serializer.fromJson<String>(json['formId']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      answers: serializer.fromJson<String>(json['answers']),
      status: serializer.fromJson<String>(json['status']),
      statusReason: serializer.fromJson<String?>(json['statusReason']),
      statusChangedAt: serializer.fromJson<DateTime?>(json['statusChangedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      isTest: serializer.fromJson<bool>(json['isTest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'studyId': serializer.toJson<String>(studyId),
      'testNumber': serializer.toJson<int>(testNumber),
      'formId': serializer.toJson<String>(formId),
      'formVersion': serializer.toJson<String>(formVersion),
      'answers': serializer.toJson<String>(answers),
      'status': serializer.toJson<String>(status),
      'statusReason': serializer.toJson<String?>(statusReason),
      'statusChangedAt': serializer.toJson<DateTime?>(statusChangedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deviceId': serializer.toJson<String>(deviceId),
      'appVersion': serializer.toJson<String>(appVersion),
      'isTest': serializer.toJson<bool>(isTest),
    };
  }

  LabResultRow copyWith({
    String? id,
    String? studyId,
    int? testNumber,
    String? formId,
    String? formVersion,
    String? answers,
    String? status,
    Value<String?> statusReason = const Value.absent(),
    Value<DateTime?> statusChangedAt = const Value.absent(),
    DateTime? createdAt,
    String? createdBy,
    DateTime? updatedAt,
    String? deviceId,
    String? appVersion,
    bool? isTest,
  }) => LabResultRow(
    id: id ?? this.id,
    studyId: studyId ?? this.studyId,
    testNumber: testNumber ?? this.testNumber,
    formId: formId ?? this.formId,
    formVersion: formVersion ?? this.formVersion,
    answers: answers ?? this.answers,
    status: status ?? this.status,
    statusReason: statusReason.present ? statusReason.value : this.statusReason,
    statusChangedAt: statusChangedAt.present
        ? statusChangedAt.value
        : this.statusChangedAt,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy ?? this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    deviceId: deviceId ?? this.deviceId,
    appVersion: appVersion ?? this.appVersion,
    isTest: isTest ?? this.isTest,
  );
  LabResultRow copyWithCompanion(LabResultsCompanion data) {
    return LabResultRow(
      id: data.id.present ? data.id.value : this.id,
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      testNumber: data.testNumber.present
          ? data.testNumber.value
          : this.testNumber,
      formId: data.formId.present ? data.formId.value : this.formId,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      answers: data.answers.present ? data.answers.value : this.answers,
      status: data.status.present ? data.status.value : this.status,
      statusReason: data.statusReason.present
          ? data.statusReason.value
          : this.statusReason,
      statusChangedAt: data.statusChangedAt.present
          ? data.statusChangedAt.value
          : this.statusChangedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LabResultRow(')
          ..write('id: $id, ')
          ..write('studyId: $studyId, ')
          ..write('testNumber: $testNumber, ')
          ..write('formId: $formId, ')
          ..write('formVersion: $formVersion, ')
          ..write('answers: $answers, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studyId,
    testNumber,
    formId,
    formVersion,
    answers,
    status,
    statusReason,
    statusChangedAt,
    createdAt,
    createdBy,
    updatedAt,
    deviceId,
    appVersion,
    isTest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LabResultRow &&
          other.id == this.id &&
          other.studyId == this.studyId &&
          other.testNumber == this.testNumber &&
          other.formId == this.formId &&
          other.formVersion == this.formVersion &&
          other.answers == this.answers &&
          other.status == this.status &&
          other.statusReason == this.statusReason &&
          other.statusChangedAt == this.statusChangedAt &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.deviceId == this.deviceId &&
          other.appVersion == this.appVersion &&
          other.isTest == this.isTest);
}

class LabResultsCompanion extends UpdateCompanion<LabResultRow> {
  final Value<String> id;
  final Value<String> studyId;
  final Value<int> testNumber;
  final Value<String> formId;
  final Value<String> formVersion;
  final Value<String> answers;
  final Value<String> status;
  final Value<String?> statusReason;
  final Value<DateTime?> statusChangedAt;
  final Value<DateTime> createdAt;
  final Value<String> createdBy;
  final Value<DateTime> updatedAt;
  final Value<String> deviceId;
  final Value<String> appVersion;
  final Value<bool> isTest;
  final Value<int> rowid;
  const LabResultsCompanion({
    this.id = const Value.absent(),
    this.studyId = const Value.absent(),
    this.testNumber = const Value.absent(),
    this.formId = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.answers = const Value.absent(),
    this.status = const Value.absent(),
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.isTest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LabResultsCompanion.insert({
    required String id,
    required String studyId,
    required int testNumber,
    required String formId,
    required String formVersion,
    required String answers,
    required String status,
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    required DateTime createdAt,
    required String createdBy,
    required DateTime updatedAt,
    required String deviceId,
    required String appVersion,
    required bool isTest,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       studyId = Value(studyId),
       testNumber = Value(testNumber),
       formId = Value(formId),
       formVersion = Value(formVersion),
       answers = Value(answers),
       status = Value(status),
       createdAt = Value(createdAt),
       createdBy = Value(createdBy),
       updatedAt = Value(updatedAt),
       deviceId = Value(deviceId),
       appVersion = Value(appVersion),
       isTest = Value(isTest);
  static Insertable<LabResultRow> custom({
    Expression<String>? id,
    Expression<String>? studyId,
    Expression<int>? testNumber,
    Expression<String>? formId,
    Expression<String>? formVersion,
    Expression<String>? answers,
    Expression<String>? status,
    Expression<String>? statusReason,
    Expression<DateTime>? statusChangedAt,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<String>? deviceId,
    Expression<String>? appVersion,
    Expression<bool>? isTest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studyId != null) 'study_id': studyId,
      if (testNumber != null) 'test_number': testNumber,
      if (formId != null) 'form_id': formId,
      if (formVersion != null) 'form_version': formVersion,
      if (answers != null) 'answers': answers,
      if (status != null) 'status': status,
      if (statusReason != null) 'status_reason': statusReason,
      if (statusChangedAt != null) 'status_changed_at': statusChangedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deviceId != null) 'device_id': deviceId,
      if (appVersion != null) 'app_version': appVersion,
      if (isTest != null) 'is_test': isTest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LabResultsCompanion copyWith({
    Value<String>? id,
    Value<String>? studyId,
    Value<int>? testNumber,
    Value<String>? formId,
    Value<String>? formVersion,
    Value<String>? answers,
    Value<String>? status,
    Value<String?>? statusReason,
    Value<DateTime?>? statusChangedAt,
    Value<DateTime>? createdAt,
    Value<String>? createdBy,
    Value<DateTime>? updatedAt,
    Value<String>? deviceId,
    Value<String>? appVersion,
    Value<bool>? isTest,
    Value<int>? rowid,
  }) {
    return LabResultsCompanion(
      id: id ?? this.id,
      studyId: studyId ?? this.studyId,
      testNumber: testNumber ?? this.testNumber,
      formId: formId ?? this.formId,
      formVersion: formVersion ?? this.formVersion,
      answers: answers ?? this.answers,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      deviceId: deviceId ?? this.deviceId,
      appVersion: appVersion ?? this.appVersion,
      isTest: isTest ?? this.isTest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (testNumber.present) {
      map['test_number'] = Variable<int>(testNumber.value);
    }
    if (formId.present) {
      map['form_id'] = Variable<String>(formId.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (answers.present) {
      map['answers'] = Variable<String>(answers.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusReason.present) {
      map['status_reason'] = Variable<String>(statusReason.value);
    }
    if (statusChangedAt.present) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabResultsCompanion(')
          ..write('id: $id, ')
          ..write('studyId: $studyId, ')
          ..write('testNumber: $testNumber, ')
          ..write('formId: $formId, ')
          ..write('formVersion: $formVersion, ')
          ..write('answers: $answers, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinalClassificationsTable extends FinalClassifications
    with TableInfo<$FinalClassificationsTable, ClassificationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinalClassificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
  static const VerificationMeta _formIdMeta = const VerificationMeta('formId');
  @override
  late final GeneratedColumn<String> formId = GeneratedColumn<String>(
    'form_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answersMeta = const VerificationMeta(
    'answers',
  );
  @override
  late final GeneratedColumn<String> answers = GeneratedColumn<String>(
    'answers',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    studyId,
    formId,
    formVersion,
    answers,
    createdAt,
    createdBy,
    updatedAt,
    updatedBy,
    deviceId,
    appVersion,
    isTest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'final_classification';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClassificationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
    if (data.containsKey('form_id')) {
      context.handle(
        _formIdMeta,
        formId.isAcceptableOrUnknown(data['form_id']!, _formIdMeta),
      );
    } else if (isInserting) {
      context.missing(_formIdMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('answers')) {
      context.handle(
        _answersMeta,
        answers.isAcceptableOrUnknown(data['answers']!, _answersMeta),
      );
    } else if (isInserting) {
      context.missing(_answersMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {studyId};
  @override
  ClassificationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClassificationRow(
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      formId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_id'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      answers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
    );
  }

  @override
  $FinalClassificationsTable createAlias(String alias) {
    return $FinalClassificationsTable(attachedDatabase, alias);
  }
}

class ClassificationRow extends DataClass
    implements Insertable<ClassificationRow> {
  final String studyId;
  final String formId;
  final String formVersion;
  final String answers;
  final DateTime createdAt;
  final String createdBy;
  final DateTime updatedAt;
  final String updatedBy;
  final String deviceId;
  final String appVersion;
  final bool isTest;
  const ClassificationRow({
    required this.studyId,
    required this.formId,
    required this.formVersion,
    required this.answers,
    required this.createdAt,
    required this.createdBy,
    required this.updatedAt,
    required this.updatedBy,
    required this.deviceId,
    required this.appVersion,
    required this.isTest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['study_id'] = Variable<String>(studyId);
    map['form_id'] = Variable<String>(formId);
    map['form_version'] = Variable<String>(formVersion);
    map['answers'] = Variable<String>(answers);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['created_by'] = Variable<String>(createdBy);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['device_id'] = Variable<String>(deviceId);
    map['app_version'] = Variable<String>(appVersion);
    map['is_test'] = Variable<bool>(isTest);
    return map;
  }

  FinalClassificationsCompanion toCompanion(bool nullToAbsent) {
    return FinalClassificationsCompanion(
      studyId: Value(studyId),
      formId: Value(formId),
      formVersion: Value(formVersion),
      answers: Value(answers),
      createdAt: Value(createdAt),
      createdBy: Value(createdBy),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deviceId: Value(deviceId),
      appVersion: Value(appVersion),
      isTest: Value(isTest),
    );
  }

  factory ClassificationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClassificationRow(
      studyId: serializer.fromJson<String>(json['studyId']),
      formId: serializer.fromJson<String>(json['formId']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      answers: serializer.fromJson<String>(json['answers']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      isTest: serializer.fromJson<bool>(json['isTest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'studyId': serializer.toJson<String>(studyId),
      'formId': serializer.toJson<String>(formId),
      'formVersion': serializer.toJson<String>(formVersion),
      'answers': serializer.toJson<String>(answers),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deviceId': serializer.toJson<String>(deviceId),
      'appVersion': serializer.toJson<String>(appVersion),
      'isTest': serializer.toJson<bool>(isTest),
    };
  }

  ClassificationRow copyWith({
    String? studyId,
    String? formId,
    String? formVersion,
    String? answers,
    DateTime? createdAt,
    String? createdBy,
    DateTime? updatedAt,
    String? updatedBy,
    String? deviceId,
    String? appVersion,
    bool? isTest,
  }) => ClassificationRow(
    studyId: studyId ?? this.studyId,
    formId: formId ?? this.formId,
    formVersion: formVersion ?? this.formVersion,
    answers: answers ?? this.answers,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy ?? this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deviceId: deviceId ?? this.deviceId,
    appVersion: appVersion ?? this.appVersion,
    isTest: isTest ?? this.isTest,
  );
  ClassificationRow copyWithCompanion(FinalClassificationsCompanion data) {
    return ClassificationRow(
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      formId: data.formId.present ? data.formId.value : this.formId,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      answers: data.answers.present ? data.answers.value : this.answers,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClassificationRow(')
          ..write('studyId: $studyId, ')
          ..write('formId: $formId, ')
          ..write('formVersion: $formVersion, ')
          ..write('answers: $answers, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    studyId,
    formId,
    formVersion,
    answers,
    createdAt,
    createdBy,
    updatedAt,
    updatedBy,
    deviceId,
    appVersion,
    isTest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClassificationRow &&
          other.studyId == this.studyId &&
          other.formId == this.formId &&
          other.formVersion == this.formVersion &&
          other.answers == this.answers &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deviceId == this.deviceId &&
          other.appVersion == this.appVersion &&
          other.isTest == this.isTest);
}

class FinalClassificationsCompanion extends UpdateCompanion<ClassificationRow> {
  final Value<String> studyId;
  final Value<String> formId;
  final Value<String> formVersion;
  final Value<String> answers;
  final Value<DateTime> createdAt;
  final Value<String> createdBy;
  final Value<DateTime> updatedAt;
  final Value<String> updatedBy;
  final Value<String> deviceId;
  final Value<String> appVersion;
  final Value<bool> isTest;
  final Value<int> rowid;
  const FinalClassificationsCompanion({
    this.studyId = const Value.absent(),
    this.formId = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.answers = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.isTest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinalClassificationsCompanion.insert({
    required String studyId,
    required String formId,
    required String formVersion,
    required String answers,
    required DateTime createdAt,
    required String createdBy,
    required DateTime updatedAt,
    required String updatedBy,
    required String deviceId,
    required String appVersion,
    required bool isTest,
    this.rowid = const Value.absent(),
  }) : studyId = Value(studyId),
       formId = Value(formId),
       formVersion = Value(formVersion),
       answers = Value(answers),
       createdAt = Value(createdAt),
       createdBy = Value(createdBy),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       deviceId = Value(deviceId),
       appVersion = Value(appVersion),
       isTest = Value(isTest);
  static Insertable<ClassificationRow> custom({
    Expression<String>? studyId,
    Expression<String>? formId,
    Expression<String>? formVersion,
    Expression<String>? answers,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<String>? updatedBy,
    Expression<String>? deviceId,
    Expression<String>? appVersion,
    Expression<bool>? isTest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (studyId != null) 'study_id': studyId,
      if (formId != null) 'form_id': formId,
      if (formVersion != null) 'form_version': formVersion,
      if (answers != null) 'answers': answers,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deviceId != null) 'device_id': deviceId,
      if (appVersion != null) 'app_version': appVersion,
      if (isTest != null) 'is_test': isTest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinalClassificationsCompanion copyWith({
    Value<String>? studyId,
    Value<String>? formId,
    Value<String>? formVersion,
    Value<String>? answers,
    Value<DateTime>? createdAt,
    Value<String>? createdBy,
    Value<DateTime>? updatedAt,
    Value<String>? updatedBy,
    Value<String>? deviceId,
    Value<String>? appVersion,
    Value<bool>? isTest,
    Value<int>? rowid,
  }) {
    return FinalClassificationsCompanion(
      studyId: studyId ?? this.studyId,
      formId: formId ?? this.formId,
      formVersion: formVersion ?? this.formVersion,
      answers: answers ?? this.answers,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deviceId: deviceId ?? this.deviceId,
      appVersion: appVersion ?? this.appVersion,
      isTest: isTest ?? this.isTest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (formId.present) {
      map['form_id'] = Variable<String>(formId.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (answers.present) {
      map['answers'] = Variable<String>(answers.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinalClassificationsCompanion(')
          ..write('studyId: $studyId, ')
          ..write('formId: $formId, ')
          ..write('formVersion: $formVersion, ')
          ..write('answers: $answers, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExportsTable extends Exports with TableInfo<$ExportsTable, ExportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  static const VerificationMeta _participantCountMeta = const VerificationMeta(
    'participantCount',
  );
  @override
  late final GeneratedColumn<int> participantCount = GeneratedColumn<int>(
    'participant_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _includesXrayMeta = const VerificationMeta(
    'includesXray',
  );
  @override
  late final GeneratedColumn<bool> includesXray = GeneratedColumn<bool>(
    'includes_xray',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("includes_xray" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemsMeta = const VerificationMeta(
    'problems',
  );
  @override
  late final GeneratedColumn<String> problems = GeneratedColumn<String>(
    'problems',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fileName,
    createdAt,
    createdBy,
    deviceId,
    appVersion,
    isTest,
    participantCount,
    includesXray,
    sizeBytes,
    sha256,
    problems,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exports';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    if (data.containsKey('participant_count')) {
      context.handle(
        _participantCountMeta,
        participantCount.isAcceptableOrUnknown(
          data['participant_count']!,
          _participantCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_participantCountMeta);
    }
    if (data.containsKey('includes_xray')) {
      context.handle(
        _includesXrayMeta,
        includesXray.isAcceptableOrUnknown(
          data['includes_xray']!,
          _includesXrayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_includesXrayMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('problems')) {
      context.handle(
        _problemsMeta,
        problems.isAcceptableOrUnknown(data['problems']!, _problemsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExportRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
      participantCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}participant_count'],
      )!,
      includesXray: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}includes_xray'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      problems: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}problems'],
      ),
    );
  }

  @override
  $ExportsTable createAlias(String alias) {
    return $ExportsTable(attachedDatabase, alias);
  }
}

class ExportRow extends DataClass implements Insertable<ExportRow> {
  final String id;
  final String fileName;
  final DateTime createdAt;
  final String createdBy;
  final String deviceId;
  final String appVersion;
  final bool isTest;
  final int participantCount;
  final bool includesXray;
  final int sizeBytes;
  final String sha256;

  /// Problems found while exporting (JSON list), e.g. a file whose checksum no longer matches.
  final String? problems;
  const ExportRow({
    required this.id,
    required this.fileName,
    required this.createdAt,
    required this.createdBy,
    required this.deviceId,
    required this.appVersion,
    required this.isTest,
    required this.participantCount,
    required this.includesXray,
    required this.sizeBytes,
    required this.sha256,
    this.problems,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_name'] = Variable<String>(fileName);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['created_by'] = Variable<String>(createdBy);
    map['device_id'] = Variable<String>(deviceId);
    map['app_version'] = Variable<String>(appVersion);
    map['is_test'] = Variable<bool>(isTest);
    map['participant_count'] = Variable<int>(participantCount);
    map['includes_xray'] = Variable<bool>(includesXray);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['sha256'] = Variable<String>(sha256);
    if (!nullToAbsent || problems != null) {
      map['problems'] = Variable<String>(problems);
    }
    return map;
  }

  ExportsCompanion toCompanion(bool nullToAbsent) {
    return ExportsCompanion(
      id: Value(id),
      fileName: Value(fileName),
      createdAt: Value(createdAt),
      createdBy: Value(createdBy),
      deviceId: Value(deviceId),
      appVersion: Value(appVersion),
      isTest: Value(isTest),
      participantCount: Value(participantCount),
      includesXray: Value(includesXray),
      sizeBytes: Value(sizeBytes),
      sha256: Value(sha256),
      problems: problems == null && nullToAbsent
          ? const Value.absent()
          : Value(problems),
    );
  }

  factory ExportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExportRow(
      id: serializer.fromJson<String>(json['id']),
      fileName: serializer.fromJson<String>(json['fileName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      isTest: serializer.fromJson<bool>(json['isTest']),
      participantCount: serializer.fromJson<int>(json['participantCount']),
      includesXray: serializer.fromJson<bool>(json['includesXray']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      problems: serializer.fromJson<String?>(json['problems']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fileName': serializer.toJson<String>(fileName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String>(createdBy),
      'deviceId': serializer.toJson<String>(deviceId),
      'appVersion': serializer.toJson<String>(appVersion),
      'isTest': serializer.toJson<bool>(isTest),
      'participantCount': serializer.toJson<int>(participantCount),
      'includesXray': serializer.toJson<bool>(includesXray),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'sha256': serializer.toJson<String>(sha256),
      'problems': serializer.toJson<String?>(problems),
    };
  }

  ExportRow copyWith({
    String? id,
    String? fileName,
    DateTime? createdAt,
    String? createdBy,
    String? deviceId,
    String? appVersion,
    bool? isTest,
    int? participantCount,
    bool? includesXray,
    int? sizeBytes,
    String? sha256,
    Value<String?> problems = const Value.absent(),
  }) => ExportRow(
    id: id ?? this.id,
    fileName: fileName ?? this.fileName,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy ?? this.createdBy,
    deviceId: deviceId ?? this.deviceId,
    appVersion: appVersion ?? this.appVersion,
    isTest: isTest ?? this.isTest,
    participantCount: participantCount ?? this.participantCount,
    includesXray: includesXray ?? this.includesXray,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    sha256: sha256 ?? this.sha256,
    problems: problems.present ? problems.value : this.problems,
  );
  ExportRow copyWithCompanion(ExportsCompanion data) {
    return ExportRow(
      id: data.id.present ? data.id.value : this.id,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
      participantCount: data.participantCount.present
          ? data.participantCount.value
          : this.participantCount,
      includesXray: data.includesXray.present
          ? data.includesXray.value
          : this.includesXray,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      problems: data.problems.present ? data.problems.value : this.problems,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExportRow(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('participantCount: $participantCount, ')
          ..write('includesXray: $includesXray, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('problems: $problems')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fileName,
    createdAt,
    createdBy,
    deviceId,
    appVersion,
    isTest,
    participantCount,
    includesXray,
    sizeBytes,
    sha256,
    problems,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExportRow &&
          other.id == this.id &&
          other.fileName == this.fileName &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.deviceId == this.deviceId &&
          other.appVersion == this.appVersion &&
          other.isTest == this.isTest &&
          other.participantCount == this.participantCount &&
          other.includesXray == this.includesXray &&
          other.sizeBytes == this.sizeBytes &&
          other.sha256 == this.sha256 &&
          other.problems == this.problems);
}

class ExportsCompanion extends UpdateCompanion<ExportRow> {
  final Value<String> id;
  final Value<String> fileName;
  final Value<DateTime> createdAt;
  final Value<String> createdBy;
  final Value<String> deviceId;
  final Value<String> appVersion;
  final Value<bool> isTest;
  final Value<int> participantCount;
  final Value<bool> includesXray;
  final Value<int> sizeBytes;
  final Value<String> sha256;
  final Value<String?> problems;
  final Value<int> rowid;
  const ExportsCompanion({
    this.id = const Value.absent(),
    this.fileName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.isTest = const Value.absent(),
    this.participantCount = const Value.absent(),
    this.includesXray = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.problems = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExportsCompanion.insert({
    required String id,
    required String fileName,
    required DateTime createdAt,
    required String createdBy,
    required String deviceId,
    required String appVersion,
    required bool isTest,
    required int participantCount,
    required bool includesXray,
    required int sizeBytes,
    required String sha256,
    this.problems = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fileName = Value(fileName),
       createdAt = Value(createdAt),
       createdBy = Value(createdBy),
       deviceId = Value(deviceId),
       appVersion = Value(appVersion),
       isTest = Value(isTest),
       participantCount = Value(participantCount),
       includesXray = Value(includesXray),
       sizeBytes = Value(sizeBytes),
       sha256 = Value(sha256);
  static Insertable<ExportRow> custom({
    Expression<String>? id,
    Expression<String>? fileName,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<String>? deviceId,
    Expression<String>? appVersion,
    Expression<bool>? isTest,
    Expression<int>? participantCount,
    Expression<bool>? includesXray,
    Expression<int>? sizeBytes,
    Expression<String>? sha256,
    Expression<String>? problems,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileName != null) 'file_name': fileName,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (deviceId != null) 'device_id': deviceId,
      if (appVersion != null) 'app_version': appVersion,
      if (isTest != null) 'is_test': isTest,
      if (participantCount != null) 'participant_count': participantCount,
      if (includesXray != null) 'includes_xray': includesXray,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (sha256 != null) 'sha256': sha256,
      if (problems != null) 'problems': problems,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExportsCompanion copyWith({
    Value<String>? id,
    Value<String>? fileName,
    Value<DateTime>? createdAt,
    Value<String>? createdBy,
    Value<String>? deviceId,
    Value<String>? appVersion,
    Value<bool>? isTest,
    Value<int>? participantCount,
    Value<bool>? includesXray,
    Value<int>? sizeBytes,
    Value<String>? sha256,
    Value<String?>? problems,
    Value<int>? rowid,
  }) {
    return ExportsCompanion(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      deviceId: deviceId ?? this.deviceId,
      appVersion: appVersion ?? this.appVersion,
      isTest: isTest ?? this.isTest,
      participantCount: participantCount ?? this.participantCount,
      includesXray: includesXray ?? this.includesXray,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      sha256: sha256 ?? this.sha256,
      problems: problems ?? this.problems,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (participantCount.present) {
      map['participant_count'] = Variable<int>(participantCount.value);
    }
    if (includesXray.present) {
      map['includes_xray'] = Variable<bool>(includesXray.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (problems.present) {
      map['problems'] = Variable<String>(problems.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExportsCompanion(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('isTest: $isTest, ')
          ..write('participantCount: $participantCount, ')
          ..write('includesXray: $includesXray, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('sha256: $sha256, ')
          ..write('problems: $problems, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkersTable extends Workers with TableInfo<$WorkersTable, WorkerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinSaltMeta = const VerificationMeta(
    'pinSalt',
  );
  @override
  late final GeneratedColumn<String> pinSalt = GeneratedColumn<String>(
    'pin_salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinIterationsMeta = const VerificationMeta(
    'pinIterations',
  );
  @override
  late final GeneratedColumn<int> pinIterations = GeneratedColumn<int>(
    'pin_iterations',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deactivatedAtMeta = const VerificationMeta(
    'deactivatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deactivatedAt =
      GeneratedColumn<DateTime>(
        'deactivated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _deactivatedByMeta = const VerificationMeta(
    'deactivatedBy',
  );
  @override
  late final GeneratedColumn<String> deactivatedBy = GeneratedColumn<String>(
    'deactivated_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _failedAttemptsMeta = const VerificationMeta(
    'failedAttempts',
  );
  @override
  late final GeneratedColumn<int> failedAttempts = GeneratedColumn<int>(
    'failed_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockedUntilMeta = const VerificationMeta(
    'lockedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> lockedUntil = GeneratedColumn<DateTime>(
    'locked_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    role,
    pinHash,
    pinSalt,
    pinIterations,
    active,
    createdAt,
    createdBy,
    deactivatedAt,
    deactivatedBy,
    failedAttempts,
    lockedUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workers';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('pin_salt')) {
      context.handle(
        _pinSaltMeta,
        pinSalt.isAcceptableOrUnknown(data['pin_salt']!, _pinSaltMeta),
      );
    } else if (isInserting) {
      context.missing(_pinSaltMeta);
    }
    if (data.containsKey('pin_iterations')) {
      context.handle(
        _pinIterationsMeta,
        pinIterations.isAcceptableOrUnknown(
          data['pin_iterations']!,
          _pinIterationsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pinIterationsMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('deactivated_at')) {
      context.handle(
        _deactivatedAtMeta,
        deactivatedAt.isAcceptableOrUnknown(
          data['deactivated_at']!,
          _deactivatedAtMeta,
        ),
      );
    }
    if (data.containsKey('deactivated_by')) {
      context.handle(
        _deactivatedByMeta,
        deactivatedBy.isAcceptableOrUnknown(
          data['deactivated_by']!,
          _deactivatedByMeta,
        ),
      );
    }
    if (data.containsKey('failed_attempts')) {
      context.handle(
        _failedAttemptsMeta,
        failedAttempts.isAcceptableOrUnknown(
          data['failed_attempts']!,
          _failedAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('locked_until')) {
      context.handle(
        _lockedUntilMeta,
        lockedUntil.isAcceptableOrUnknown(
          data['locked_until']!,
          _lockedUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      pinSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_salt'],
      )!,
      pinIterations: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pin_iterations'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      deactivatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deactivated_at'],
      ),
      deactivatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deactivated_by'],
      ),
      failedAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_attempts'],
      )!,
      lockedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}locked_until'],
      ),
    );
  }

  @override
  $WorkersTable createAlias(String alias) {
    return $WorkersTable(attachedDatabase, alias);
  }
}

class WorkerRow extends DataClass implements Insertable<WorkerRow> {
  /// Shown on records, e.g. `W-01`.
  final String id;
  final String displayName;

  /// One of [WorkerRoles] (lib/core/auth/roles.dart).
  final String role;

  /// PBKDF2-HMAC-SHA256 of the PIN; the PIN itself is never stored.
  final String pinHash;
  final String pinSalt;
  final int pinIterations;
  final bool active;
  final DateTime createdAt;
  final String createdBy;
  final DateTime? deactivatedAt;
  final String? deactivatedBy;

  /// Wrong PINs in a row; reset by a correct one.
  final int failedAttempts;
  final DateTime? lockedUntil;
  const WorkerRow({
    required this.id,
    required this.displayName,
    required this.role,
    required this.pinHash,
    required this.pinSalt,
    required this.pinIterations,
    required this.active,
    required this.createdAt,
    required this.createdBy,
    this.deactivatedAt,
    this.deactivatedBy,
    required this.failedAttempts,
    this.lockedUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['role'] = Variable<String>(role);
    map['pin_hash'] = Variable<String>(pinHash);
    map['pin_salt'] = Variable<String>(pinSalt);
    map['pin_iterations'] = Variable<int>(pinIterations);
    map['active'] = Variable<bool>(active);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['created_by'] = Variable<String>(createdBy);
    if (!nullToAbsent || deactivatedAt != null) {
      map['deactivated_at'] = Variable<DateTime>(deactivatedAt);
    }
    if (!nullToAbsent || deactivatedBy != null) {
      map['deactivated_by'] = Variable<String>(deactivatedBy);
    }
    map['failed_attempts'] = Variable<int>(failedAttempts);
    if (!nullToAbsent || lockedUntil != null) {
      map['locked_until'] = Variable<DateTime>(lockedUntil);
    }
    return map;
  }

  WorkersCompanion toCompanion(bool nullToAbsent) {
    return WorkersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      role: Value(role),
      pinHash: Value(pinHash),
      pinSalt: Value(pinSalt),
      pinIterations: Value(pinIterations),
      active: Value(active),
      createdAt: Value(createdAt),
      createdBy: Value(createdBy),
      deactivatedAt: deactivatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deactivatedAt),
      deactivatedBy: deactivatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(deactivatedBy),
      failedAttempts: Value(failedAttempts),
      lockedUntil: lockedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedUntil),
    );
  }

  factory WorkerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkerRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      role: serializer.fromJson<String>(json['role']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      pinSalt: serializer.fromJson<String>(json['pinSalt']),
      pinIterations: serializer.fromJson<int>(json['pinIterations']),
      active: serializer.fromJson<bool>(json['active']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      deactivatedAt: serializer.fromJson<DateTime?>(json['deactivatedAt']),
      deactivatedBy: serializer.fromJson<String?>(json['deactivatedBy']),
      failedAttempts: serializer.fromJson<int>(json['failedAttempts']),
      lockedUntil: serializer.fromJson<DateTime?>(json['lockedUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'role': serializer.toJson<String>(role),
      'pinHash': serializer.toJson<String>(pinHash),
      'pinSalt': serializer.toJson<String>(pinSalt),
      'pinIterations': serializer.toJson<int>(pinIterations),
      'active': serializer.toJson<bool>(active),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdBy': serializer.toJson<String>(createdBy),
      'deactivatedAt': serializer.toJson<DateTime?>(deactivatedAt),
      'deactivatedBy': serializer.toJson<String?>(deactivatedBy),
      'failedAttempts': serializer.toJson<int>(failedAttempts),
      'lockedUntil': serializer.toJson<DateTime?>(lockedUntil),
    };
  }

  WorkerRow copyWith({
    String? id,
    String? displayName,
    String? role,
    String? pinHash,
    String? pinSalt,
    int? pinIterations,
    bool? active,
    DateTime? createdAt,
    String? createdBy,
    Value<DateTime?> deactivatedAt = const Value.absent(),
    Value<String?> deactivatedBy = const Value.absent(),
    int? failedAttempts,
    Value<DateTime?> lockedUntil = const Value.absent(),
  }) => WorkerRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    role: role ?? this.role,
    pinHash: pinHash ?? this.pinHash,
    pinSalt: pinSalt ?? this.pinSalt,
    pinIterations: pinIterations ?? this.pinIterations,
    active: active ?? this.active,
    createdAt: createdAt ?? this.createdAt,
    createdBy: createdBy ?? this.createdBy,
    deactivatedAt: deactivatedAt.present
        ? deactivatedAt.value
        : this.deactivatedAt,
    deactivatedBy: deactivatedBy.present
        ? deactivatedBy.value
        : this.deactivatedBy,
    failedAttempts: failedAttempts ?? this.failedAttempts,
    lockedUntil: lockedUntil.present ? lockedUntil.value : this.lockedUntil,
  );
  WorkerRow copyWithCompanion(WorkersCompanion data) {
    return WorkerRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      role: data.role.present ? data.role.value : this.role,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      pinIterations: data.pinIterations.present
          ? data.pinIterations.value
          : this.pinIterations,
      active: data.active.present ? data.active.value : this.active,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      deactivatedAt: data.deactivatedAt.present
          ? data.deactivatedAt.value
          : this.deactivatedAt,
      deactivatedBy: data.deactivatedBy.present
          ? data.deactivatedBy.value
          : this.deactivatedBy,
      failedAttempts: data.failedAttempts.present
          ? data.failedAttempts.value
          : this.failedAttempts,
      lockedUntil: data.lockedUntil.present
          ? data.lockedUntil.value
          : this.lockedUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkerRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('pinIterations: $pinIterations, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('deactivatedAt: $deactivatedAt, ')
          ..write('deactivatedBy: $deactivatedBy, ')
          ..write('failedAttempts: $failedAttempts, ')
          ..write('lockedUntil: $lockedUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    role,
    pinHash,
    pinSalt,
    pinIterations,
    active,
    createdAt,
    createdBy,
    deactivatedAt,
    deactivatedBy,
    failedAttempts,
    lockedUntil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkerRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.role == this.role &&
          other.pinHash == this.pinHash &&
          other.pinSalt == this.pinSalt &&
          other.pinIterations == this.pinIterations &&
          other.active == this.active &&
          other.createdAt == this.createdAt &&
          other.createdBy == this.createdBy &&
          other.deactivatedAt == this.deactivatedAt &&
          other.deactivatedBy == this.deactivatedBy &&
          other.failedAttempts == this.failedAttempts &&
          other.lockedUntil == this.lockedUntil);
}

class WorkersCompanion extends UpdateCompanion<WorkerRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> role;
  final Value<String> pinHash;
  final Value<String> pinSalt;
  final Value<int> pinIterations;
  final Value<bool> active;
  final Value<DateTime> createdAt;
  final Value<String> createdBy;
  final Value<DateTime?> deactivatedAt;
  final Value<String?> deactivatedBy;
  final Value<int> failedAttempts;
  final Value<DateTime?> lockedUntil;
  final Value<int> rowid;
  const WorkersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.role = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.pinIterations = const Value.absent(),
    this.active = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.deactivatedAt = const Value.absent(),
    this.deactivatedBy = const Value.absent(),
    this.failedAttempts = const Value.absent(),
    this.lockedUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkersCompanion.insert({
    required String id,
    required String displayName,
    required String role,
    required String pinHash,
    required String pinSalt,
    required int pinIterations,
    this.active = const Value.absent(),
    required DateTime createdAt,
    required String createdBy,
    this.deactivatedAt = const Value.absent(),
    this.deactivatedBy = const Value.absent(),
    this.failedAttempts = const Value.absent(),
    this.lockedUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       role = Value(role),
       pinHash = Value(pinHash),
       pinSalt = Value(pinSalt),
       pinIterations = Value(pinIterations),
       createdAt = Value(createdAt),
       createdBy = Value(createdBy);
  static Insertable<WorkerRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? role,
    Expression<String>? pinHash,
    Expression<String>? pinSalt,
    Expression<int>? pinIterations,
    Expression<bool>? active,
    Expression<DateTime>? createdAt,
    Expression<String>? createdBy,
    Expression<DateTime>? deactivatedAt,
    Expression<String>? deactivatedBy,
    Expression<int>? failedAttempts,
    Expression<DateTime>? lockedUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (role != null) 'role': role,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (pinIterations != null) 'pin_iterations': pinIterations,
      if (active != null) 'active': active,
      if (createdAt != null) 'created_at': createdAt,
      if (createdBy != null) 'created_by': createdBy,
      if (deactivatedAt != null) 'deactivated_at': deactivatedAt,
      if (deactivatedBy != null) 'deactivated_by': deactivatedBy,
      if (failedAttempts != null) 'failed_attempts': failedAttempts,
      if (lockedUntil != null) 'locked_until': lockedUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? role,
    Value<String>? pinHash,
    Value<String>? pinSalt,
    Value<int>? pinIterations,
    Value<bool>? active,
    Value<DateTime>? createdAt,
    Value<String>? createdBy,
    Value<DateTime?>? deactivatedAt,
    Value<String?>? deactivatedBy,
    Value<int>? failedAttempts,
    Value<DateTime?>? lockedUntil,
    Value<int>? rowid,
  }) {
    return WorkersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      pinIterations: pinIterations ?? this.pinIterations,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      createdBy: createdBy ?? this.createdBy,
      deactivatedAt: deactivatedAt ?? this.deactivatedAt,
      deactivatedBy: deactivatedBy ?? this.deactivatedBy,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: lockedUntil ?? this.lockedUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (pinIterations.present) {
      map['pin_iterations'] = Variable<int>(pinIterations.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (deactivatedAt.present) {
      map['deactivated_at'] = Variable<DateTime>(deactivatedAt.value);
    }
    if (deactivatedBy.present) {
      map['deactivated_by'] = Variable<String>(deactivatedBy.value);
    }
    if (failedAttempts.present) {
      map['failed_attempts'] = Variable<int>(failedAttempts.value);
    }
    if (lockedUntil.present) {
      map['locked_until'] = Variable<DateTime>(lockedUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('role: $role, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('pinIterations: $pinIterations, ')
          ..write('active: $active, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('deactivatedAt: $deactivatedAt, ')
          ..write('deactivatedBy: $deactivatedBy, ')
          ..write('failedAttempts: $failedAttempts, ')
          ..write('lockedUntil: $lockedUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CloudFilesTable extends CloudFiles
    with TableInfo<$CloudFilesTable, CloudFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CloudFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rootMeta = const VerificationMeta('root');
  @override
  late final GeneratedColumn<String> root = GeneratedColumn<String>(
    'root',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    root,
    path,
    sha256,
    sizeBytes,
    remoteId,
    uploadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cloud_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<CloudFileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('root')) {
      context.handle(
        _rootMeta,
        root.isAcceptableOrUnknown(data['root']!, _rootMeta),
      );
    } else if (isInserting) {
      context.missing(_rootMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('uploaded_at')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploaded_at']!, _uploadedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_uploadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {root, path};
  @override
  CloudFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CloudFileRow(
      root: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploaded_at'],
      )!,
    );
  }

  @override
  $CloudFilesTable createAlias(String alias) {
    return $CloudFilesTable(attachedDatabase, alias);
  }
}

class CloudFileRow extends DataClass implements Insertable<CloudFileRow> {
  /// The dataset folder on the cloud, e.g. `AI4TB/HUB/PH01/study`.
  final String root;

  /// Path inside that folder, e.g. `participants/HUB-0001/visit.json`.
  final String path;
  final String sha256;
  final int sizeBytes;
  final String remoteId;
  final DateTime uploadedAt;
  const CloudFileRow({
    required this.root,
    required this.path,
    required this.sha256,
    required this.sizeBytes,
    required this.remoteId,
    required this.uploadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['root'] = Variable<String>(root);
    map['path'] = Variable<String>(path);
    map['sha256'] = Variable<String>(sha256);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['remote_id'] = Variable<String>(remoteId);
    map['uploaded_at'] = Variable<DateTime>(uploadedAt);
    return map;
  }

  CloudFilesCompanion toCompanion(bool nullToAbsent) {
    return CloudFilesCompanion(
      root: Value(root),
      path: Value(path),
      sha256: Value(sha256),
      sizeBytes: Value(sizeBytes),
      remoteId: Value(remoteId),
      uploadedAt: Value(uploadedAt),
    );
  }

  factory CloudFileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CloudFileRow(
      root: serializer.fromJson<String>(json['root']),
      path: serializer.fromJson<String>(json['path']),
      sha256: serializer.fromJson<String>(json['sha256']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      remoteId: serializer.fromJson<String>(json['remoteId']),
      uploadedAt: serializer.fromJson<DateTime>(json['uploadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'root': serializer.toJson<String>(root),
      'path': serializer.toJson<String>(path),
      'sha256': serializer.toJson<String>(sha256),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'remoteId': serializer.toJson<String>(remoteId),
      'uploadedAt': serializer.toJson<DateTime>(uploadedAt),
    };
  }

  CloudFileRow copyWith({
    String? root,
    String? path,
    String? sha256,
    int? sizeBytes,
    String? remoteId,
    DateTime? uploadedAt,
  }) => CloudFileRow(
    root: root ?? this.root,
    path: path ?? this.path,
    sha256: sha256 ?? this.sha256,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    remoteId: remoteId ?? this.remoteId,
    uploadedAt: uploadedAt ?? this.uploadedAt,
  );
  CloudFileRow copyWithCompanion(CloudFilesCompanion data) {
    return CloudFileRow(
      root: data.root.present ? data.root.value : this.root,
      path: data.path.present ? data.path.value : this.path,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CloudFileRow(')
          ..write('root: $root, ')
          ..write('path: $path, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('remoteId: $remoteId, ')
          ..write('uploadedAt: $uploadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(root, path, sha256, sizeBytes, remoteId, uploadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CloudFileRow &&
          other.root == this.root &&
          other.path == this.path &&
          other.sha256 == this.sha256 &&
          other.sizeBytes == this.sizeBytes &&
          other.remoteId == this.remoteId &&
          other.uploadedAt == this.uploadedAt);
}

class CloudFilesCompanion extends UpdateCompanion<CloudFileRow> {
  final Value<String> root;
  final Value<String> path;
  final Value<String> sha256;
  final Value<int> sizeBytes;
  final Value<String> remoteId;
  final Value<DateTime> uploadedAt;
  final Value<int> rowid;
  const CloudFilesCompanion({
    this.root = const Value.absent(),
    this.path = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CloudFilesCompanion.insert({
    required String root,
    required String path,
    required String sha256,
    required int sizeBytes,
    required String remoteId,
    required DateTime uploadedAt,
    this.rowid = const Value.absent(),
  }) : root = Value(root),
       path = Value(path),
       sha256 = Value(sha256),
       sizeBytes = Value(sizeBytes),
       remoteId = Value(remoteId),
       uploadedAt = Value(uploadedAt);
  static Insertable<CloudFileRow> custom({
    Expression<String>? root,
    Expression<String>? path,
    Expression<String>? sha256,
    Expression<int>? sizeBytes,
    Expression<String>? remoteId,
    Expression<DateTime>? uploadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (root != null) 'root': root,
      if (path != null) 'path': path,
      if (sha256 != null) 'sha256': sha256,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (remoteId != null) 'remote_id': remoteId,
      if (uploadedAt != null) 'uploaded_at': uploadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CloudFilesCompanion copyWith({
    Value<String>? root,
    Value<String>? path,
    Value<String>? sha256,
    Value<int>? sizeBytes,
    Value<String>? remoteId,
    Value<DateTime>? uploadedAt,
    Value<int>? rowid,
  }) {
    return CloudFilesCompanion(
      root: root ?? this.root,
      path: path ?? this.path,
      sha256: sha256 ?? this.sha256,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      remoteId: remoteId ?? this.remoteId,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (root.present) {
      map['root'] = Variable<String>(root.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (uploadedAt.present) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CloudFilesCompanion(')
          ..write('root: $root, ')
          ..write('path: $path, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('remoteId: $remoteId, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LabTestsAddedTable extends LabTestsAdded
    with TableInfo<$LabTestsAddedTable, AddedTestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LabTestsAddedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studyIdMeta = const VerificationMeta(
    'studyId',
  );
  @override
  late final GeneratedColumn<String> studyId = GeneratedColumn<String>(
    'study_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES participants (study_id)',
    ),
  );
  static const VerificationMeta _testCodeMeta = const VerificationMeta(
    'testCode',
  );
  @override
  late final GeneratedColumn<String> testCode = GeneratedColumn<String>(
    'test_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusReasonMeta = const VerificationMeta(
    'statusReason',
  );
  @override
  late final GeneratedColumn<String> statusReason = GeneratedColumn<String>(
    'status_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusChangedAtMeta = const VerificationMeta(
    'statusChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusChangedAt =
      GeneratedColumn<DateTime>(
        'status_changed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedByMeta = const VerificationMeta(
    'addedBy',
  );
  @override
  late final GeneratedColumn<String> addedBy = GeneratedColumn<String>(
    'added_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta(
    'appVersion',
  );
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formVersionMeta = const VerificationMeta(
    'formVersion',
  );
  @override
  late final GeneratedColumn<String> formVersion = GeneratedColumn<String>(
    'form_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isTestMeta = const VerificationMeta('isTest');
  @override
  late final GeneratedColumn<bool> isTest = GeneratedColumn<bool>(
    'is_test',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_test" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studyId,
    testCode,
    status,
    statusReason,
    statusChangedAt,
    addedAt,
    addedBy,
    deviceId,
    appVersion,
    formVersion,
    isTest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lab_tests_added';
  @override
  VerificationContext validateIntegrity(
    Insertable<AddedTestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('study_id')) {
      context.handle(
        _studyIdMeta,
        studyId.isAcceptableOrUnknown(data['study_id']!, _studyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_studyIdMeta);
    }
    if (data.containsKey('test_code')) {
      context.handle(
        _testCodeMeta,
        testCode.isAcceptableOrUnknown(data['test_code']!, _testCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_testCodeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('status_reason')) {
      context.handle(
        _statusReasonMeta,
        statusReason.isAcceptableOrUnknown(
          data['status_reason']!,
          _statusReasonMeta,
        ),
      );
    }
    if (data.containsKey('status_changed_at')) {
      context.handle(
        _statusChangedAtMeta,
        statusChangedAt.isAcceptableOrUnknown(
          data['status_changed_at']!,
          _statusChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('added_by')) {
      context.handle(
        _addedByMeta,
        addedBy.isAcceptableOrUnknown(data['added_by']!, _addedByMeta),
      );
    } else if (isInserting) {
      context.missing(_addedByMeta);
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(
        _appVersionMeta,
        appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta),
      );
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('form_version')) {
      context.handle(
        _formVersionMeta,
        formVersion.isAcceptableOrUnknown(
          data['form_version']!,
          _formVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_formVersionMeta);
    }
    if (data.containsKey('is_test')) {
      context.handle(
        _isTestMeta,
        isTest.isAcceptableOrUnknown(data['is_test']!, _isTestMeta),
      );
    } else if (isInserting) {
      context.missing(_isTestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AddedTestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AddedTestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      studyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}study_id'],
      )!,
      testCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_code'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      statusReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_reason'],
      ),
      statusChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_changed_at'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      addedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}added_by'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      appVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_version'],
      )!,
      formVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_version'],
      )!,
      isTest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_test'],
      )!,
    );
  }

  @override
  $LabTestsAddedTable createAlias(String alias) {
    return $LabTestsAddedTable(attachedDatabase, alias);
  }
}

class AddedTestRow extends DataClass implements Insertable<AddedTestRow> {
  final String id;
  final String studyId;

  /// A code of the visit's tests question, e.g. `truenat`.
  final String testCode;

  /// `kept` or `rejected`.
  final String status;
  final String? statusReason;
  final DateTime? statusChangedAt;
  final DateTime addedAt;
  final String addedBy;
  final String deviceId;
  final String appVersion;
  final String formVersion;
  final bool isTest;
  const AddedTestRow({
    required this.id,
    required this.studyId,
    required this.testCode,
    required this.status,
    this.statusReason,
    this.statusChangedAt,
    required this.addedAt,
    required this.addedBy,
    required this.deviceId,
    required this.appVersion,
    required this.formVersion,
    required this.isTest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['study_id'] = Variable<String>(studyId);
    map['test_code'] = Variable<String>(testCode);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || statusReason != null) {
      map['status_reason'] = Variable<String>(statusReason);
    }
    if (!nullToAbsent || statusChangedAt != null) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    map['added_by'] = Variable<String>(addedBy);
    map['device_id'] = Variable<String>(deviceId);
    map['app_version'] = Variable<String>(appVersion);
    map['form_version'] = Variable<String>(formVersion);
    map['is_test'] = Variable<bool>(isTest);
    return map;
  }

  LabTestsAddedCompanion toCompanion(bool nullToAbsent) {
    return LabTestsAddedCompanion(
      id: Value(id),
      studyId: Value(studyId),
      testCode: Value(testCode),
      status: Value(status),
      statusReason: statusReason == null && nullToAbsent
          ? const Value.absent()
          : Value(statusReason),
      statusChangedAt: statusChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusChangedAt),
      addedAt: Value(addedAt),
      addedBy: Value(addedBy),
      deviceId: Value(deviceId),
      appVersion: Value(appVersion),
      formVersion: Value(formVersion),
      isTest: Value(isTest),
    );
  }

  factory AddedTestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AddedTestRow(
      id: serializer.fromJson<String>(json['id']),
      studyId: serializer.fromJson<String>(json['studyId']),
      testCode: serializer.fromJson<String>(json['testCode']),
      status: serializer.fromJson<String>(json['status']),
      statusReason: serializer.fromJson<String?>(json['statusReason']),
      statusChangedAt: serializer.fromJson<DateTime?>(json['statusChangedAt']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      addedBy: serializer.fromJson<String>(json['addedBy']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      appVersion: serializer.fromJson<String>(json['appVersion']),
      formVersion: serializer.fromJson<String>(json['formVersion']),
      isTest: serializer.fromJson<bool>(json['isTest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'studyId': serializer.toJson<String>(studyId),
      'testCode': serializer.toJson<String>(testCode),
      'status': serializer.toJson<String>(status),
      'statusReason': serializer.toJson<String?>(statusReason),
      'statusChangedAt': serializer.toJson<DateTime?>(statusChangedAt),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'addedBy': serializer.toJson<String>(addedBy),
      'deviceId': serializer.toJson<String>(deviceId),
      'appVersion': serializer.toJson<String>(appVersion),
      'formVersion': serializer.toJson<String>(formVersion),
      'isTest': serializer.toJson<bool>(isTest),
    };
  }

  AddedTestRow copyWith({
    String? id,
    String? studyId,
    String? testCode,
    String? status,
    Value<String?> statusReason = const Value.absent(),
    Value<DateTime?> statusChangedAt = const Value.absent(),
    DateTime? addedAt,
    String? addedBy,
    String? deviceId,
    String? appVersion,
    String? formVersion,
    bool? isTest,
  }) => AddedTestRow(
    id: id ?? this.id,
    studyId: studyId ?? this.studyId,
    testCode: testCode ?? this.testCode,
    status: status ?? this.status,
    statusReason: statusReason.present ? statusReason.value : this.statusReason,
    statusChangedAt: statusChangedAt.present
        ? statusChangedAt.value
        : this.statusChangedAt,
    addedAt: addedAt ?? this.addedAt,
    addedBy: addedBy ?? this.addedBy,
    deviceId: deviceId ?? this.deviceId,
    appVersion: appVersion ?? this.appVersion,
    formVersion: formVersion ?? this.formVersion,
    isTest: isTest ?? this.isTest,
  );
  AddedTestRow copyWithCompanion(LabTestsAddedCompanion data) {
    return AddedTestRow(
      id: data.id.present ? data.id.value : this.id,
      studyId: data.studyId.present ? data.studyId.value : this.studyId,
      testCode: data.testCode.present ? data.testCode.value : this.testCode,
      status: data.status.present ? data.status.value : this.status,
      statusReason: data.statusReason.present
          ? data.statusReason.value
          : this.statusReason,
      statusChangedAt: data.statusChangedAt.present
          ? data.statusChangedAt.value
          : this.statusChangedAt,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      addedBy: data.addedBy.present ? data.addedBy.value : this.addedBy,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appVersion: data.appVersion.present
          ? data.appVersion.value
          : this.appVersion,
      formVersion: data.formVersion.present
          ? data.formVersion.value
          : this.formVersion,
      isTest: data.isTest.present ? data.isTest.value : this.isTest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AddedTestRow(')
          ..write('id: $id, ')
          ..write('studyId: $studyId, ')
          ..write('testCode: $testCode, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('addedBy: $addedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('formVersion: $formVersion, ')
          ..write('isTest: $isTest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studyId,
    testCode,
    status,
    statusReason,
    statusChangedAt,
    addedAt,
    addedBy,
    deviceId,
    appVersion,
    formVersion,
    isTest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AddedTestRow &&
          other.id == this.id &&
          other.studyId == this.studyId &&
          other.testCode == this.testCode &&
          other.status == this.status &&
          other.statusReason == this.statusReason &&
          other.statusChangedAt == this.statusChangedAt &&
          other.addedAt == this.addedAt &&
          other.addedBy == this.addedBy &&
          other.deviceId == this.deviceId &&
          other.appVersion == this.appVersion &&
          other.formVersion == this.formVersion &&
          other.isTest == this.isTest);
}

class LabTestsAddedCompanion extends UpdateCompanion<AddedTestRow> {
  final Value<String> id;
  final Value<String> studyId;
  final Value<String> testCode;
  final Value<String> status;
  final Value<String?> statusReason;
  final Value<DateTime?> statusChangedAt;
  final Value<DateTime> addedAt;
  final Value<String> addedBy;
  final Value<String> deviceId;
  final Value<String> appVersion;
  final Value<String> formVersion;
  final Value<bool> isTest;
  final Value<int> rowid;
  const LabTestsAddedCompanion({
    this.id = const Value.absent(),
    this.studyId = const Value.absent(),
    this.testCode = const Value.absent(),
    this.status = const Value.absent(),
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.addedBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.formVersion = const Value.absent(),
    this.isTest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LabTestsAddedCompanion.insert({
    required String id,
    required String studyId,
    required String testCode,
    required String status,
    this.statusReason = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    required DateTime addedAt,
    required String addedBy,
    required String deviceId,
    required String appVersion,
    required String formVersion,
    required bool isTest,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       studyId = Value(studyId),
       testCode = Value(testCode),
       status = Value(status),
       addedAt = Value(addedAt),
       addedBy = Value(addedBy),
       deviceId = Value(deviceId),
       appVersion = Value(appVersion),
       formVersion = Value(formVersion),
       isTest = Value(isTest);
  static Insertable<AddedTestRow> custom({
    Expression<String>? id,
    Expression<String>? studyId,
    Expression<String>? testCode,
    Expression<String>? status,
    Expression<String>? statusReason,
    Expression<DateTime>? statusChangedAt,
    Expression<DateTime>? addedAt,
    Expression<String>? addedBy,
    Expression<String>? deviceId,
    Expression<String>? appVersion,
    Expression<String>? formVersion,
    Expression<bool>? isTest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studyId != null) 'study_id': studyId,
      if (testCode != null) 'test_code': testCode,
      if (status != null) 'status': status,
      if (statusReason != null) 'status_reason': statusReason,
      if (statusChangedAt != null) 'status_changed_at': statusChangedAt,
      if (addedAt != null) 'added_at': addedAt,
      if (addedBy != null) 'added_by': addedBy,
      if (deviceId != null) 'device_id': deviceId,
      if (appVersion != null) 'app_version': appVersion,
      if (formVersion != null) 'form_version': formVersion,
      if (isTest != null) 'is_test': isTest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LabTestsAddedCompanion copyWith({
    Value<String>? id,
    Value<String>? studyId,
    Value<String>? testCode,
    Value<String>? status,
    Value<String?>? statusReason,
    Value<DateTime?>? statusChangedAt,
    Value<DateTime>? addedAt,
    Value<String>? addedBy,
    Value<String>? deviceId,
    Value<String>? appVersion,
    Value<String>? formVersion,
    Value<bool>? isTest,
    Value<int>? rowid,
  }) {
    return LabTestsAddedCompanion(
      id: id ?? this.id,
      studyId: studyId ?? this.studyId,
      testCode: testCode ?? this.testCode,
      status: status ?? this.status,
      statusReason: statusReason ?? this.statusReason,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      addedAt: addedAt ?? this.addedAt,
      addedBy: addedBy ?? this.addedBy,
      deviceId: deviceId ?? this.deviceId,
      appVersion: appVersion ?? this.appVersion,
      formVersion: formVersion ?? this.formVersion,
      isTest: isTest ?? this.isTest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (studyId.present) {
      map['study_id'] = Variable<String>(studyId.value);
    }
    if (testCode.present) {
      map['test_code'] = Variable<String>(testCode.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (statusReason.present) {
      map['status_reason'] = Variable<String>(statusReason.value);
    }
    if (statusChangedAt.present) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (addedBy.present) {
      map['added_by'] = Variable<String>(addedBy.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (formVersion.present) {
      map['form_version'] = Variable<String>(formVersion.value);
    }
    if (isTest.present) {
      map['is_test'] = Variable<bool>(isTest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LabTestsAddedCompanion(')
          ..write('id: $id, ')
          ..write('studyId: $studyId, ')
          ..write('testCode: $testCode, ')
          ..write('status: $status, ')
          ..write('statusReason: $statusReason, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('addedBy: $addedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('appVersion: $appVersion, ')
          ..write('formVersion: $formVersion, ')
          ..write('isTest: $isTest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ParticipantsTable participants = $ParticipantsTable(this);
  late final $IdentifiersTable identifiers = $IdentifiersTable(this);
  late final $VisitsTable visits = $VisitsTable(this);
  late final $ConsentRecordsTable consentRecords = $ConsentRecordsTable(this);
  late final $AnswersTable answers = $AnswersTable(this);
  late final $AudioAttemptsTable audioAttempts = $AudioAttemptsTable(this);
  late final $XrayFilesTable xrayFiles = $XrayFilesTable(this);
  late final $AuditLogTable auditLog = $AuditLogTable(this);
  late final $LabResultsTable labResults = $LabResultsTable(this);
  late final $FinalClassificationsTable finalClassifications =
      $FinalClassificationsTable(this);
  late final $ExportsTable exports = $ExportsTable(this);
  late final $WorkersTable workers = $WorkersTable(this);
  late final $CloudFilesTable cloudFiles = $CloudFilesTable(this);
  late final $LabTestsAddedTable labTestsAdded = $LabTestsAddedTable(this);
  late final Index participantsDatasetId = Index(
    'participants_dataset_id',
    'CREATE UNIQUE INDEX participants_dataset_id ON participants (dataset_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    participants,
    identifiers,
    visits,
    consentRecords,
    answers,
    audioAttempts,
    xrayFiles,
    auditLog,
    labResults,
    finalClassifications,
    exports,
    workers,
    cloudFiles,
    labTestsAdded,
    participantsDatasetId,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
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

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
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

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingRow,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingRow>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingRow,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (SettingRow, BaseReferences<_$AppDatabase, $SettingsTable, SettingRow>),
      SettingRow,
      PrefetchHooks Function()
    >;
typedef $$ParticipantsTableCreateCompanionBuilder =
    ParticipantsCompanion Function({
      required String studyId,
      required String siteCode,
      required int serial,
      Value<String?> datasetId,
      Value<int?> datasetSerial,
      Value<String?> cohort,
      required bool isTest,
      required String createdBy,
      required DateTime createdAt,
      Value<bool> excluded,
      Value<String?> excludedReason,
      Value<DateTime?> excludedAt,
      Value<String?> excludedBy,
      Value<DateTime?> exportedAt,
      Value<int> rowid,
    });
typedef $$ParticipantsTableUpdateCompanionBuilder =
    ParticipantsCompanion Function({
      Value<String> studyId,
      Value<String> siteCode,
      Value<int> serial,
      Value<String?> datasetId,
      Value<int?> datasetSerial,
      Value<String?> cohort,
      Value<bool> isTest,
      Value<String> createdBy,
      Value<DateTime> createdAt,
      Value<bool> excluded,
      Value<String?> excludedReason,
      Value<DateTime?> excludedAt,
      Value<String?> excludedBy,
      Value<DateTime?> exportedAt,
      Value<int> rowid,
    });

final class $$ParticipantsTableReferences
    extends BaseReferences<_$AppDatabase, $ParticipantsTable, ParticipantRow> {
  $$ParticipantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$IdentifiersTable, List<IdentifierRow>>
  _identifiersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.identifiers,
    aliasName: 'participants__study_id__identifiers__study_id',
  );

  $$IdentifiersTableProcessedTableManager get identifiersRefs {
    final manager = $$IdentifiersTableTableManager($_db, $_db.identifiers)
        .filter(
          (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_identifiersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VisitsTable, List<VisitRow>> _visitsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.visits,
    aliasName: 'participants__study_id__visits__study_id',
  );

  $$VisitsTableProcessedTableManager get visitsRefs {
    final manager = $$VisitsTableTableManager($_db, $_db.visits).filter(
      (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_visitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AudioAttemptsTable, List<AudioAttemptRow>>
  _audioAttemptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.audioAttempts,
    aliasName: 'participants__study_id__audio_attempts__study_id',
  );

  $$AudioAttemptsTableProcessedTableManager get audioAttemptsRefs {
    final manager = $$AudioAttemptsTableTableManager($_db, $_db.audioAttempts)
        .filter(
          (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_audioAttemptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$XrayFilesTable, List<XrayFileRow>>
  _xrayFilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.xrayFiles,
    aliasName: 'participants__study_id__xray_files__study_id',
  );

  $$XrayFilesTableProcessedTableManager get xrayFilesRefs {
    final manager = $$XrayFilesTableTableManager($_db, $_db.xrayFiles).filter(
      (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_xrayFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LabResultsTable, List<LabResultRow>>
  _labResultsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.labResults,
    aliasName: 'participants__study_id__lab_results__study_id',
  );

  $$LabResultsTableProcessedTableManager get labResultsRefs {
    final manager = $$LabResultsTableTableManager($_db, $_db.labResults).filter(
      (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
    );

    final cache = $_typedResult.readTableOrNull(_labResultsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $FinalClassificationsTable,
    List<ClassificationRow>
  >
  _finalClassificationsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.finalClassifications,
        aliasName: 'participants__study_id__final_classification__study_id',
      );

  $$FinalClassificationsTableProcessedTableManager
  get finalClassificationsRefs {
    final manager =
        $$FinalClassificationsTableTableManager(
          $_db,
          $_db.finalClassifications,
        ).filter(
          (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _finalClassificationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LabTestsAddedTable, List<AddedTestRow>>
  _labTestsAddedRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.labTestsAdded,
    aliasName: 'participants__study_id__lab_tests_added__study_id',
  );

  $$LabTestsAddedTableProcessedTableManager get labTestsAddedRefs {
    final manager = $$LabTestsAddedTableTableManager($_db, $_db.labTestsAdded)
        .filter(
          (f) => f.studyId.studyId.sqlEquals($_itemColumn<String>('study_id')!),
        );

    final cache = $_typedResult.readTableOrNull(_labTestsAddedRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ParticipantsTableFilterComposer
    extends Composer<_$AppDatabase, $ParticipantsTable> {
  $$ParticipantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get studyId => $composableBuilder(
    column: $table.studyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siteCode => $composableBuilder(
    column: $table.siteCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datasetId => $composableBuilder(
    column: $table.datasetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get datasetSerial => $composableBuilder(
    column: $table.datasetSerial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cohort => $composableBuilder(
    column: $table.cohort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excludedReason => $composableBuilder(
    column: $table.excludedReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excludedAt => $composableBuilder(
    column: $table.excludedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excludedBy => $composableBuilder(
    column: $table.excludedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> identifiersRefs(
    Expression<bool> Function($$IdentifiersTableFilterComposer f) f,
  ) {
    final $$IdentifiersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.identifiers,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IdentifiersTableFilterComposer(
            $db: $db,
            $table: $db.identifiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> visitsRefs(
    Expression<bool> Function($$VisitsTableFilterComposer f) f,
  ) {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> audioAttemptsRefs(
    Expression<bool> Function($$AudioAttemptsTableFilterComposer f) f,
  ) {
    final $$AudioAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.audioAttempts,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.audioAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> xrayFilesRefs(
    Expression<bool> Function($$XrayFilesTableFilterComposer f) f,
  ) {
    final $$XrayFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.xrayFiles,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XrayFilesTableFilterComposer(
            $db: $db,
            $table: $db.xrayFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> labResultsRefs(
    Expression<bool> Function($$LabResultsTableFilterComposer f) f,
  ) {
    final $$LabResultsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.labResults,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LabResultsTableFilterComposer(
            $db: $db,
            $table: $db.labResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> finalClassificationsRefs(
    Expression<bool> Function($$FinalClassificationsTableFilterComposer f) f,
  ) {
    final $$FinalClassificationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.finalClassifications,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinalClassificationsTableFilterComposer(
            $db: $db,
            $table: $db.finalClassifications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> labTestsAddedRefs(
    Expression<bool> Function($$LabTestsAddedTableFilterComposer f) f,
  ) {
    final $$LabTestsAddedTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.labTestsAdded,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LabTestsAddedTableFilterComposer(
            $db: $db,
            $table: $db.labTestsAdded,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParticipantsTableOrderingComposer
    extends Composer<_$AppDatabase, $ParticipantsTable> {
  $$ParticipantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get studyId => $composableBuilder(
    column: $table.studyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siteCode => $composableBuilder(
    column: $table.siteCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datasetId => $composableBuilder(
    column: $table.datasetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get datasetSerial => $composableBuilder(
    column: $table.datasetSerial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cohort => $composableBuilder(
    column: $table.cohort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excludedReason => $composableBuilder(
    column: $table.excludedReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excludedAt => $composableBuilder(
    column: $table.excludedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excludedBy => $composableBuilder(
    column: $table.excludedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParticipantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParticipantsTable> {
  $$ParticipantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get studyId =>
      $composableBuilder(column: $table.studyId, builder: (column) => column);

  GeneratedColumn<String> get siteCode =>
      $composableBuilder(column: $table.siteCode, builder: (column) => column);

  GeneratedColumn<int> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<String> get datasetId =>
      $composableBuilder(column: $table.datasetId, builder: (column) => column);

  GeneratedColumn<int> get datasetSerial => $composableBuilder(
    column: $table.datasetSerial,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cohort =>
      $composableBuilder(column: $table.cohort, builder: (column) => column);

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get excluded =>
      $composableBuilder(column: $table.excluded, builder: (column) => column);

  GeneratedColumn<String> get excludedReason => $composableBuilder(
    column: $table.excludedReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excludedAt => $composableBuilder(
    column: $table.excludedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get excludedBy => $composableBuilder(
    column: $table.excludedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get exportedAt => $composableBuilder(
    column: $table.exportedAt,
    builder: (column) => column,
  );

  Expression<T> identifiersRefs<T extends Object>(
    Expression<T> Function($$IdentifiersTableAnnotationComposer a) f,
  ) {
    final $$IdentifiersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.identifiers,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IdentifiersTableAnnotationComposer(
            $db: $db,
            $table: $db.identifiers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> visitsRefs<T extends Object>(
    Expression<T> Function($$VisitsTableAnnotationComposer a) f,
  ) {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> audioAttemptsRefs<T extends Object>(
    Expression<T> Function($$AudioAttemptsTableAnnotationComposer a) f,
  ) {
    final $$AudioAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.audioAttempts,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.audioAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> xrayFilesRefs<T extends Object>(
    Expression<T> Function($$XrayFilesTableAnnotationComposer a) f,
  ) {
    final $$XrayFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.xrayFiles,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XrayFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.xrayFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> labResultsRefs<T extends Object>(
    Expression<T> Function($$LabResultsTableAnnotationComposer a) f,
  ) {
    final $$LabResultsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.labResults,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LabResultsTableAnnotationComposer(
            $db: $db,
            $table: $db.labResults,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> finalClassificationsRefs<T extends Object>(
    Expression<T> Function($$FinalClassificationsTableAnnotationComposer a) f,
  ) {
    final $$FinalClassificationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.studyId,
          referencedTable: $db.finalClassifications,
          getReferencedColumn: (t) => t.studyId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinalClassificationsTableAnnotationComposer(
                $db: $db,
                $table: $db.finalClassifications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> labTestsAddedRefs<T extends Object>(
    Expression<T> Function($$LabTestsAddedTableAnnotationComposer a) f,
  ) {
    final $$LabTestsAddedTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.labTestsAdded,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LabTestsAddedTableAnnotationComposer(
            $db: $db,
            $table: $db.labTestsAdded,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ParticipantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParticipantsTable,
          ParticipantRow,
          $$ParticipantsTableFilterComposer,
          $$ParticipantsTableOrderingComposer,
          $$ParticipantsTableAnnotationComposer,
          $$ParticipantsTableCreateCompanionBuilder,
          $$ParticipantsTableUpdateCompanionBuilder,
          (ParticipantRow, $$ParticipantsTableReferences),
          ParticipantRow,
          PrefetchHooks Function({
            bool identifiersRefs,
            bool visitsRefs,
            bool audioAttemptsRefs,
            bool xrayFilesRefs,
            bool labResultsRefs,
            bool finalClassificationsRefs,
            bool labTestsAddedRefs,
          })
        > {
  $$ParticipantsTableTableManager(_$AppDatabase db, $ParticipantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParticipantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParticipantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParticipantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> studyId = const Value.absent(),
                Value<String> siteCode = const Value.absent(),
                Value<int> serial = const Value.absent(),
                Value<String?> datasetId = const Value.absent(),
                Value<int?> datasetSerial = const Value.absent(),
                Value<String?> cohort = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<String?> excludedReason = const Value.absent(),
                Value<DateTime?> excludedAt = const Value.absent(),
                Value<String?> excludedBy = const Value.absent(),
                Value<DateTime?> exportedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParticipantsCompanion(
                studyId: studyId,
                siteCode: siteCode,
                serial: serial,
                datasetId: datasetId,
                datasetSerial: datasetSerial,
                cohort: cohort,
                isTest: isTest,
                createdBy: createdBy,
                createdAt: createdAt,
                excluded: excluded,
                excludedReason: excludedReason,
                excludedAt: excludedAt,
                excludedBy: excludedBy,
                exportedAt: exportedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String studyId,
                required String siteCode,
                required int serial,
                Value<String?> datasetId = const Value.absent(),
                Value<int?> datasetSerial = const Value.absent(),
                Value<String?> cohort = const Value.absent(),
                required bool isTest,
                required String createdBy,
                required DateTime createdAt,
                Value<bool> excluded = const Value.absent(),
                Value<String?> excludedReason = const Value.absent(),
                Value<DateTime?> excludedAt = const Value.absent(),
                Value<String?> excludedBy = const Value.absent(),
                Value<DateTime?> exportedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ParticipantsCompanion.insert(
                studyId: studyId,
                siteCode: siteCode,
                serial: serial,
                datasetId: datasetId,
                datasetSerial: datasetSerial,
                cohort: cohort,
                isTest: isTest,
                createdBy: createdBy,
                createdAt: createdAt,
                excluded: excluded,
                excludedReason: excludedReason,
                excludedAt: excludedAt,
                excludedBy: excludedBy,
                exportedAt: exportedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParticipantsTable, ParticipantRow>(table),
                  $$ParticipantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                identifiersRefs = false,
                visitsRefs = false,
                audioAttemptsRefs = false,
                xrayFilesRefs = false,
                labResultsRefs = false,
                finalClassificationsRefs = false,
                labTestsAddedRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (identifiersRefs) db.identifiers,
                    if (visitsRefs) db.visits,
                    if (audioAttemptsRefs) db.audioAttempts,
                    if (xrayFilesRefs) db.xrayFiles,
                    if (labResultsRefs) db.labResults,
                    if (finalClassificationsRefs) db.finalClassifications,
                    if (labTestsAddedRefs) db.labTestsAdded,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (identifiersRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          IdentifierRow,
                          $IdentifiersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._identifiersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).identifiersRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                      if (visitsRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          VisitRow,
                          $VisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._visitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).visitsRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                      if (audioAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          AudioAttemptRow,
                          $AudioAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._audioAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).audioAttemptsRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                      if (xrayFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          XrayFileRow,
                          $XrayFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._xrayFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).xrayFilesRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                      if (labResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          LabResultRow,
                          $LabResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._labResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).labResultsRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                      if (finalClassificationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          ClassificationRow,
                          $FinalClassificationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._finalClassificationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).finalClassificationsRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                      if (labTestsAddedRefs)
                        await $_getPrefetchedDataByColumns<
                          ParticipantRow,
                          $ParticipantsTable,
                          AddedTestRow,
                          $LabTestsAddedTable
                        >(
                          currentTable: table,
                          referencedTable: $$ParticipantsTableReferences
                              ._labTestsAddedRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ParticipantsTableReferences(
                                db,
                                table,
                                p0,
                              ).labTestsAddedRefs,
                          currentColumn: 'study_id',
                          referencedColumn: 'study_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ParticipantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParticipantsTable,
      ParticipantRow,
      $$ParticipantsTableFilterComposer,
      $$ParticipantsTableOrderingComposer,
      $$ParticipantsTableAnnotationComposer,
      $$ParticipantsTableCreateCompanionBuilder,
      $$ParticipantsTableUpdateCompanionBuilder,
      (ParticipantRow, $$ParticipantsTableReferences),
      ParticipantRow,
      PrefetchHooks Function({
        bool identifiersRefs,
        bool visitsRefs,
        bool audioAttemptsRefs,
        bool xrayFilesRefs,
        bool labResultsRefs,
        bool finalClassificationsRefs,
        bool labTestsAddedRefs,
      })
    >;
typedef $$IdentifiersTableCreateCompanionBuilder =
    IdentifiersCompanion Function({
      required String studyId,
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$IdentifiersTableUpdateCompanionBuilder =
    IdentifiersCompanion Function({
      Value<String> studyId,
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$IdentifiersTableReferences
    extends BaseReferences<_$AppDatabase, $IdentifiersTable, IdentifierRow> {
  $$IdentifiersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) => db.participants
      .createAlias('identifiers__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager get studyId {
    final $_column = $_itemColumn<String>('study_id')!;

    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$IdentifiersTableFilterComposer
    extends Composer<_$AppDatabase, $IdentifiersTable> {
  $$IdentifiersTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IdentifiersTableOrderingComposer
    extends Composer<_$AppDatabase, $IdentifiersTable> {
  $$IdentifiersTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IdentifiersTableAnnotationComposer
    extends Composer<_$AppDatabase, $IdentifiersTable> {
  $$IdentifiersTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$IdentifiersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IdentifiersTable,
          IdentifierRow,
          $$IdentifiersTableFilterComposer,
          $$IdentifiersTableOrderingComposer,
          $$IdentifiersTableAnnotationComposer,
          $$IdentifiersTableCreateCompanionBuilder,
          $$IdentifiersTableUpdateCompanionBuilder,
          (IdentifierRow, $$IdentifiersTableReferences),
          IdentifierRow,
          PrefetchHooks Function({bool studyId})
        > {
  $$IdentifiersTableTableManager(_$AppDatabase db, $IdentifiersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IdentifiersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IdentifiersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IdentifiersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> studyId = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IdentifiersCompanion(
                studyId: studyId,
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String studyId,
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => IdentifiersCompanion.insert(
                studyId: studyId,
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IdentifiersTable, IdentifierRow>(table),
                  $$IdentifiersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studyId = false}) {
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
                    if (studyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studyId,
                        referencedTable: $$IdentifiersTableReferences
                            ._studyIdTable(db),
                        referencedColumn: $$IdentifiersTableReferences
                            ._studyIdTable(db)
                            .studyId,
                      ) as T;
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

typedef $$IdentifiersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IdentifiersTable,
      IdentifierRow,
      $$IdentifiersTableFilterComposer,
      $$IdentifiersTableOrderingComposer,
      $$IdentifiersTableAnnotationComposer,
      $$IdentifiersTableCreateCompanionBuilder,
      $$IdentifiersTableUpdateCompanionBuilder,
      (IdentifierRow, $$IdentifiersTableReferences),
      IdentifierRow,
      PrefetchHooks Function({bool studyId})
    >;
typedef $$VisitsTableCreateCompanionBuilder = VisitsCompanion Function({
  required String id,
  Value<String?> studyId,
  required String formId,
  required String formVersion,
  required String status,
  Value<String?> endReason,
  required int currentStep,
  required String siteCode,
  required String deviceId,
  required String deviceModel,
  required String androidVersion,
  required String appVersion,
  required String operatorId,
  required bool isTest,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> completedAt,
  Value<int> rowid,
});
typedef $$VisitsTableUpdateCompanionBuilder = VisitsCompanion Function({
  Value<String> id,
  Value<String?> studyId,
  Value<String> formId,
  Value<String> formVersion,
  Value<String> status,
  Value<String?> endReason,
  Value<int> currentStep,
  Value<String> siteCode,
  Value<String> deviceId,
  Value<String> deviceModel,
  Value<String> androidVersion,
  Value<String> appVersion,
  Value<String> operatorId,
  Value<bool> isTest,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> completedAt,
  Value<int> rowid,
});

final class $$VisitsTableReferences
    extends BaseReferences<_$AppDatabase, $VisitsTable, VisitRow> {
  $$VisitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) =>
      db.participants.createAlias('visits__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager? get studyId {
    final $_column = $_itemColumn<String>('study_id');
    if ($_column == null) return null;
    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ConsentRecordsTable, List<ConsentRow>>
  _consentRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.consentRecords,
    aliasName: 'visits__id__consent__visit_id',
  );

  $$ConsentRecordsTableProcessedTableManager get consentRecordsRefs {
    final manager = $$ConsentRecordsTableTableManager(
      $_db,
      $_db.consentRecords,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_consentRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnswersTable, List<AnswerRow>> _answersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.answers,
    aliasName: 'visits__id__answers__visit_id',
  );

  $$AnswersTableProcessedTableManager get answersRefs {
    final manager = $$AnswersTableTableManager(
      $_db,
      $_db.answers,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_answersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AudioAttemptsTable, List<AudioAttemptRow>>
  _audioAttemptsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.audioAttempts,
    aliasName: 'visits__id__audio_attempts__visit_id',
  );

  $$AudioAttemptsTableProcessedTableManager get audioAttemptsRefs {
    final manager = $$AudioAttemptsTableTableManager(
      $_db,
      $_db.audioAttempts,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_audioAttemptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$XrayFilesTable, List<XrayFileRow>>
  _xrayFilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.xrayFiles,
    aliasName: 'visits__id__xray_files__visit_id',
  );

  $$XrayFilesTableProcessedTableManager get xrayFilesRefs {
    final manager = $$XrayFilesTableTableManager(
      $_db,
      $_db.xrayFiles,
    ).filter((f) => f.visitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_xrayFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VisitsTableFilterComposer
    extends Composer<_$AppDatabase, $VisitsTable> {
  $$VisitsTableFilterComposer({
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

  ColumnFilters<String> get formId => $composableBuilder(
    column: $table.formId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endReason => $composableBuilder(
    column: $table.endReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get siteCode => $composableBuilder(
    column: $table.siteCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get androidVersion => $composableBuilder(
    column: $table.androidVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> consentRecordsRefs(
    Expression<bool> Function($$ConsentRecordsTableFilterComposer f) f,
  ) {
    final $$ConsentRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableFilterComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> answersRefs(
    Expression<bool> Function($$AnswersTableFilterComposer f) f,
  ) {
    final $$AnswersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answers,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswersTableFilterComposer(
            $db: $db,
            $table: $db.answers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> audioAttemptsRefs(
    Expression<bool> Function($$AudioAttemptsTableFilterComposer f) f,
  ) {
    final $$AudioAttemptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.audioAttempts,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioAttemptsTableFilterComposer(
            $db: $db,
            $table: $db.audioAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> xrayFilesRefs(
    Expression<bool> Function($$XrayFilesTableFilterComposer f) f,
  ) {
    final $$XrayFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.xrayFiles,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XrayFilesTableFilterComposer(
            $db: $db,
            $table: $db.xrayFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VisitsTableOrderingComposer
    extends Composer<_$AppDatabase, $VisitsTable> {
  $$VisitsTableOrderingComposer({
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

  ColumnOrderings<String> get formId => $composableBuilder(
    column: $table.formId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endReason => $composableBuilder(
    column: $table.endReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get siteCode => $composableBuilder(
    column: $table.siteCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get androidVersion => $composableBuilder(
    column: $table.androidVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisitsTable> {
  $$VisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get formId =>
      $composableBuilder(column: $table.formId, builder: (column) => column);

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get endReason =>
      $composableBuilder(column: $table.endReason, builder: (column) => column);

  GeneratedColumn<int> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => column,
  );

  GeneratedColumn<String> get siteCode =>
      $composableBuilder(column: $table.siteCode, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get androidVersion => $composableBuilder(
    column: $table.androidVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> consentRecordsRefs<T extends Object>(
    Expression<T> Function($$ConsentRecordsTableAnnotationComposer a) f,
  ) {
    final $$ConsentRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.consentRecords,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsentRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.consentRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> answersRefs<T extends Object>(
    Expression<T> Function($$AnswersTableAnnotationComposer a) f,
  ) {
    final $$AnswersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.answers,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnswersTableAnnotationComposer(
            $db: $db,
            $table: $db.answers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> audioAttemptsRefs<T extends Object>(
    Expression<T> Function($$AudioAttemptsTableAnnotationComposer a) f,
  ) {
    final $$AudioAttemptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.audioAttempts,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AudioAttemptsTableAnnotationComposer(
            $db: $db,
            $table: $db.audioAttempts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> xrayFilesRefs<T extends Object>(
    Expression<T> Function($$XrayFilesTableAnnotationComposer a) f,
  ) {
    final $$XrayFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.xrayFiles,
      getReferencedColumn: (t) => t.visitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$XrayFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.xrayFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VisitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisitsTable,
          VisitRow,
          $$VisitsTableFilterComposer,
          $$VisitsTableOrderingComposer,
          $$VisitsTableAnnotationComposer,
          $$VisitsTableCreateCompanionBuilder,
          $$VisitsTableUpdateCompanionBuilder,
          (VisitRow, $$VisitsTableReferences),
          VisitRow,
          PrefetchHooks Function({
            bool studyId,
            bool consentRecordsRefs,
            bool answersRefs,
            bool audioAttemptsRefs,
            bool xrayFilesRefs,
          })
        > {
  $$VisitsTableTableManager(_$AppDatabase db, $VisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> studyId = const Value.absent(),
                Value<String> formId = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> endReason = const Value.absent(),
                Value<int> currentStep = const Value.absent(),
                Value<String> siteCode = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> deviceModel = const Value.absent(),
                Value<String> androidVersion = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<String> operatorId = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion(
                id: id,
                studyId: studyId,
                formId: formId,
                formVersion: formVersion,
                status: status,
                endReason: endReason,
                currentStep: currentStep,
                siteCode: siteCode,
                deviceId: deviceId,
                deviceModel: deviceModel,
                androidVersion: androidVersion,
                appVersion: appVersion,
                operatorId: operatorId,
                isTest: isTest,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> studyId = const Value.absent(),
                required String formId,
                required String formVersion,
                required String status,
                Value<String?> endReason = const Value.absent(),
                required int currentStep,
                required String siteCode,
                required String deviceId,
                required String deviceModel,
                required String androidVersion,
                required String appVersion,
                required String operatorId,
                required bool isTest,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisitsCompanion.insert(
                id: id,
                studyId: studyId,
                formId: formId,
                formVersion: formVersion,
                status: status,
                endReason: endReason,
                currentStep: currentStep,
                siteCode: siteCode,
                deviceId: deviceId,
                deviceModel: deviceModel,
                androidVersion: androidVersion,
                appVersion: appVersion,
                operatorId: operatorId,
                isTest: isTest,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisitsTable, VisitRow>(table),
                  $$VisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                studyId = false,
                consentRecordsRefs = false,
                answersRefs = false,
                audioAttemptsRefs = false,
                xrayFilesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (consentRecordsRefs) db.consentRecords,
                    if (answersRefs) db.answers,
                    if (audioAttemptsRefs) db.audioAttempts,
                    if (xrayFilesRefs) db.xrayFiles,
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
                        if (studyId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.studyId,
                            referencedTable: $$VisitsTableReferences
                                ._studyIdTable(db),
                            referencedColumn: $$VisitsTableReferences
                                ._studyIdTable(db)
                                .studyId,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (consentRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          VisitRow,
                          $VisitsTable,
                          ConsentRow,
                          $ConsentRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisitsTableReferences
                              ._consentRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).consentRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (answersRefs)
                        await $_getPrefetchedDataByColumns<
                          VisitRow,
                          $VisitsTable,
                          AnswerRow,
                          $AnswersTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisitsTableReferences
                              ._answersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).answersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (audioAttemptsRefs)
                        await $_getPrefetchedDataByColumns<
                          VisitRow,
                          $VisitsTable,
                          AudioAttemptRow,
                          $AudioAttemptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisitsTableReferences
                              ._audioAttemptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).audioAttemptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                      if (xrayFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          VisitRow,
                          $VisitsTable,
                          XrayFileRow,
                          $XrayFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisitsTableReferences
                              ._xrayFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisitsTableReferences(
                                db,
                                table,
                                p0,
                              ).xrayFilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'visit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisitsTable,
      VisitRow,
      $$VisitsTableFilterComposer,
      $$VisitsTableOrderingComposer,
      $$VisitsTableAnnotationComposer,
      $$VisitsTableCreateCompanionBuilder,
      $$VisitsTableUpdateCompanionBuilder,
      (VisitRow, $$VisitsTableReferences),
      VisitRow,
      PrefetchHooks Function({
        bool studyId,
        bool consentRecordsRefs,
        bool answersRefs,
        bool audioAttemptsRefs,
        bool xrayFilesRefs,
      })
    >;
typedef $$ConsentRecordsTableCreateCompanionBuilder =
    ConsentRecordsCompanion Function({
      required String visitId,
      required String formVersion,
      required String recordedBy,
      required DateTime recordedAt,
      Value<int> rowid,
    });
typedef $$ConsentRecordsTableUpdateCompanionBuilder =
    ConsentRecordsCompanion Function({
      Value<String> visitId,
      Value<String> formVersion,
      Value<String> recordedBy,
      Value<DateTime> recordedAt,
      Value<int> rowid,
    });

final class $$ConsentRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $ConsentRecordsTable, ConsentRow> {
  $$ConsentRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VisitsTable _visitIdTable(_$AppDatabase db) =>
      db.visits.createAlias('consent__visit_id__visits__id');

  $$VisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConsentRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VisitsTableFilterComposer get visitId {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConsentRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisitsTableOrderingComposer get visitId {
    final $$VisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableOrderingComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConsentRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentRecordsTable> {
  $$ConsentRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordedBy => $composableBuilder(
    column: $table.recordedBy,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$VisitsTableAnnotationComposer get visitId {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConsentRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentRecordsTable,
          ConsentRow,
          $$ConsentRecordsTableFilterComposer,
          $$ConsentRecordsTableOrderingComposer,
          $$ConsentRecordsTableAnnotationComposer,
          $$ConsentRecordsTableCreateCompanionBuilder,
          $$ConsentRecordsTableUpdateCompanionBuilder,
          (ConsentRow, $$ConsentRecordsTableReferences),
          ConsentRow,
          PrefetchHooks Function({bool visitId})
        > {
  $$ConsentRecordsTableTableManager(
    _$AppDatabase db,
    $ConsentRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> visitId = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<String> recordedBy = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentRecordsCompanion(
                visitId: visitId,
                formVersion: formVersion,
                recordedBy: recordedBy,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String visitId,
                required String formVersion,
                required String recordedBy,
                required DateTime recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConsentRecordsCompanion.insert(
                visitId: visitId,
                formVersion: formVersion,
                recordedBy: recordedBy,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentRecordsTable, ConsentRow>(table),
                  $$ConsentRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false}) {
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
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$ConsentRecordsTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$ConsentRecordsTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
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

typedef $$ConsentRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentRecordsTable,
      ConsentRow,
      $$ConsentRecordsTableFilterComposer,
      $$ConsentRecordsTableOrderingComposer,
      $$ConsentRecordsTableAnnotationComposer,
      $$ConsentRecordsTableCreateCompanionBuilder,
      $$ConsentRecordsTableUpdateCompanionBuilder,
      (ConsentRow, $$ConsentRecordsTableReferences),
      ConsentRow,
      PrefetchHooks Function({bool visitId})
    >;
typedef $$AnswersTableCreateCompanionBuilder = AnswersCompanion Function({
  required String visitId,
  required String key,
  Value<String?> value,
  required String formVersion,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String?> savedBy,
  Value<int> rowid,
});
typedef $$AnswersTableUpdateCompanionBuilder = AnswersCompanion Function({
  Value<String> visitId,
  Value<String> key,
  Value<String?> value,
  Value<String> formVersion,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String?> savedBy,
  Value<int> rowid,
});

final class $$AnswersTableReferences
    extends BaseReferences<_$AppDatabase, $AnswersTable, AnswerRow> {
  $$AnswersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VisitsTable _visitIdTable(_$AppDatabase db) =>
      db.visits.createAlias('answers__visit_id__visits__id');

  $$VisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AnswersTableFilterComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableFilterComposer({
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

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedBy => $composableBuilder(
    column: $table.savedBy,
    builder: (column) => ColumnFilters(column),
  );

  $$VisitsTableFilterComposer get visitId {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswersTableOrderingComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableOrderingComposer({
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

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedBy => $composableBuilder(
    column: $table.savedBy,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisitsTableOrderingComposer get visitId {
    final $$VisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableOrderingComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnswersTable> {
  $$AnswersTableAnnotationComposer({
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

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get savedBy =>
      $composableBuilder(column: $table.savedBy, builder: (column) => column);

  $$VisitsTableAnnotationComposer get visitId {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnswersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnswersTable,
          AnswerRow,
          $$AnswersTableFilterComposer,
          $$AnswersTableOrderingComposer,
          $$AnswersTableAnnotationComposer,
          $$AnswersTableCreateCompanionBuilder,
          $$AnswersTableUpdateCompanionBuilder,
          (AnswerRow, $$AnswersTableReferences),
          AnswerRow,
          PrefetchHooks Function({bool visitId})
        > {
  $$AnswersTableTableManager(_$AppDatabase db, $AnswersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnswersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnswersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnswersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> visitId = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String?> value = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String?> savedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswersCompanion(
                visitId: visitId,
                key: key,
                value: value,
                formVersion: formVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                savedBy: savedBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String visitId,
                required String key,
                Value<String?> value = const Value.absent(),
                required String formVersion,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<String?> savedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnswersCompanion.insert(
                visitId: visitId,
                key: key,
                value: value,
                formVersion: formVersion,
                createdAt: createdAt,
                updatedAt: updatedAt,
                savedBy: savedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnswersTable, AnswerRow>(table),
                  $$AnswersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false}) {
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
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$AnswersTableReferences._visitIdTable(
                          db,
                        ),
                        referencedColumn: $$AnswersTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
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

typedef $$AnswersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnswersTable,
      AnswerRow,
      $$AnswersTableFilterComposer,
      $$AnswersTableOrderingComposer,
      $$AnswersTableAnnotationComposer,
      $$AnswersTableCreateCompanionBuilder,
      $$AnswersTableUpdateCompanionBuilder,
      (AnswerRow, $$AnswersTableReferences),
      AnswerRow,
      PrefetchHooks Function({bool visitId})
    >;
typedef $$AudioAttemptsTableCreateCompanionBuilder =
    AudioAttemptsCompanion Function({
      required String id,
      required String visitId,
      required String studyId,
      required String type,
      required int attempt,
      required String fileName,
      required String status,
      Value<String?> statusReason,
      Value<DateTime?> statusChangedAt,
      required DateTime recordedAt,
      required String formVersion,
      required String operatorId,
      required String deviceId,
      required String deviceModel,
      required String androidVersion,
      required String appVersion,
      required bool isTest,
      Value<String?> environment,
      required double maxSeconds,
      required String stopReason,
      Value<String?> recorderError,
      required int frames,
      required int fileSizeBytes,
      required String sha256,
      required bool formatOk,
      Value<String?> headerError,
      Value<String?> audioFormat,
      Value<int?> sampleRate,
      Value<int?> bitsPerSample,
      Value<int?> channels,
      Value<double?> durationSeconds,
      Value<String?> audioSource,
      Value<bool?> unprocessedSupported,
      Value<String?> autoGain,
      Value<String?> noiseSuppression,
      Value<String?> echoCancellation,
      Value<double?> peakDbfs,
      Value<double?> rmsDbfs,
      Value<double?> clippingPercent,
      Value<double?> noiseDbfs,
      Value<int?> coughCount,
      Value<String?> quality,
      Value<String?> qualityFlags,
      Value<String?> ambientAttemptId,
      Value<int> rowid,
    });
typedef $$AudioAttemptsTableUpdateCompanionBuilder =
    AudioAttemptsCompanion Function({
      Value<String> id,
      Value<String> visitId,
      Value<String> studyId,
      Value<String> type,
      Value<int> attempt,
      Value<String> fileName,
      Value<String> status,
      Value<String?> statusReason,
      Value<DateTime?> statusChangedAt,
      Value<DateTime> recordedAt,
      Value<String> formVersion,
      Value<String> operatorId,
      Value<String> deviceId,
      Value<String> deviceModel,
      Value<String> androidVersion,
      Value<String> appVersion,
      Value<bool> isTest,
      Value<String?> environment,
      Value<double> maxSeconds,
      Value<String> stopReason,
      Value<String?> recorderError,
      Value<int> frames,
      Value<int> fileSizeBytes,
      Value<String> sha256,
      Value<bool> formatOk,
      Value<String?> headerError,
      Value<String?> audioFormat,
      Value<int?> sampleRate,
      Value<int?> bitsPerSample,
      Value<int?> channels,
      Value<double?> durationSeconds,
      Value<String?> audioSource,
      Value<bool?> unprocessedSupported,
      Value<String?> autoGain,
      Value<String?> noiseSuppression,
      Value<String?> echoCancellation,
      Value<double?> peakDbfs,
      Value<double?> rmsDbfs,
      Value<double?> clippingPercent,
      Value<double?> noiseDbfs,
      Value<int?> coughCount,
      Value<String?> quality,
      Value<String?> qualityFlags,
      Value<String?> ambientAttemptId,
      Value<int> rowid,
    });

final class $$AudioAttemptsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AudioAttemptsTable, AudioAttemptRow> {
  $$AudioAttemptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VisitsTable _visitIdTable(_$AppDatabase db) =>
      db.visits.createAlias('audio_attempts__visit_id__visits__id');

  $$VisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) => db.participants
      .createAlias('audio_attempts__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager get studyId {
    final $_column = $_itemColumn<String>('study_id')!;

    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AudioAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioAttemptsTable> {
  $$AudioAttemptsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get androidVersion => $composableBuilder(
    column: $table.androidVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get environment => $composableBuilder(
    column: $table.environment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSeconds => $composableBuilder(
    column: $table.maxSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recorderError => $composableBuilder(
    column: $table.recorderError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get frames => $composableBuilder(
    column: $table.frames,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get formatOk => $composableBuilder(
    column: $table.formatOk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headerError => $composableBuilder(
    column: $table.headerError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioFormat => $composableBuilder(
    column: $table.audioFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitsPerSample => $composableBuilder(
    column: $table.bitsPerSample,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get channels => $composableBuilder(
    column: $table.channels,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioSource => $composableBuilder(
    column: $table.audioSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get unprocessedSupported => $composableBuilder(
    column: $table.unprocessedSupported,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoGain => $composableBuilder(
    column: $table.autoGain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noiseSuppression => $composableBuilder(
    column: $table.noiseSuppression,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get echoCancellation => $composableBuilder(
    column: $table.echoCancellation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get peakDbfs => $composableBuilder(
    column: $table.peakDbfs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rmsDbfs => $composableBuilder(
    column: $table.rmsDbfs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get clippingPercent => $composableBuilder(
    column: $table.clippingPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get noiseDbfs => $composableBuilder(
    column: $table.noiseDbfs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coughCount => $composableBuilder(
    column: $table.coughCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualityFlags => $composableBuilder(
    column: $table.qualityFlags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ambientAttemptId => $composableBuilder(
    column: $table.ambientAttemptId,
    builder: (column) => ColumnFilters(column),
  );

  $$VisitsTableFilterComposer get visitId {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AudioAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioAttemptsTable> {
  $$AudioAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempt => $composableBuilder(
    column: $table.attempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get androidVersion => $composableBuilder(
    column: $table.androidVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get environment => $composableBuilder(
    column: $table.environment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSeconds => $composableBuilder(
    column: $table.maxSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recorderError => $composableBuilder(
    column: $table.recorderError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frames => $composableBuilder(
    column: $table.frames,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get formatOk => $composableBuilder(
    column: $table.formatOk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headerError => $composableBuilder(
    column: $table.headerError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioFormat => $composableBuilder(
    column: $table.audioFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitsPerSample => $composableBuilder(
    column: $table.bitsPerSample,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get channels => $composableBuilder(
    column: $table.channels,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioSource => $composableBuilder(
    column: $table.audioSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get unprocessedSupported => $composableBuilder(
    column: $table.unprocessedSupported,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoGain => $composableBuilder(
    column: $table.autoGain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noiseSuppression => $composableBuilder(
    column: $table.noiseSuppression,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get echoCancellation => $composableBuilder(
    column: $table.echoCancellation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get peakDbfs => $composableBuilder(
    column: $table.peakDbfs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rmsDbfs => $composableBuilder(
    column: $table.rmsDbfs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get clippingPercent => $composableBuilder(
    column: $table.clippingPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get noiseDbfs => $composableBuilder(
    column: $table.noiseDbfs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coughCount => $composableBuilder(
    column: $table.coughCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualityFlags => $composableBuilder(
    column: $table.qualityFlags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ambientAttemptId => $composableBuilder(
    column: $table.ambientAttemptId,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisitsTableOrderingComposer get visitId {
    final $$VisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableOrderingComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AudioAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioAttemptsTable> {
  $$AudioAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get attempt =>
      $composableBuilder(column: $table.attempt, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get deviceModel => $composableBuilder(
    column: $table.deviceModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get androidVersion => $composableBuilder(
    column: $table.androidVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  GeneratedColumn<String> get environment => $composableBuilder(
    column: $table.environment,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxSeconds => $composableBuilder(
    column: $table.maxSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stopReason => $composableBuilder(
    column: $table.stopReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recorderError => $composableBuilder(
    column: $table.recorderError,
    builder: (column) => column,
  );

  GeneratedColumn<int> get frames =>
      $composableBuilder(column: $table.frames, builder: (column) => column);

  GeneratedColumn<int> get fileSizeBytes => $composableBuilder(
    column: $table.fileSizeBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<bool> get formatOk =>
      $composableBuilder(column: $table.formatOk, builder: (column) => column);

  GeneratedColumn<String> get headerError => $composableBuilder(
    column: $table.headerError,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioFormat => $composableBuilder(
    column: $table.audioFormat,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bitsPerSample => $composableBuilder(
    column: $table.bitsPerSample,
    builder: (column) => column,
  );

  GeneratedColumn<int> get channels =>
      $composableBuilder(column: $table.channels, builder: (column) => column);

  GeneratedColumn<double> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioSource => $composableBuilder(
    column: $table.audioSource,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get unprocessedSupported => $composableBuilder(
    column: $table.unprocessedSupported,
    builder: (column) => column,
  );

  GeneratedColumn<String> get autoGain =>
      $composableBuilder(column: $table.autoGain, builder: (column) => column);

  GeneratedColumn<String> get noiseSuppression => $composableBuilder(
    column: $table.noiseSuppression,
    builder: (column) => column,
  );

  GeneratedColumn<String> get echoCancellation => $composableBuilder(
    column: $table.echoCancellation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get peakDbfs =>
      $composableBuilder(column: $table.peakDbfs, builder: (column) => column);

  GeneratedColumn<double> get rmsDbfs =>
      $composableBuilder(column: $table.rmsDbfs, builder: (column) => column);

  GeneratedColumn<double> get clippingPercent => $composableBuilder(
    column: $table.clippingPercent,
    builder: (column) => column,
  );

  GeneratedColumn<double> get noiseDbfs =>
      $composableBuilder(column: $table.noiseDbfs, builder: (column) => column);

  GeneratedColumn<int> get coughCount => $composableBuilder(
    column: $table.coughCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get qualityFlags => $composableBuilder(
    column: $table.qualityFlags,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ambientAttemptId => $composableBuilder(
    column: $table.ambientAttemptId,
    builder: (column) => column,
  );

  $$VisitsTableAnnotationComposer get visitId {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AudioAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioAttemptsTable,
          AudioAttemptRow,
          $$AudioAttemptsTableFilterComposer,
          $$AudioAttemptsTableOrderingComposer,
          $$AudioAttemptsTableAnnotationComposer,
          $$AudioAttemptsTableCreateCompanionBuilder,
          $$AudioAttemptsTableUpdateCompanionBuilder,
          (AudioAttemptRow, $$AudioAttemptsTableReferences),
          AudioAttemptRow,
          PrefetchHooks Function({bool visitId, bool studyId})
        > {
  $$AudioAttemptsTableTableManager(_$AppDatabase db, $AudioAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AudioAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> studyId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> attempt = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<String> operatorId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> deviceModel = const Value.absent(),
                Value<String> androidVersion = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<String?> environment = const Value.absent(),
                Value<double> maxSeconds = const Value.absent(),
                Value<String> stopReason = const Value.absent(),
                Value<String?> recorderError = const Value.absent(),
                Value<int> frames = const Value.absent(),
                Value<int> fileSizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<bool> formatOk = const Value.absent(),
                Value<String?> headerError = const Value.absent(),
                Value<String?> audioFormat = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<int?> bitsPerSample = const Value.absent(),
                Value<int?> channels = const Value.absent(),
                Value<double?> durationSeconds = const Value.absent(),
                Value<String?> audioSource = const Value.absent(),
                Value<bool?> unprocessedSupported = const Value.absent(),
                Value<String?> autoGain = const Value.absent(),
                Value<String?> noiseSuppression = const Value.absent(),
                Value<String?> echoCancellation = const Value.absent(),
                Value<double?> peakDbfs = const Value.absent(),
                Value<double?> rmsDbfs = const Value.absent(),
                Value<double?> clippingPercent = const Value.absent(),
                Value<double?> noiseDbfs = const Value.absent(),
                Value<int?> coughCount = const Value.absent(),
                Value<String?> quality = const Value.absent(),
                Value<String?> qualityFlags = const Value.absent(),
                Value<String?> ambientAttemptId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioAttemptsCompanion(
                id: id,
                visitId: visitId,
                studyId: studyId,
                type: type,
                attempt: attempt,
                fileName: fileName,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                recordedAt: recordedAt,
                formVersion: formVersion,
                operatorId: operatorId,
                deviceId: deviceId,
                deviceModel: deviceModel,
                androidVersion: androidVersion,
                appVersion: appVersion,
                isTest: isTest,
                environment: environment,
                maxSeconds: maxSeconds,
                stopReason: stopReason,
                recorderError: recorderError,
                frames: frames,
                fileSizeBytes: fileSizeBytes,
                sha256: sha256,
                formatOk: formatOk,
                headerError: headerError,
                audioFormat: audioFormat,
                sampleRate: sampleRate,
                bitsPerSample: bitsPerSample,
                channels: channels,
                durationSeconds: durationSeconds,
                audioSource: audioSource,
                unprocessedSupported: unprocessedSupported,
                autoGain: autoGain,
                noiseSuppression: noiseSuppression,
                echoCancellation: echoCancellation,
                peakDbfs: peakDbfs,
                rmsDbfs: rmsDbfs,
                clippingPercent: clippingPercent,
                noiseDbfs: noiseDbfs,
                coughCount: coughCount,
                quality: quality,
                qualityFlags: qualityFlags,
                ambientAttemptId: ambientAttemptId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String visitId,
                required String studyId,
                required String type,
                required int attempt,
                required String fileName,
                required String status,
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                required DateTime recordedAt,
                required String formVersion,
                required String operatorId,
                required String deviceId,
                required String deviceModel,
                required String androidVersion,
                required String appVersion,
                required bool isTest,
                Value<String?> environment = const Value.absent(),
                required double maxSeconds,
                required String stopReason,
                Value<String?> recorderError = const Value.absent(),
                required int frames,
                required int fileSizeBytes,
                required String sha256,
                required bool formatOk,
                Value<String?> headerError = const Value.absent(),
                Value<String?> audioFormat = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<int?> bitsPerSample = const Value.absent(),
                Value<int?> channels = const Value.absent(),
                Value<double?> durationSeconds = const Value.absent(),
                Value<String?> audioSource = const Value.absent(),
                Value<bool?> unprocessedSupported = const Value.absent(),
                Value<String?> autoGain = const Value.absent(),
                Value<String?> noiseSuppression = const Value.absent(),
                Value<String?> echoCancellation = const Value.absent(),
                Value<double?> peakDbfs = const Value.absent(),
                Value<double?> rmsDbfs = const Value.absent(),
                Value<double?> clippingPercent = const Value.absent(),
                Value<double?> noiseDbfs = const Value.absent(),
                Value<int?> coughCount = const Value.absent(),
                Value<String?> quality = const Value.absent(),
                Value<String?> qualityFlags = const Value.absent(),
                Value<String?> ambientAttemptId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioAttemptsCompanion.insert(
                id: id,
                visitId: visitId,
                studyId: studyId,
                type: type,
                attempt: attempt,
                fileName: fileName,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                recordedAt: recordedAt,
                formVersion: formVersion,
                operatorId: operatorId,
                deviceId: deviceId,
                deviceModel: deviceModel,
                androidVersion: androidVersion,
                appVersion: appVersion,
                isTest: isTest,
                environment: environment,
                maxSeconds: maxSeconds,
                stopReason: stopReason,
                recorderError: recorderError,
                frames: frames,
                fileSizeBytes: fileSizeBytes,
                sha256: sha256,
                formatOk: formatOk,
                headerError: headerError,
                audioFormat: audioFormat,
                sampleRate: sampleRate,
                bitsPerSample: bitsPerSample,
                channels: channels,
                durationSeconds: durationSeconds,
                audioSource: audioSource,
                unprocessedSupported: unprocessedSupported,
                autoGain: autoGain,
                noiseSuppression: noiseSuppression,
                echoCancellation: echoCancellation,
                peakDbfs: peakDbfs,
                rmsDbfs: rmsDbfs,
                clippingPercent: clippingPercent,
                noiseDbfs: noiseDbfs,
                coughCount: coughCount,
                quality: quality,
                qualityFlags: qualityFlags,
                ambientAttemptId: ambientAttemptId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AudioAttemptsTable, AudioAttemptRow>(table),
                  $$AudioAttemptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false, studyId = false}) {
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
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$AudioAttemptsTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$AudioAttemptsTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studyId,
                        referencedTable: $$AudioAttemptsTableReferences
                            ._studyIdTable(db),
                        referencedColumn: $$AudioAttemptsTableReferences
                            ._studyIdTable(db)
                            .studyId,
                      ) as T;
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

typedef $$AudioAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioAttemptsTable,
      AudioAttemptRow,
      $$AudioAttemptsTableFilterComposer,
      $$AudioAttemptsTableOrderingComposer,
      $$AudioAttemptsTableAnnotationComposer,
      $$AudioAttemptsTableCreateCompanionBuilder,
      $$AudioAttemptsTableUpdateCompanionBuilder,
      (AudioAttemptRow, $$AudioAttemptsTableReferences),
      AudioAttemptRow,
      PrefetchHooks Function({bool visitId, bool studyId})
    >;
typedef $$XrayFilesTableCreateCompanionBuilder = XrayFilesCompanion Function({
  required String id,
  required String visitId,
  required String studyId,
  required int fileNumber,
  required String fileName,
  required String extension,
  required String sourceType,
  required int sizeBytes,
  required String sha256,
  required bool mayContainIdentifiers,
  required String status,
  Value<String?> statusReason,
  Value<DateTime?> statusChangedAt,
  required DateTime addedAt,
  required String formVersion,
  required String operatorId,
  required bool isTest,
  Value<int> rowid,
});
typedef $$XrayFilesTableUpdateCompanionBuilder = XrayFilesCompanion Function({
  Value<String> id,
  Value<String> visitId,
  Value<String> studyId,
  Value<int> fileNumber,
  Value<String> fileName,
  Value<String> extension,
  Value<String> sourceType,
  Value<int> sizeBytes,
  Value<String> sha256,
  Value<bool> mayContainIdentifiers,
  Value<String> status,
  Value<String?> statusReason,
  Value<DateTime?> statusChangedAt,
  Value<DateTime> addedAt,
  Value<String> formVersion,
  Value<String> operatorId,
  Value<bool> isTest,
  Value<int> rowid,
});

final class $$XrayFilesTableReferences
    extends BaseReferences<_$AppDatabase, $XrayFilesTable, XrayFileRow> {
  $$XrayFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VisitsTable _visitIdTable(_$AppDatabase db) =>
      db.visits.createAlias('xray_files__visit_id__visits__id');

  $$VisitsTableProcessedTableManager get visitId {
    final $_column = $_itemColumn<String>('visit_id')!;

    final manager = $$VisitsTableTableManager(
      $_db,
      $_db.visits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_visitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) => db.participants
      .createAlias('xray_files__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager get studyId {
    final $_column = $_itemColumn<String>('study_id')!;

    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$XrayFilesTableFilterComposer
    extends Composer<_$AppDatabase, $XrayFilesTable> {
  $$XrayFilesTableFilterComposer({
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

  ColumnFilters<int> get fileNumber => $composableBuilder(
    column: $table.fileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mayContainIdentifiers => $composableBuilder(
    column: $table.mayContainIdentifiers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  $$VisitsTableFilterComposer get visitId {
    final $$VisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableFilterComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XrayFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $XrayFilesTable> {
  $$XrayFilesTableOrderingComposer({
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

  ColumnOrderings<int> get fileNumber => $composableBuilder(
    column: $table.fileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mayContainIdentifiers => $composableBuilder(
    column: $table.mayContainIdentifiers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisitsTableOrderingComposer get visitId {
    final $$VisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableOrderingComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XrayFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $XrayFilesTable> {
  $$XrayFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get fileNumber => $composableBuilder(
    column: $table.fileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get extension =>
      $composableBuilder(column: $table.extension, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<bool> get mayContainIdentifiers => $composableBuilder(
    column: $table.mayContainIdentifiers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  $$VisitsTableAnnotationComposer get visitId {
    final $$VisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.visitId,
      referencedTable: $db.visits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.visits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$XrayFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $XrayFilesTable,
          XrayFileRow,
          $$XrayFilesTableFilterComposer,
          $$XrayFilesTableOrderingComposer,
          $$XrayFilesTableAnnotationComposer,
          $$XrayFilesTableCreateCompanionBuilder,
          $$XrayFilesTableUpdateCompanionBuilder,
          (XrayFileRow, $$XrayFilesTableReferences),
          XrayFileRow,
          PrefetchHooks Function({bool visitId, bool studyId})
        > {
  $$XrayFilesTableTableManager(_$AppDatabase db, $XrayFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$XrayFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$XrayFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$XrayFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> visitId = const Value.absent(),
                Value<String> studyId = const Value.absent(),
                Value<int> fileNumber = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> extension = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<bool> mayContainIdentifiers = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<String> operatorId = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => XrayFilesCompanion(
                id: id,
                visitId: visitId,
                studyId: studyId,
                fileNumber: fileNumber,
                fileName: fileName,
                extension: extension,
                sourceType: sourceType,
                sizeBytes: sizeBytes,
                sha256: sha256,
                mayContainIdentifiers: mayContainIdentifiers,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                addedAt: addedAt,
                formVersion: formVersion,
                operatorId: operatorId,
                isTest: isTest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String visitId,
                required String studyId,
                required int fileNumber,
                required String fileName,
                required String extension,
                required String sourceType,
                required int sizeBytes,
                required String sha256,
                required bool mayContainIdentifiers,
                required String status,
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                required DateTime addedAt,
                required String formVersion,
                required String operatorId,
                required bool isTest,
                Value<int> rowid = const Value.absent(),
              }) => XrayFilesCompanion.insert(
                id: id,
                visitId: visitId,
                studyId: studyId,
                fileNumber: fileNumber,
                fileName: fileName,
                extension: extension,
                sourceType: sourceType,
                sizeBytes: sizeBytes,
                sha256: sha256,
                mayContainIdentifiers: mayContainIdentifiers,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                addedAt: addedAt,
                formVersion: formVersion,
                operatorId: operatorId,
                isTest: isTest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$XrayFilesTable, XrayFileRow>(table),
                  $$XrayFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({visitId = false, studyId = false}) {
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
                    if (visitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.visitId,
                        referencedTable: $$XrayFilesTableReferences
                            ._visitIdTable(db),
                        referencedColumn: $$XrayFilesTableReferences
                            ._visitIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (studyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studyId,
                        referencedTable: $$XrayFilesTableReferences
                            ._studyIdTable(db),
                        referencedColumn: $$XrayFilesTableReferences
                            ._studyIdTable(db)
                            .studyId,
                      ) as T;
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

typedef $$XrayFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $XrayFilesTable,
      XrayFileRow,
      $$XrayFilesTableFilterComposer,
      $$XrayFilesTableOrderingComposer,
      $$XrayFilesTableAnnotationComposer,
      $$XrayFilesTableCreateCompanionBuilder,
      $$XrayFilesTableUpdateCompanionBuilder,
      (XrayFileRow, $$XrayFilesTableReferences),
      XrayFileRow,
      PrefetchHooks Function({bool visitId, bool studyId})
    >;
typedef $$AuditLogTableCreateCompanionBuilder = AuditLogCompanion Function({
  required String id,
  required DateTime at,
  required String action,
  Value<String?> studyId,
  Value<String?> visitId,
  Value<String?> target,
  Value<String?> oldValue,
  Value<String?> newValue,
  Value<String?> note,
  Value<String?> reason,
  Value<String?> formVersion,
  required String operatorId,
  required String deviceId,
  required String appVersion,
  required bool isTest,
  Value<int> rowid,
});
typedef $$AuditLogTableUpdateCompanionBuilder = AuditLogCompanion Function({
  Value<String> id,
  Value<DateTime> at,
  Value<String> action,
  Value<String?> studyId,
  Value<String?> visitId,
  Value<String?> target,
  Value<String?> oldValue,
  Value<String?> newValue,
  Value<String?> note,
  Value<String?> reason,
  Value<String?> formVersion,
  Value<String> operatorId,
  Value<String> deviceId,
  Value<String> appVersion,
  Value<bool> isTest,
  Value<int> rowid,
});

class $$AuditLogTableFilterComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studyId => $composableBuilder(
    column: $table.studyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditLogTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studyId => $composableBuilder(
    column: $table.studyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitId => $composableBuilder(
    column: $table.visitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oldValue => $composableBuilder(
    column: $table.oldValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newValue => $composableBuilder(
    column: $table.newValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get studyId =>
      $composableBuilder(column: $table.studyId, builder: (column) => column);

  GeneratedColumn<String> get visitId =>
      $composableBuilder(column: $table.visitId, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get oldValue =>
      $composableBuilder(column: $table.oldValue, builder: (column) => column);

  GeneratedColumn<String> get newValue =>
      $composableBuilder(column: $table.newValue, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operatorId => $composableBuilder(
    column: $table.operatorId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);
}

class $$AuditLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditLogTable,
          AuditRow,
          $$AuditLogTableFilterComposer,
          $$AuditLogTableOrderingComposer,
          $$AuditLogTableAnnotationComposer,
          $$AuditLogTableCreateCompanionBuilder,
          $$AuditLogTableUpdateCompanionBuilder,
          (AuditRow, BaseReferences<_$AppDatabase, $AuditLogTable, AuditRow>),
          AuditRow,
          PrefetchHooks Function()
        > {
  $$AuditLogTableTableManager(_$AppDatabase db, $AuditLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String?> studyId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<String?> oldValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> formVersion = const Value.absent(),
                Value<String> operatorId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AuditLogCompanion(
                id: id,
                at: at,
                action: action,
                studyId: studyId,
                visitId: visitId,
                target: target,
                oldValue: oldValue,
                newValue: newValue,
                note: note,
                reason: reason,
                formVersion: formVersion,
                operatorId: operatorId,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime at,
                required String action,
                Value<String?> studyId = const Value.absent(),
                Value<String?> visitId = const Value.absent(),
                Value<String?> target = const Value.absent(),
                Value<String?> oldValue = const Value.absent(),
                Value<String?> newValue = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String?> formVersion = const Value.absent(),
                required String operatorId,
                required String deviceId,
                required String appVersion,
                required bool isTest,
                Value<int> rowid = const Value.absent(),
              }) => AuditLogCompanion.insert(
                id: id,
                at: at,
                action: action,
                studyId: studyId,
                visitId: visitId,
                target: target,
                oldValue: oldValue,
                newValue: newValue,
                note: note,
                reason: reason,
                formVersion: formVersion,
                operatorId: operatorId,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditLogTable, AuditRow>(table),
                  BaseReferences<_$AppDatabase, $AuditLogTable, AuditRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditLogTable,
      AuditRow,
      $$AuditLogTableFilterComposer,
      $$AuditLogTableOrderingComposer,
      $$AuditLogTableAnnotationComposer,
      $$AuditLogTableCreateCompanionBuilder,
      $$AuditLogTableUpdateCompanionBuilder,
      (AuditRow, BaseReferences<_$AppDatabase, $AuditLogTable, AuditRow>),
      AuditRow,
      PrefetchHooks Function()
    >;
typedef $$LabResultsTableCreateCompanionBuilder = LabResultsCompanion Function({
  required String id,
  required String studyId,
  required int testNumber,
  required String formId,
  required String formVersion,
  required String answers,
  required String status,
  Value<String?> statusReason,
  Value<DateTime?> statusChangedAt,
  required DateTime createdAt,
  required String createdBy,
  required DateTime updatedAt,
  required String deviceId,
  required String appVersion,
  required bool isTest,
  Value<int> rowid,
});
typedef $$LabResultsTableUpdateCompanionBuilder = LabResultsCompanion Function({
  Value<String> id,
  Value<String> studyId,
  Value<int> testNumber,
  Value<String> formId,
  Value<String> formVersion,
  Value<String> answers,
  Value<String> status,
  Value<String?> statusReason,
  Value<DateTime?> statusChangedAt,
  Value<DateTime> createdAt,
  Value<String> createdBy,
  Value<DateTime> updatedAt,
  Value<String> deviceId,
  Value<String> appVersion,
  Value<bool> isTest,
  Value<int> rowid,
});

final class $$LabResultsTableReferences
    extends BaseReferences<_$AppDatabase, $LabResultsTable, LabResultRow> {
  $$LabResultsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) => db.participants
      .createAlias('lab_results__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager get studyId {
    final $_column = $_itemColumn<String>('study_id')!;

    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LabResultsTableFilterComposer
    extends Composer<_$AppDatabase, $LabResultsTable> {
  $$LabResultsTableFilterComposer({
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

  ColumnFilters<int> get testNumber => $composableBuilder(
    column: $table.testNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formId => $composableBuilder(
    column: $table.formId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LabResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $LabResultsTable> {
  $$LabResultsTableOrderingComposer({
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

  ColumnOrderings<int> get testNumber => $composableBuilder(
    column: $table.testNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formId => $composableBuilder(
    column: $table.formId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LabResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LabResultsTable> {
  $$LabResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get testNumber => $composableBuilder(
    column: $table.testNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formId =>
      $composableBuilder(column: $table.formId, builder: (column) => column);

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answers =>
      $composableBuilder(column: $table.answers, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LabResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LabResultsTable,
          LabResultRow,
          $$LabResultsTableFilterComposer,
          $$LabResultsTableOrderingComposer,
          $$LabResultsTableAnnotationComposer,
          $$LabResultsTableCreateCompanionBuilder,
          $$LabResultsTableUpdateCompanionBuilder,
          (LabResultRow, $$LabResultsTableReferences),
          LabResultRow,
          PrefetchHooks Function({bool studyId})
        > {
  $$LabResultsTableTableManager(_$AppDatabase db, $LabResultsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LabResultsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LabResultsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LabResultsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> studyId = const Value.absent(),
                Value<int> testNumber = const Value.absent(),
                Value<String> formId = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<String> answers = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabResultsCompanion(
                id: id,
                studyId: studyId,
                testNumber: testNumber,
                formId: formId,
                formVersion: formVersion,
                answers: answers,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                createdAt: createdAt,
                createdBy: createdBy,
                updatedAt: updatedAt,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String studyId,
                required int testNumber,
                required String formId,
                required String formVersion,
                required String answers,
                required String status,
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                required DateTime createdAt,
                required String createdBy,
                required DateTime updatedAt,
                required String deviceId,
                required String appVersion,
                required bool isTest,
                Value<int> rowid = const Value.absent(),
              }) => LabResultsCompanion.insert(
                id: id,
                studyId: studyId,
                testNumber: testNumber,
                formId: formId,
                formVersion: formVersion,
                answers: answers,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                createdAt: createdAt,
                createdBy: createdBy,
                updatedAt: updatedAt,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LabResultsTable, LabResultRow>(table),
                  $$LabResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studyId = false}) {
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
                    if (studyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studyId,
                        referencedTable: $$LabResultsTableReferences
                            ._studyIdTable(db),
                        referencedColumn: $$LabResultsTableReferences
                            ._studyIdTable(db)
                            .studyId,
                      ) as T;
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

typedef $$LabResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LabResultsTable,
      LabResultRow,
      $$LabResultsTableFilterComposer,
      $$LabResultsTableOrderingComposer,
      $$LabResultsTableAnnotationComposer,
      $$LabResultsTableCreateCompanionBuilder,
      $$LabResultsTableUpdateCompanionBuilder,
      (LabResultRow, $$LabResultsTableReferences),
      LabResultRow,
      PrefetchHooks Function({bool studyId})
    >;
typedef $$FinalClassificationsTableCreateCompanionBuilder =
    FinalClassificationsCompanion Function({
      required String studyId,
      required String formId,
      required String formVersion,
      required String answers,
      required DateTime createdAt,
      required String createdBy,
      required DateTime updatedAt,
      required String updatedBy,
      required String deviceId,
      required String appVersion,
      required bool isTest,
      Value<int> rowid,
    });
typedef $$FinalClassificationsTableUpdateCompanionBuilder =
    FinalClassificationsCompanion Function({
      Value<String> studyId,
      Value<String> formId,
      Value<String> formVersion,
      Value<String> answers,
      Value<DateTime> createdAt,
      Value<String> createdBy,
      Value<DateTime> updatedAt,
      Value<String> updatedBy,
      Value<String> deviceId,
      Value<String> appVersion,
      Value<bool> isTest,
      Value<int> rowid,
    });

final class $$FinalClassificationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FinalClassificationsTable,
          ClassificationRow
        > {
  $$FinalClassificationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) => db.participants
      .createAlias('final_classification__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager get studyId {
    final $_column = $_itemColumn<String>('study_id')!;

    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FinalClassificationsTableFilterComposer
    extends Composer<_$AppDatabase, $FinalClassificationsTable> {
  $$FinalClassificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get formId => $composableBuilder(
    column: $table.formId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinalClassificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $FinalClassificationsTable> {
  $$FinalClassificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get formId => $composableBuilder(
    column: $table.formId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answers => $composableBuilder(
    column: $table.answers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinalClassificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinalClassificationsTable> {
  $$FinalClassificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get formId =>
      $composableBuilder(column: $table.formId, builder: (column) => column);

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answers =>
      $composableBuilder(column: $table.answers, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FinalClassificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FinalClassificationsTable,
          ClassificationRow,
          $$FinalClassificationsTableFilterComposer,
          $$FinalClassificationsTableOrderingComposer,
          $$FinalClassificationsTableAnnotationComposer,
          $$FinalClassificationsTableCreateCompanionBuilder,
          $$FinalClassificationsTableUpdateCompanionBuilder,
          (ClassificationRow, $$FinalClassificationsTableReferences),
          ClassificationRow,
          PrefetchHooks Function({bool studyId})
        > {
  $$FinalClassificationsTableTableManager(
    _$AppDatabase db,
    $FinalClassificationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinalClassificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinalClassificationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FinalClassificationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> studyId = const Value.absent(),
                Value<String> formId = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<String> answers = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinalClassificationsCompanion(
                studyId: studyId,
                formId: formId,
                formVersion: formVersion,
                answers: answers,
                createdAt: createdAt,
                createdBy: createdBy,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String studyId,
                required String formId,
                required String formVersion,
                required String answers,
                required DateTime createdAt,
                required String createdBy,
                required DateTime updatedAt,
                required String updatedBy,
                required String deviceId,
                required String appVersion,
                required bool isTest,
                Value<int> rowid = const Value.absent(),
              }) => FinalClassificationsCompanion.insert(
                studyId: studyId,
                formId: formId,
                formVersion: formVersion,
                answers: answers,
                createdAt: createdAt,
                createdBy: createdBy,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinalClassificationsTable, ClassificationRow>(
                    table,
                  ),
                  $$FinalClassificationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studyId = false}) {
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
                    if (studyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studyId,
                        referencedTable: $$FinalClassificationsTableReferences
                            ._studyIdTable(db),
                        referencedColumn: $$FinalClassificationsTableReferences
                            ._studyIdTable(db)
                            .studyId,
                      ) as T;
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

typedef $$FinalClassificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FinalClassificationsTable,
      ClassificationRow,
      $$FinalClassificationsTableFilterComposer,
      $$FinalClassificationsTableOrderingComposer,
      $$FinalClassificationsTableAnnotationComposer,
      $$FinalClassificationsTableCreateCompanionBuilder,
      $$FinalClassificationsTableUpdateCompanionBuilder,
      (ClassificationRow, $$FinalClassificationsTableReferences),
      ClassificationRow,
      PrefetchHooks Function({bool studyId})
    >;
typedef $$ExportsTableCreateCompanionBuilder = ExportsCompanion Function({
  required String id,
  required String fileName,
  required DateTime createdAt,
  required String createdBy,
  required String deviceId,
  required String appVersion,
  required bool isTest,
  required int participantCount,
  required bool includesXray,
  required int sizeBytes,
  required String sha256,
  Value<String?> problems,
  Value<int> rowid,
});
typedef $$ExportsTableUpdateCompanionBuilder = ExportsCompanion Function({
  Value<String> id,
  Value<String> fileName,
  Value<DateTime> createdAt,
  Value<String> createdBy,
  Value<String> deviceId,
  Value<String> appVersion,
  Value<bool> isTest,
  Value<int> participantCount,
  Value<bool> includesXray,
  Value<int> sizeBytes,
  Value<String> sha256,
  Value<String?> problems,
  Value<int> rowid,
});

class $$ExportsTableFilterComposer
    extends Composer<_$AppDatabase, $ExportsTable> {
  $$ExportsTableFilterComposer({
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

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get participantCount => $composableBuilder(
    column: $table.participantCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includesXray => $composableBuilder(
    column: $table.includesXray,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get problems => $composableBuilder(
    column: $table.problems,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExportsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExportsTable> {
  $$ExportsTableOrderingComposer({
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

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get participantCount => $composableBuilder(
    column: $table.participantCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includesXray => $composableBuilder(
    column: $table.includesXray,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get problems => $composableBuilder(
    column: $table.problems,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExportsTable> {
  $$ExportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  GeneratedColumn<int> get participantCount => $composableBuilder(
    column: $table.participantCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includesXray => $composableBuilder(
    column: $table.includesXray,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get problems =>
      $composableBuilder(column: $table.problems, builder: (column) => column);
}

class $$ExportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExportsTable,
          ExportRow,
          $$ExportsTableFilterComposer,
          $$ExportsTableOrderingComposer,
          $$ExportsTableAnnotationComposer,
          $$ExportsTableCreateCompanionBuilder,
          $$ExportsTableUpdateCompanionBuilder,
          (ExportRow, BaseReferences<_$AppDatabase, $ExportsTable, ExportRow>),
          ExportRow,
          PrefetchHooks Function()
        > {
  $$ExportsTableTableManager(_$AppDatabase db, $ExportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<int> participantCount = const Value.absent(),
                Value<bool> includesXray = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String?> problems = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExportsCompanion(
                id: id,
                fileName: fileName,
                createdAt: createdAt,
                createdBy: createdBy,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                participantCount: participantCount,
                includesXray: includesXray,
                sizeBytes: sizeBytes,
                sha256: sha256,
                problems: problems,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fileName,
                required DateTime createdAt,
                required String createdBy,
                required String deviceId,
                required String appVersion,
                required bool isTest,
                required int participantCount,
                required bool includesXray,
                required int sizeBytes,
                required String sha256,
                Value<String?> problems = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExportsCompanion.insert(
                id: id,
                fileName: fileName,
                createdAt: createdAt,
                createdBy: createdBy,
                deviceId: deviceId,
                appVersion: appVersion,
                isTest: isTest,
                participantCount: participantCount,
                includesXray: includesXray,
                sizeBytes: sizeBytes,
                sha256: sha256,
                problems: problems,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExportsTable, ExportRow>(table),
                  BaseReferences<_$AppDatabase, $ExportsTable, ExportRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExportsTable,
      ExportRow,
      $$ExportsTableFilterComposer,
      $$ExportsTableOrderingComposer,
      $$ExportsTableAnnotationComposer,
      $$ExportsTableCreateCompanionBuilder,
      $$ExportsTableUpdateCompanionBuilder,
      (ExportRow, BaseReferences<_$AppDatabase, $ExportsTable, ExportRow>),
      ExportRow,
      PrefetchHooks Function()
    >;
typedef $$WorkersTableCreateCompanionBuilder = WorkersCompanion Function({
  required String id,
  required String displayName,
  required String role,
  required String pinHash,
  required String pinSalt,
  required int pinIterations,
  Value<bool> active,
  required DateTime createdAt,
  required String createdBy,
  Value<DateTime?> deactivatedAt,
  Value<String?> deactivatedBy,
  Value<int> failedAttempts,
  Value<DateTime?> lockedUntil,
  Value<int> rowid,
});
typedef $$WorkersTableUpdateCompanionBuilder = WorkersCompanion Function({
  Value<String> id,
  Value<String> displayName,
  Value<String> role,
  Value<String> pinHash,
  Value<String> pinSalt,
  Value<int> pinIterations,
  Value<bool> active,
  Value<DateTime> createdAt,
  Value<String> createdBy,
  Value<DateTime?> deactivatedAt,
  Value<String?> deactivatedBy,
  Value<int> failedAttempts,
  Value<DateTime?> lockedUntil,
  Value<int> rowid,
});

class $$WorkersTableFilterComposer
    extends Composer<_$AppDatabase, $WorkersTable> {
  $$WorkersTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinIterations => $composableBuilder(
    column: $table.pinIterations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deactivatedAt => $composableBuilder(
    column: $table.deactivatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deactivatedBy => $composableBuilder(
    column: $table.deactivatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkersTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkersTable> {
  $$WorkersTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinIterations => $composableBuilder(
    column: $table.pinIterations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deactivatedAt => $composableBuilder(
    column: $table.deactivatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deactivatedBy => $composableBuilder(
    column: $table.deactivatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkersTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkersTable> {
  $$WorkersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<int> get pinIterations => $composableBuilder(
    column: $table.pinIterations,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get deactivatedAt => $composableBuilder(
    column: $table.deactivatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deactivatedBy => $composableBuilder(
    column: $table.deactivatedBy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get failedAttempts => $composableBuilder(
    column: $table.failedAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => column,
  );
}

class $$WorkersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkersTable,
          WorkerRow,
          $$WorkersTableFilterComposer,
          $$WorkersTableOrderingComposer,
          $$WorkersTableAnnotationComposer,
          $$WorkersTableCreateCompanionBuilder,
          $$WorkersTableUpdateCompanionBuilder,
          (WorkerRow, BaseReferences<_$AppDatabase, $WorkersTable, WorkerRow>),
          WorkerRow,
          PrefetchHooks Function()
        > {
  $$WorkersTableTableManager(_$AppDatabase db, $WorkersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> pinSalt = const Value.absent(),
                Value<int> pinIterations = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<DateTime?> deactivatedAt = const Value.absent(),
                Value<String?> deactivatedBy = const Value.absent(),
                Value<int> failedAttempts = const Value.absent(),
                Value<DateTime?> lockedUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkersCompanion(
                id: id,
                displayName: displayName,
                role: role,
                pinHash: pinHash,
                pinSalt: pinSalt,
                pinIterations: pinIterations,
                active: active,
                createdAt: createdAt,
                createdBy: createdBy,
                deactivatedAt: deactivatedAt,
                deactivatedBy: deactivatedBy,
                failedAttempts: failedAttempts,
                lockedUntil: lockedUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String role,
                required String pinHash,
                required String pinSalt,
                required int pinIterations,
                Value<bool> active = const Value.absent(),
                required DateTime createdAt,
                required String createdBy,
                Value<DateTime?> deactivatedAt = const Value.absent(),
                Value<String?> deactivatedBy = const Value.absent(),
                Value<int> failedAttempts = const Value.absent(),
                Value<DateTime?> lockedUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkersCompanion.insert(
                id: id,
                displayName: displayName,
                role: role,
                pinHash: pinHash,
                pinSalt: pinSalt,
                pinIterations: pinIterations,
                active: active,
                createdAt: createdAt,
                createdBy: createdBy,
                deactivatedAt: deactivatedAt,
                deactivatedBy: deactivatedBy,
                failedAttempts: failedAttempts,
                lockedUntil: lockedUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkersTable, WorkerRow>(table),
                  BaseReferences<_$AppDatabase, $WorkersTable, WorkerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkersTable,
      WorkerRow,
      $$WorkersTableFilterComposer,
      $$WorkersTableOrderingComposer,
      $$WorkersTableAnnotationComposer,
      $$WorkersTableCreateCompanionBuilder,
      $$WorkersTableUpdateCompanionBuilder,
      (WorkerRow, BaseReferences<_$AppDatabase, $WorkersTable, WorkerRow>),
      WorkerRow,
      PrefetchHooks Function()
    >;
typedef $$CloudFilesTableCreateCompanionBuilder = CloudFilesCompanion Function({
  required String root,
  required String path,
  required String sha256,
  required int sizeBytes,
  required String remoteId,
  required DateTime uploadedAt,
  Value<int> rowid,
});
typedef $$CloudFilesTableUpdateCompanionBuilder = CloudFilesCompanion Function({
  Value<String> root,
  Value<String> path,
  Value<String> sha256,
  Value<int> sizeBytes,
  Value<String> remoteId,
  Value<DateTime> uploadedAt,
  Value<int> rowid,
});

class $$CloudFilesTableFilterComposer
    extends Composer<_$AppDatabase, $CloudFilesTable> {
  $$CloudFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get root => $composableBuilder(
    column: $table.root,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CloudFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CloudFilesTable> {
  $$CloudFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get root => $composableBuilder(
    column: $table.root,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CloudFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CloudFilesTable> {
  $$CloudFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get root =>
      $composableBuilder(column: $table.root, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );
}

class $$CloudFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CloudFilesTable,
          CloudFileRow,
          $$CloudFilesTableFilterComposer,
          $$CloudFilesTableOrderingComposer,
          $$CloudFilesTableAnnotationComposer,
          $$CloudFilesTableCreateCompanionBuilder,
          $$CloudFilesTableUpdateCompanionBuilder,
          (
            CloudFileRow,
            BaseReferences<_$AppDatabase, $CloudFilesTable, CloudFileRow>,
          ),
          CloudFileRow,
          PrefetchHooks Function()
        > {
  $$CloudFilesTableTableManager(_$AppDatabase db, $CloudFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CloudFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CloudFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CloudFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> root = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> remoteId = const Value.absent(),
                Value<DateTime> uploadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CloudFilesCompanion(
                root: root,
                path: path,
                sha256: sha256,
                sizeBytes: sizeBytes,
                remoteId: remoteId,
                uploadedAt: uploadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String root,
                required String path,
                required String sha256,
                required int sizeBytes,
                required String remoteId,
                required DateTime uploadedAt,
                Value<int> rowid = const Value.absent(),
              }) => CloudFilesCompanion.insert(
                root: root,
                path: path,
                sha256: sha256,
                sizeBytes: sizeBytes,
                remoteId: remoteId,
                uploadedAt: uploadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CloudFilesTable, CloudFileRow>(table),
                  BaseReferences<_$AppDatabase, $CloudFilesTable, CloudFileRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CloudFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CloudFilesTable,
      CloudFileRow,
      $$CloudFilesTableFilterComposer,
      $$CloudFilesTableOrderingComposer,
      $$CloudFilesTableAnnotationComposer,
      $$CloudFilesTableCreateCompanionBuilder,
      $$CloudFilesTableUpdateCompanionBuilder,
      (
        CloudFileRow,
        BaseReferences<_$AppDatabase, $CloudFilesTable, CloudFileRow>,
      ),
      CloudFileRow,
      PrefetchHooks Function()
    >;
typedef $$LabTestsAddedTableCreateCompanionBuilder =
    LabTestsAddedCompanion Function({
      required String id,
      required String studyId,
      required String testCode,
      required String status,
      Value<String?> statusReason,
      Value<DateTime?> statusChangedAt,
      required DateTime addedAt,
      required String addedBy,
      required String deviceId,
      required String appVersion,
      required String formVersion,
      required bool isTest,
      Value<int> rowid,
    });
typedef $$LabTestsAddedTableUpdateCompanionBuilder =
    LabTestsAddedCompanion Function({
      Value<String> id,
      Value<String> studyId,
      Value<String> testCode,
      Value<String> status,
      Value<String?> statusReason,
      Value<DateTime?> statusChangedAt,
      Value<DateTime> addedAt,
      Value<String> addedBy,
      Value<String> deviceId,
      Value<String> appVersion,
      Value<String> formVersion,
      Value<bool> isTest,
      Value<int> rowid,
    });

final class $$LabTestsAddedTableReferences
    extends BaseReferences<_$AppDatabase, $LabTestsAddedTable, AddedTestRow> {
  $$LabTestsAddedTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ParticipantsTable _studyIdTable(_$AppDatabase db) => db.participants
      .createAlias('lab_tests_added__study_id__participants__study_id');

  $$ParticipantsTableProcessedTableManager get studyId {
    final $_column = $_itemColumn<String>('study_id')!;

    final manager = $$ParticipantsTableTableManager(
      $_db,
      $_db.participants,
    ).filter((f) => f.studyId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_studyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LabTestsAddedTableFilterComposer
    extends Composer<_$AppDatabase, $LabTestsAddedTable> {
  $$LabTestsAddedTableFilterComposer({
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

  ColumnFilters<String> get testCode => $composableBuilder(
    column: $table.testCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnFilters(column),
  );

  $$ParticipantsTableFilterComposer get studyId {
    final $$ParticipantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableFilterComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LabTestsAddedTableOrderingComposer
    extends Composer<_$AppDatabase, $LabTestsAddedTable> {
  $$LabTestsAddedTableOrderingComposer({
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

  ColumnOrderings<String> get testCode => $composableBuilder(
    column: $table.testCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTest => $composableBuilder(
    column: $table.isTest,
    builder: (column) => ColumnOrderings(column),
  );

  $$ParticipantsTableOrderingComposer get studyId {
    final $$ParticipantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableOrderingComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LabTestsAddedTableAnnotationComposer
    extends Composer<_$AppDatabase, $LabTestsAddedTable> {
  $$LabTestsAddedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get testCode =>
      $composableBuilder(column: $table.testCode, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get statusReason => $composableBuilder(
    column: $table.statusReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<String> get addedBy =>
      $composableBuilder(column: $table.addedBy, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(
    column: $table.appVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formVersion => $composableBuilder(
    column: $table.formVersion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTest =>
      $composableBuilder(column: $table.isTest, builder: (column) => column);

  $$ParticipantsTableAnnotationComposer get studyId {
    final $$ParticipantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.studyId,
      referencedTable: $db.participants,
      getReferencedColumn: (t) => t.studyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ParticipantsTableAnnotationComposer(
            $db: $db,
            $table: $db.participants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LabTestsAddedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LabTestsAddedTable,
          AddedTestRow,
          $$LabTestsAddedTableFilterComposer,
          $$LabTestsAddedTableOrderingComposer,
          $$LabTestsAddedTableAnnotationComposer,
          $$LabTestsAddedTableCreateCompanionBuilder,
          $$LabTestsAddedTableUpdateCompanionBuilder,
          (AddedTestRow, $$LabTestsAddedTableReferences),
          AddedTestRow,
          PrefetchHooks Function({bool studyId})
        > {
  $$LabTestsAddedTableTableManager(_$AppDatabase db, $LabTestsAddedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LabTestsAddedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LabTestsAddedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LabTestsAddedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> studyId = const Value.absent(),
                Value<String> testCode = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<String> addedBy = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> appVersion = const Value.absent(),
                Value<String> formVersion = const Value.absent(),
                Value<bool> isTest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LabTestsAddedCompanion(
                id: id,
                studyId: studyId,
                testCode: testCode,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                addedAt: addedAt,
                addedBy: addedBy,
                deviceId: deviceId,
                appVersion: appVersion,
                formVersion: formVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String studyId,
                required String testCode,
                required String status,
                Value<String?> statusReason = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                required DateTime addedAt,
                required String addedBy,
                required String deviceId,
                required String appVersion,
                required String formVersion,
                required bool isTest,
                Value<int> rowid = const Value.absent(),
              }) => LabTestsAddedCompanion.insert(
                id: id,
                studyId: studyId,
                testCode: testCode,
                status: status,
                statusReason: statusReason,
                statusChangedAt: statusChangedAt,
                addedAt: addedAt,
                addedBy: addedBy,
                deviceId: deviceId,
                appVersion: appVersion,
                formVersion: formVersion,
                isTest: isTest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LabTestsAddedTable, AddedTestRow>(table),
                  $$LabTestsAddedTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({studyId = false}) {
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
                    if (studyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.studyId,
                        referencedTable: $$LabTestsAddedTableReferences
                            ._studyIdTable(db),
                        referencedColumn: $$LabTestsAddedTableReferences
                            ._studyIdTable(db)
                            .studyId,
                      ) as T;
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

typedef $$LabTestsAddedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LabTestsAddedTable,
      AddedTestRow,
      $$LabTestsAddedTableFilterComposer,
      $$LabTestsAddedTableOrderingComposer,
      $$LabTestsAddedTableAnnotationComposer,
      $$LabTestsAddedTableCreateCompanionBuilder,
      $$LabTestsAddedTableUpdateCompanionBuilder,
      (AddedTestRow, $$LabTestsAddedTableReferences),
      AddedTestRow,
      PrefetchHooks Function({bool studyId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ParticipantsTableTableManager get participants =>
      $$ParticipantsTableTableManager(_db, _db.participants);
  $$IdentifiersTableTableManager get identifiers =>
      $$IdentifiersTableTableManager(_db, _db.identifiers);
  $$VisitsTableTableManager get visits =>
      $$VisitsTableTableManager(_db, _db.visits);
  $$ConsentRecordsTableTableManager get consentRecords =>
      $$ConsentRecordsTableTableManager(_db, _db.consentRecords);
  $$AnswersTableTableManager get answers =>
      $$AnswersTableTableManager(_db, _db.answers);
  $$AudioAttemptsTableTableManager get audioAttempts =>
      $$AudioAttemptsTableTableManager(_db, _db.audioAttempts);
  $$XrayFilesTableTableManager get xrayFiles =>
      $$XrayFilesTableTableManager(_db, _db.xrayFiles);
  $$AuditLogTableTableManager get auditLog =>
      $$AuditLogTableTableManager(_db, _db.auditLog);
  $$LabResultsTableTableManager get labResults =>
      $$LabResultsTableTableManager(_db, _db.labResults);
  $$FinalClassificationsTableTableManager get finalClassifications =>
      $$FinalClassificationsTableTableManager(_db, _db.finalClassifications);
  $$ExportsTableTableManager get exports =>
      $$ExportsTableTableManager(_db, _db.exports);
  $$WorkersTableTableManager get workers =>
      $$WorkersTableTableManager(_db, _db.workers);
  $$CloudFilesTableTableManager get cloudFiles =>
      $$CloudFilesTableTableManager(_db, _db.cloudFiles);
  $$LabTestsAddedTableTableManager get labTestsAdded =>
      $$LabTestsAddedTableTableManager(_db, _db.labTestsAdded);
}
