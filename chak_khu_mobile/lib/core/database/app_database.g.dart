// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ScanHistoryEntriesTable extends ScanHistoryEntries
    with TableInfo<$ScanHistoryEntriesTable, ScanHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScanHistoryEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parsedSummaryMeta = const VerificationMeta(
    'parsedSummary',
  );
  @override
  late final GeneratedColumn<String> parsedSummary = GeneratedColumn<String>(
    'parsed_summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyCodeMeta = const VerificationMeta(
    'currencyCode',
  );
  @override
  late final GeneratedColumn<String> currencyCode = GeneratedColumn<String>(
    'currency_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _denominationMeta = const VerificationMeta(
    'denomination',
  );
  @override
  late final GeneratedColumn<int> denomination = GeneratedColumn<int>(
    'denomination',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mode,
    rawText,
    parsedSummary,
    currencyCode,
    denomination,
    confidence,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scan_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScanHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    }
    if (data.containsKey('parsed_summary')) {
      context.handle(
        _parsedSummaryMeta,
        parsedSummary.isAcceptableOrUnknown(
          data['parsed_summary']!,
          _parsedSummaryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parsedSummaryMeta);
    }
    if (data.containsKey('currency_code')) {
      context.handle(
        _currencyCodeMeta,
        currencyCode.isAcceptableOrUnknown(
          data['currency_code']!,
          _currencyCodeMeta,
        ),
      );
    }
    if (data.containsKey('denomination')) {
      context.handle(
        _denominationMeta,
        denomination.isAcceptableOrUnknown(
          data['denomination']!,
          _denominationMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScanHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScanHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      ),
      parsedSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_summary'],
      )!,
      currencyCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency_code'],
      ),
      denomination: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}denomination'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ScanHistoryEntriesTable createAlias(String alias) {
    return $ScanHistoryEntriesTable(attachedDatabase, alias);
  }
}

class ScanHistoryRow extends DataClass implements Insertable<ScanHistoryRow> {
  final int id;
  final String mode;
  final String? rawText;
  final String parsedSummary;
  final String? currencyCode;
  final int? denomination;
  final double confidence;
  final int createdAt;
  const ScanHistoryRow({
    required this.id,
    required this.mode,
    this.rawText,
    required this.parsedSummary,
    this.currencyCode,
    this.denomination,
    required this.confidence,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || rawText != null) {
      map['raw_text'] = Variable<String>(rawText);
    }
    map['parsed_summary'] = Variable<String>(parsedSummary);
    if (!nullToAbsent || currencyCode != null) {
      map['currency_code'] = Variable<String>(currencyCode);
    }
    if (!nullToAbsent || denomination != null) {
      map['denomination'] = Variable<int>(denomination);
    }
    map['confidence'] = Variable<double>(confidence);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ScanHistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return ScanHistoryEntriesCompanion(
      id: Value(id),
      mode: Value(mode),
      rawText: rawText == null && nullToAbsent
          ? const Value.absent()
          : Value(rawText),
      parsedSummary: Value(parsedSummary),
      currencyCode: currencyCode == null && nullToAbsent
          ? const Value.absent()
          : Value(currencyCode),
      denomination: denomination == null && nullToAbsent
          ? const Value.absent()
          : Value(denomination),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
    );
  }

  factory ScanHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScanHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      mode: serializer.fromJson<String>(json['mode']),
      rawText: serializer.fromJson<String?>(json['rawText']),
      parsedSummary: serializer.fromJson<String>(json['parsedSummary']),
      currencyCode: serializer.fromJson<String?>(json['currencyCode']),
      denomination: serializer.fromJson<int?>(json['denomination']),
      confidence: serializer.fromJson<double>(json['confidence']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mode': serializer.toJson<String>(mode),
      'rawText': serializer.toJson<String?>(rawText),
      'parsedSummary': serializer.toJson<String>(parsedSummary),
      'currencyCode': serializer.toJson<String?>(currencyCode),
      'denomination': serializer.toJson<int?>(denomination),
      'confidence': serializer.toJson<double>(confidence),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ScanHistoryRow copyWith({
    int? id,
    String? mode,
    Value<String?> rawText = const Value.absent(),
    String? parsedSummary,
    Value<String?> currencyCode = const Value.absent(),
    Value<int?> denomination = const Value.absent(),
    double? confidence,
    int? createdAt,
  }) => ScanHistoryRow(
    id: id ?? this.id,
    mode: mode ?? this.mode,
    rawText: rawText.present ? rawText.value : this.rawText,
    parsedSummary: parsedSummary ?? this.parsedSummary,
    currencyCode: currencyCode.present ? currencyCode.value : this.currencyCode,
    denomination: denomination.present ? denomination.value : this.denomination,
    confidence: confidence ?? this.confidence,
    createdAt: createdAt ?? this.createdAt,
  );
  ScanHistoryRow copyWithCompanion(ScanHistoryEntriesCompanion data) {
    return ScanHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      mode: data.mode.present ? data.mode.value : this.mode,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      parsedSummary: data.parsedSummary.present
          ? data.parsedSummary.value
          : this.parsedSummary,
      currencyCode: data.currencyCode.present
          ? data.currencyCode.value
          : this.currencyCode,
      denomination: data.denomination.present
          ? data.denomination.value
          : this.denomination,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryRow(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('rawText: $rawText, ')
          ..write('parsedSummary: $parsedSummary, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('denomination: $denomination, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mode,
    rawText,
    parsedSummary,
    currencyCode,
    denomination,
    confidence,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScanHistoryRow &&
          other.id == this.id &&
          other.mode == this.mode &&
          other.rawText == this.rawText &&
          other.parsedSummary == this.parsedSummary &&
          other.currencyCode == this.currencyCode &&
          other.denomination == this.denomination &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt);
}

class ScanHistoryEntriesCompanion extends UpdateCompanion<ScanHistoryRow> {
  final Value<int> id;
  final Value<String> mode;
  final Value<String?> rawText;
  final Value<String> parsedSummary;
  final Value<String?> currencyCode;
  final Value<int?> denomination;
  final Value<double> confidence;
  final Value<int> createdAt;
  const ScanHistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.mode = const Value.absent(),
    this.rawText = const Value.absent(),
    this.parsedSummary = const Value.absent(),
    this.currencyCode = const Value.absent(),
    this.denomination = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ScanHistoryEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String mode,
    this.rawText = const Value.absent(),
    required String parsedSummary,
    this.currencyCode = const Value.absent(),
    this.denomination = const Value.absent(),
    required double confidence,
    required int createdAt,
  }) : mode = Value(mode),
       parsedSummary = Value(parsedSummary),
       confidence = Value(confidence),
       createdAt = Value(createdAt);
  static Insertable<ScanHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? mode,
    Expression<String>? rawText,
    Expression<String>? parsedSummary,
    Expression<String>? currencyCode,
    Expression<int>? denomination,
    Expression<double>? confidence,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mode != null) 'mode': mode,
      if (rawText != null) 'raw_text': rawText,
      if (parsedSummary != null) 'parsed_summary': parsedSummary,
      if (currencyCode != null) 'currency_code': currencyCode,
      if (denomination != null) 'denomination': denomination,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ScanHistoryEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? mode,
    Value<String?>? rawText,
    Value<String>? parsedSummary,
    Value<String?>? currencyCode,
    Value<int?>? denomination,
    Value<double>? confidence,
    Value<int>? createdAt,
  }) {
    return ScanHistoryEntriesCompanion(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      rawText: rawText ?? this.rawText,
      parsedSummary: parsedSummary ?? this.parsedSummary,
      currencyCode: currencyCode ?? this.currencyCode,
      denomination: denomination ?? this.denomination,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (parsedSummary.present) {
      map['parsed_summary'] = Variable<String>(parsedSummary.value);
    }
    if (currencyCode.present) {
      map['currency_code'] = Variable<String>(currencyCode.value);
    }
    if (denomination.present) {
      map['denomination'] = Variable<int>(denomination.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScanHistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('mode: $mode, ')
          ..write('rawText: $rawText, ')
          ..write('parsedSummary: $parsedSummary, ')
          ..write('currencyCode: $currencyCode, ')
          ..write('denomination: $denomination, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavedMedicinesTable extends SavedMedicines
    with TableInfo<$SavedMedicinesTable, SavedMedicineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMedicinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _drugNameMeta = const VerificationMeta(
    'drugName',
  );
  @override
  late final GeneratedColumn<String> drugName = GeneratedColumn<String>(
    'drug_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosageMeta = const VerificationMeta('dosage');
  @override
  late final GeneratedColumn<String> dosage = GeneratedColumn<String>(
    'dosage',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDateMeta = const VerificationMeta(
    'expiryDate',
  );
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
    'expiry_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioNotePathMeta = const VerificationMeta(
    'audioNotePath',
  );
  @override
  late final GeneratedColumn<String> audioNotePath = GeneratedColumn<String>(
    'audio_note_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    drugName,
    dosage,
    expiryDate,
    notes,
    audioNotePath,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_medicines';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMedicineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('drug_name')) {
      context.handle(
        _drugNameMeta,
        drugName.isAcceptableOrUnknown(data['drug_name']!, _drugNameMeta),
      );
    } else if (isInserting) {
      context.missing(_drugNameMeta);
    }
    if (data.containsKey('dosage')) {
      context.handle(
        _dosageMeta,
        dosage.isAcceptableOrUnknown(data['dosage']!, _dosageMeta),
      );
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
        _expiryDateMeta,
        expiryDate.isAcceptableOrUnknown(data['expiry_date']!, _expiryDateMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('audio_note_path')) {
      context.handle(
        _audioNotePathMeta,
        audioNotePath.isAcceptableOrUnknown(
          data['audio_note_path']!,
          _audioNotePathMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMedicineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMedicineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      drugName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drug_name'],
      )!,
      dosage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosage'],
      ),
      expiryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiry_date'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      audioNotePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_note_path'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SavedMedicinesTable createAlias(String alias) {
    return $SavedMedicinesTable(attachedDatabase, alias);
  }
}

class SavedMedicineRow extends DataClass
    implements Insertable<SavedMedicineRow> {
  final int id;
  final String drugName;
  final String? dosage;
  final String? expiryDate;
  final String? notes;
  final String? audioNotePath;
  final int updatedAt;
  const SavedMedicineRow({
    required this.id,
    required this.drugName,
    this.dosage,
    this.expiryDate,
    this.notes,
    this.audioNotePath,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['drug_name'] = Variable<String>(drugName);
    if (!nullToAbsent || dosage != null) {
      map['dosage'] = Variable<String>(dosage);
    }
    if (!nullToAbsent || expiryDate != null) {
      map['expiry_date'] = Variable<String>(expiryDate);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || audioNotePath != null) {
      map['audio_note_path'] = Variable<String>(audioNotePath);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SavedMedicinesCompanion toCompanion(bool nullToAbsent) {
    return SavedMedicinesCompanion(
      id: Value(id),
      drugName: Value(drugName),
      dosage: dosage == null && nullToAbsent
          ? const Value.absent()
          : Value(dosage),
      expiryDate: expiryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDate),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      audioNotePath: audioNotePath == null && nullToAbsent
          ? const Value.absent()
          : Value(audioNotePath),
      updatedAt: Value(updatedAt),
    );
  }

  factory SavedMedicineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMedicineRow(
      id: serializer.fromJson<int>(json['id']),
      drugName: serializer.fromJson<String>(json['drugName']),
      dosage: serializer.fromJson<String?>(json['dosage']),
      expiryDate: serializer.fromJson<String?>(json['expiryDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      audioNotePath: serializer.fromJson<String?>(json['audioNotePath']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'drugName': serializer.toJson<String>(drugName),
      'dosage': serializer.toJson<String?>(dosage),
      'expiryDate': serializer.toJson<String?>(expiryDate),
      'notes': serializer.toJson<String?>(notes),
      'audioNotePath': serializer.toJson<String?>(audioNotePath),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SavedMedicineRow copyWith({
    int? id,
    String? drugName,
    Value<String?> dosage = const Value.absent(),
    Value<String?> expiryDate = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> audioNotePath = const Value.absent(),
    int? updatedAt,
  }) => SavedMedicineRow(
    id: id ?? this.id,
    drugName: drugName ?? this.drugName,
    dosage: dosage.present ? dosage.value : this.dosage,
    expiryDate: expiryDate.present ? expiryDate.value : this.expiryDate,
    notes: notes.present ? notes.value : this.notes,
    audioNotePath: audioNotePath.present
        ? audioNotePath.value
        : this.audioNotePath,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SavedMedicineRow copyWithCompanion(SavedMedicinesCompanion data) {
    return SavedMedicineRow(
      id: data.id.present ? data.id.value : this.id,
      drugName: data.drugName.present ? data.drugName.value : this.drugName,
      dosage: data.dosage.present ? data.dosage.value : this.dosage,
      expiryDate: data.expiryDate.present
          ? data.expiryDate.value
          : this.expiryDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      audioNotePath: data.audioNotePath.present
          ? data.audioNotePath.value
          : this.audioNotePath,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMedicineRow(')
          ..write('id: $id, ')
          ..write('drugName: $drugName, ')
          ..write('dosage: $dosage, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('notes: $notes, ')
          ..write('audioNotePath: $audioNotePath, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    drugName,
    dosage,
    expiryDate,
    notes,
    audioNotePath,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMedicineRow &&
          other.id == this.id &&
          other.drugName == this.drugName &&
          other.dosage == this.dosage &&
          other.expiryDate == this.expiryDate &&
          other.notes == this.notes &&
          other.audioNotePath == this.audioNotePath &&
          other.updatedAt == this.updatedAt);
}

class SavedMedicinesCompanion extends UpdateCompanion<SavedMedicineRow> {
  final Value<int> id;
  final Value<String> drugName;
  final Value<String?> dosage;
  final Value<String?> expiryDate;
  final Value<String?> notes;
  final Value<String?> audioNotePath;
  final Value<int> updatedAt;
  const SavedMedicinesCompanion({
    this.id = const Value.absent(),
    this.drugName = const Value.absent(),
    this.dosage = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.audioNotePath = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SavedMedicinesCompanion.insert({
    this.id = const Value.absent(),
    required String drugName,
    this.dosage = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.audioNotePath = const Value.absent(),
    required int updatedAt,
  }) : drugName = Value(drugName),
       updatedAt = Value(updatedAt);
  static Insertable<SavedMedicineRow> custom({
    Expression<int>? id,
    Expression<String>? drugName,
    Expression<String>? dosage,
    Expression<String>? expiryDate,
    Expression<String>? notes,
    Expression<String>? audioNotePath,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (drugName != null) 'drug_name': drugName,
      if (dosage != null) 'dosage': dosage,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (notes != null) 'notes': notes,
      if (audioNotePath != null) 'audio_note_path': audioNotePath,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SavedMedicinesCompanion copyWith({
    Value<int>? id,
    Value<String>? drugName,
    Value<String?>? dosage,
    Value<String?>? expiryDate,
    Value<String?>? notes,
    Value<String?>? audioNotePath,
    Value<int>? updatedAt,
  }) {
    return SavedMedicinesCompanion(
      id: id ?? this.id,
      drugName: drugName ?? this.drugName,
      dosage: dosage ?? this.dosage,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      audioNotePath: audioNotePath ?? this.audioNotePath,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (drugName.present) {
      map['drug_name'] = Variable<String>(drugName.value);
    }
    if (dosage.present) {
      map['dosage'] = Variable<String>(dosage.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (audioNotePath.present) {
      map['audio_note_path'] = Variable<String>(audioNotePath.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMedicinesCompanion(')
          ..write('id: $id, ')
          ..write('drugName: $drugName, ')
          ..write('dosage: $dosage, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('notes: $notes, ')
          ..write('audioNotePath: $audioNotePath, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $OfflinePacksTable extends OfflinePacks
    with TableInfo<$OfflinePacksTable, OfflinePackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflinePacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packIdMeta = const VerificationMeta('packId');
  @override
  late final GeneratedColumn<String> packId = GeneratedColumn<String>(
    'pack_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packTypeMeta = const VerificationMeta(
    'packType',
  );
  @override
  late final GeneratedColumn<String> packType = GeneratedColumn<String>(
    'pack_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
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
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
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
  static const VerificationMeta _installedAtMeta = const VerificationMeta(
    'installedAt',
  );
  @override
  late final GeneratedColumn<int> installedAt = GeneratedColumn<int>(
    'installed_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packId,
    packType,
    version,
    sha256,
    localPath,
    sizeBytes,
    installedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_packs';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflinePackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pack_id')) {
      context.handle(
        _packIdMeta,
        packId.isAcceptableOrUnknown(data['pack_id']!, _packIdMeta),
      );
    } else if (isInserting) {
      context.missing(_packIdMeta);
    }
    if (data.containsKey('pack_type')) {
      context.handle(
        _packTypeMeta,
        packType.isAcceptableOrUnknown(data['pack_type']!, _packTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_packTypeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('installed_at')) {
      context.handle(
        _installedAtMeta,
        installedAt.isAcceptableOrUnknown(
          data['installed_at']!,
          _installedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_installedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packId};
  @override
  OfflinePackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflinePackRow(
      packId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_id'],
      )!,
      packType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pack_type'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      installedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}installed_at'],
      )!,
    );
  }

  @override
  $OfflinePacksTable createAlias(String alias) {
    return $OfflinePacksTable(attachedDatabase, alias);
  }
}

class OfflinePackRow extends DataClass implements Insertable<OfflinePackRow> {
  final String packId;
  final String packType;
  final String version;
  final String sha256;
  final String localPath;
  final int sizeBytes;
  final int installedAt;
  const OfflinePackRow({
    required this.packId,
    required this.packType,
    required this.version,
    required this.sha256,
    required this.localPath,
    required this.sizeBytes,
    required this.installedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pack_id'] = Variable<String>(packId);
    map['pack_type'] = Variable<String>(packType);
    map['version'] = Variable<String>(version);
    map['sha256'] = Variable<String>(sha256);
    map['local_path'] = Variable<String>(localPath);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['installed_at'] = Variable<int>(installedAt);
    return map;
  }

  OfflinePacksCompanion toCompanion(bool nullToAbsent) {
    return OfflinePacksCompanion(
      packId: Value(packId),
      packType: Value(packType),
      version: Value(version),
      sha256: Value(sha256),
      localPath: Value(localPath),
      sizeBytes: Value(sizeBytes),
      installedAt: Value(installedAt),
    );
  }

  factory OfflinePackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflinePackRow(
      packId: serializer.fromJson<String>(json['packId']),
      packType: serializer.fromJson<String>(json['packType']),
      version: serializer.fromJson<String>(json['version']),
      sha256: serializer.fromJson<String>(json['sha256']),
      localPath: serializer.fromJson<String>(json['localPath']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      installedAt: serializer.fromJson<int>(json['installedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packId': serializer.toJson<String>(packId),
      'packType': serializer.toJson<String>(packType),
      'version': serializer.toJson<String>(version),
      'sha256': serializer.toJson<String>(sha256),
      'localPath': serializer.toJson<String>(localPath),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'installedAt': serializer.toJson<int>(installedAt),
    };
  }

  OfflinePackRow copyWith({
    String? packId,
    String? packType,
    String? version,
    String? sha256,
    String? localPath,
    int? sizeBytes,
    int? installedAt,
  }) => OfflinePackRow(
    packId: packId ?? this.packId,
    packType: packType ?? this.packType,
    version: version ?? this.version,
    sha256: sha256 ?? this.sha256,
    localPath: localPath ?? this.localPath,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    installedAt: installedAt ?? this.installedAt,
  );
  OfflinePackRow copyWithCompanion(OfflinePacksCompanion data) {
    return OfflinePackRow(
      packId: data.packId.present ? data.packId.value : this.packId,
      packType: data.packType.present ? data.packType.value : this.packType,
      version: data.version.present ? data.version.value : this.version,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      installedAt: data.installedAt.present
          ? data.installedAt.value
          : this.installedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflinePackRow(')
          ..write('packId: $packId, ')
          ..write('packType: $packType, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('localPath: $localPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('installedAt: $installedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packId,
    packType,
    version,
    sha256,
    localPath,
    sizeBytes,
    installedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflinePackRow &&
          other.packId == this.packId &&
          other.packType == this.packType &&
          other.version == this.version &&
          other.sha256 == this.sha256 &&
          other.localPath == this.localPath &&
          other.sizeBytes == this.sizeBytes &&
          other.installedAt == this.installedAt);
}

class OfflinePacksCompanion extends UpdateCompanion<OfflinePackRow> {
  final Value<String> packId;
  final Value<String> packType;
  final Value<String> version;
  final Value<String> sha256;
  final Value<String> localPath;
  final Value<int> sizeBytes;
  final Value<int> installedAt;
  final Value<int> rowid;
  const OfflinePacksCompanion({
    this.packId = const Value.absent(),
    this.packType = const Value.absent(),
    this.version = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.localPath = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.installedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflinePacksCompanion.insert({
    required String packId,
    required String packType,
    required String version,
    required String sha256,
    required String localPath,
    required int sizeBytes,
    required int installedAt,
    this.rowid = const Value.absent(),
  }) : packId = Value(packId),
       packType = Value(packType),
       version = Value(version),
       sha256 = Value(sha256),
       localPath = Value(localPath),
       sizeBytes = Value(sizeBytes),
       installedAt = Value(installedAt);
  static Insertable<OfflinePackRow> custom({
    Expression<String>? packId,
    Expression<String>? packType,
    Expression<String>? version,
    Expression<String>? sha256,
    Expression<String>? localPath,
    Expression<int>? sizeBytes,
    Expression<int>? installedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packId != null) 'pack_id': packId,
      if (packType != null) 'pack_type': packType,
      if (version != null) 'version': version,
      if (sha256 != null) 'sha256': sha256,
      if (localPath != null) 'local_path': localPath,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (installedAt != null) 'installed_at': installedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflinePacksCompanion copyWith({
    Value<String>? packId,
    Value<String>? packType,
    Value<String>? version,
    Value<String>? sha256,
    Value<String>? localPath,
    Value<int>? sizeBytes,
    Value<int>? installedAt,
    Value<int>? rowid,
  }) {
    return OfflinePacksCompanion(
      packId: packId ?? this.packId,
      packType: packType ?? this.packType,
      version: version ?? this.version,
      sha256: sha256 ?? this.sha256,
      localPath: localPath ?? this.localPath,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      installedAt: installedAt ?? this.installedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packId.present) {
      map['pack_id'] = Variable<String>(packId.value);
    }
    if (packType.present) {
      map['pack_type'] = Variable<String>(packType.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (installedAt.present) {
      map['installed_at'] = Variable<int>(installedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflinePacksCompanion(')
          ..write('packId: $packId, ')
          ..write('packType: $packType, ')
          ..write('version: $version, ')
          ..write('sha256: $sha256, ')
          ..write('localPath: $localPath, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('installedAt: $installedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ScanHistoryEntriesTable scanHistoryEntries =
      $ScanHistoryEntriesTable(this);
  late final $SavedMedicinesTable savedMedicines = $SavedMedicinesTable(this);
  late final $OfflinePacksTable offlinePacks = $OfflinePacksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    scanHistoryEntries,
    savedMedicines,
    offlinePacks,
  ];
}

typedef $$ScanHistoryEntriesTableCreateCompanionBuilder =
    ScanHistoryEntriesCompanion Function({
      Value<int> id,
      required String mode,
      Value<String?> rawText,
      required String parsedSummary,
      Value<String?> currencyCode,
      Value<int?> denomination,
      required double confidence,
      required int createdAt,
    });
typedef $$ScanHistoryEntriesTableUpdateCompanionBuilder =
    ScanHistoryEntriesCompanion Function({
      Value<int> id,
      Value<String> mode,
      Value<String?> rawText,
      Value<String> parsedSummary,
      Value<String?> currencyCode,
      Value<int?> denomination,
      Value<double> confidence,
      Value<int> createdAt,
    });

class $$ScanHistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ScanHistoryEntriesTable> {
  $$ScanHistoryEntriesTableFilterComposer({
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

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parsedSummary => $composableBuilder(
    column: $table.parsedSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get denomination => $composableBuilder(
    column: $table.denomination,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScanHistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScanHistoryEntriesTable> {
  $$ScanHistoryEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parsedSummary => $composableBuilder(
    column: $table.parsedSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get denomination => $composableBuilder(
    column: $table.denomination,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScanHistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScanHistoryEntriesTable> {
  $$ScanHistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get parsedSummary => $composableBuilder(
    column: $table.parsedSummary,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currencyCode => $composableBuilder(
    column: $table.currencyCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get denomination => $composableBuilder(
    column: $table.denomination,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ScanHistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScanHistoryEntriesTable,
          ScanHistoryRow,
          $$ScanHistoryEntriesTableFilterComposer,
          $$ScanHistoryEntriesTableOrderingComposer,
          $$ScanHistoryEntriesTableAnnotationComposer,
          $$ScanHistoryEntriesTableCreateCompanionBuilder,
          $$ScanHistoryEntriesTableUpdateCompanionBuilder,
          (
            ScanHistoryRow,
            BaseReferences<
              _$AppDatabase,
              $ScanHistoryEntriesTable,
              ScanHistoryRow
            >,
          ),
          ScanHistoryRow,
          PrefetchHooks Function()
        > {
  $$ScanHistoryEntriesTableTableManager(
    _$AppDatabase db,
    $ScanHistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScanHistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScanHistoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScanHistoryEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> rawText = const Value.absent(),
                Value<String> parsedSummary = const Value.absent(),
                Value<String?> currencyCode = const Value.absent(),
                Value<int?> denomination = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => ScanHistoryEntriesCompanion(
                id: id,
                mode: mode,
                rawText: rawText,
                parsedSummary: parsedSummary,
                currencyCode: currencyCode,
                denomination: denomination,
                confidence: confidence,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String mode,
                Value<String?> rawText = const Value.absent(),
                required String parsedSummary,
                Value<String?> currencyCode = const Value.absent(),
                Value<int?> denomination = const Value.absent(),
                required double confidence,
                required int createdAt,
              }) => ScanHistoryEntriesCompanion.insert(
                id: id,
                mode: mode,
                rawText: rawText,
                parsedSummary: parsedSummary,
                currencyCode: currencyCode,
                denomination: denomination,
                confidence: confidence,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScanHistoryEntriesTable, ScanHistoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScanHistoryEntriesTable,
                    ScanHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScanHistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScanHistoryEntriesTable,
      ScanHistoryRow,
      $$ScanHistoryEntriesTableFilterComposer,
      $$ScanHistoryEntriesTableOrderingComposer,
      $$ScanHistoryEntriesTableAnnotationComposer,
      $$ScanHistoryEntriesTableCreateCompanionBuilder,
      $$ScanHistoryEntriesTableUpdateCompanionBuilder,
      (
        ScanHistoryRow,
        BaseReferences<_$AppDatabase, $ScanHistoryEntriesTable, ScanHistoryRow>,
      ),
      ScanHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$SavedMedicinesTableCreateCompanionBuilder =
    SavedMedicinesCompanion Function({
      Value<int> id,
      required String drugName,
      Value<String?> dosage,
      Value<String?> expiryDate,
      Value<String?> notes,
      Value<String?> audioNotePath,
      required int updatedAt,
    });
typedef $$SavedMedicinesTableUpdateCompanionBuilder =
    SavedMedicinesCompanion Function({
      Value<int> id,
      Value<String> drugName,
      Value<String?> dosage,
      Value<String?> expiryDate,
      Value<String?> notes,
      Value<String?> audioNotePath,
      Value<int> updatedAt,
    });

class $$SavedMedicinesTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMedicinesTable> {
  $$SavedMedicinesTableFilterComposer({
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

  ColumnFilters<String> get drugName => $composableBuilder(
    column: $table.drugName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosage => $composableBuilder(
    column: $table.dosage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioNotePath => $composableBuilder(
    column: $table.audioNotePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedMedicinesTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMedicinesTable> {
  $$SavedMedicinesTableOrderingComposer({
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

  ColumnOrderings<String> get drugName => $composableBuilder(
    column: $table.drugName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosage => $composableBuilder(
    column: $table.dosage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioNotePath => $composableBuilder(
    column: $table.audioNotePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedMedicinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMedicinesTable> {
  $$SavedMedicinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get drugName =>
      $composableBuilder(column: $table.drugName, builder: (column) => column);

  GeneratedColumn<String> get dosage =>
      $composableBuilder(column: $table.dosage, builder: (column) => column);

  GeneratedColumn<String> get expiryDate => $composableBuilder(
    column: $table.expiryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get audioNotePath => $composableBuilder(
    column: $table.audioNotePath,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SavedMedicinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMedicinesTable,
          SavedMedicineRow,
          $$SavedMedicinesTableFilterComposer,
          $$SavedMedicinesTableOrderingComposer,
          $$SavedMedicinesTableAnnotationComposer,
          $$SavedMedicinesTableCreateCompanionBuilder,
          $$SavedMedicinesTableUpdateCompanionBuilder,
          (
            SavedMedicineRow,
            BaseReferences<
              _$AppDatabase,
              $SavedMedicinesTable,
              SavedMedicineRow
            >,
          ),
          SavedMedicineRow,
          PrefetchHooks Function()
        > {
  $$SavedMedicinesTableTableManager(
    _$AppDatabase db,
    $SavedMedicinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMedicinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMedicinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMedicinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> drugName = const Value.absent(),
                Value<String?> dosage = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> audioNotePath = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => SavedMedicinesCompanion(
                id: id,
                drugName: drugName,
                dosage: dosage,
                expiryDate: expiryDate,
                notes: notes,
                audioNotePath: audioNotePath,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String drugName,
                Value<String?> dosage = const Value.absent(),
                Value<String?> expiryDate = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> audioNotePath = const Value.absent(),
                required int updatedAt,
              }) => SavedMedicinesCompanion.insert(
                id: id,
                drugName: drugName,
                dosage: dosage,
                expiryDate: expiryDate,
                notes: notes,
                audioNotePath: audioNotePath,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMedicinesTable, SavedMedicineRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedMedicinesTable,
                    SavedMedicineRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedMedicinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMedicinesTable,
      SavedMedicineRow,
      $$SavedMedicinesTableFilterComposer,
      $$SavedMedicinesTableOrderingComposer,
      $$SavedMedicinesTableAnnotationComposer,
      $$SavedMedicinesTableCreateCompanionBuilder,
      $$SavedMedicinesTableUpdateCompanionBuilder,
      (
        SavedMedicineRow,
        BaseReferences<_$AppDatabase, $SavedMedicinesTable, SavedMedicineRow>,
      ),
      SavedMedicineRow,
      PrefetchHooks Function()
    >;
typedef $$OfflinePacksTableCreateCompanionBuilder =
    OfflinePacksCompanion Function({
      required String packId,
      required String packType,
      required String version,
      required String sha256,
      required String localPath,
      required int sizeBytes,
      required int installedAt,
      Value<int> rowid,
    });
typedef $$OfflinePacksTableUpdateCompanionBuilder =
    OfflinePacksCompanion Function({
      Value<String> packId,
      Value<String> packType,
      Value<String> version,
      Value<String> sha256,
      Value<String> localPath,
      Value<int> sizeBytes,
      Value<int> installedAt,
      Value<int> rowid,
    });

class $$OfflinePacksTableFilterComposer
    extends Composer<_$AppDatabase, $OfflinePacksTable> {
  $$OfflinePacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packType => $composableBuilder(
    column: $table.packType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflinePacksTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflinePacksTable> {
  $$OfflinePacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packId => $composableBuilder(
    column: $table.packId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packType => $composableBuilder(
    column: $table.packType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflinePacksTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflinePacksTable> {
  $$OfflinePacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packId =>
      $composableBuilder(column: $table.packId, builder: (column) => column);

  GeneratedColumn<String> get packType =>
      $composableBuilder(column: $table.packType, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get installedAt => $composableBuilder(
    column: $table.installedAt,
    builder: (column) => column,
  );
}

class $$OfflinePacksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflinePacksTable,
          OfflinePackRow,
          $$OfflinePacksTableFilterComposer,
          $$OfflinePacksTableOrderingComposer,
          $$OfflinePacksTableAnnotationComposer,
          $$OfflinePacksTableCreateCompanionBuilder,
          $$OfflinePacksTableUpdateCompanionBuilder,
          (
            OfflinePackRow,
            BaseReferences<_$AppDatabase, $OfflinePacksTable, OfflinePackRow>,
          ),
          OfflinePackRow,
          PrefetchHooks Function()
        > {
  $$OfflinePacksTableTableManager(_$AppDatabase db, $OfflinePacksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflinePacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflinePacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflinePacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packId = const Value.absent(),
                Value<String> packType = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> installedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflinePacksCompanion(
                packId: packId,
                packType: packType,
                version: version,
                sha256: sha256,
                localPath: localPath,
                sizeBytes: sizeBytes,
                installedAt: installedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packId,
                required String packType,
                required String version,
                required String sha256,
                required String localPath,
                required int sizeBytes,
                required int installedAt,
                Value<int> rowid = const Value.absent(),
              }) => OfflinePacksCompanion.insert(
                packId: packId,
                packType: packType,
                version: version,
                sha256: sha256,
                localPath: localPath,
                sizeBytes: sizeBytes,
                installedAt: installedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflinePacksTable, OfflinePackRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflinePacksTable,
                    OfflinePackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflinePacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflinePacksTable,
      OfflinePackRow,
      $$OfflinePacksTableFilterComposer,
      $$OfflinePacksTableOrderingComposer,
      $$OfflinePacksTableAnnotationComposer,
      $$OfflinePacksTableCreateCompanionBuilder,
      $$OfflinePacksTableUpdateCompanionBuilder,
      (
        OfflinePackRow,
        BaseReferences<_$AppDatabase, $OfflinePacksTable, OfflinePackRow>,
      ),
      OfflinePackRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ScanHistoryEntriesTableTableManager get scanHistoryEntries =>
      $$ScanHistoryEntriesTableTableManager(_db, _db.scanHistoryEntries);
  $$SavedMedicinesTableTableManager get savedMedicines =>
      $$SavedMedicinesTableTableManager(_db, _db.savedMedicines);
  $$OfflinePacksTableTableManager get offlinePacks =>
      $$OfflinePacksTableTableManager(_db, _db.offlinePacks);
}
