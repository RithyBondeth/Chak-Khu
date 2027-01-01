import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/offline_pack.dart';
import '../../domain/entities/saved_medicine.dart';
import '../../domain/entities/scan_record.dart';
import '../../domain/repositories/history_repository.dart';

class DriftHistoryRepository implements HistoryRepository {
  const DriftHistoryRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<ScanRecord>> watchRecentScans({int limit = 50}) {
    final query = _database.select(_database.scanHistoryEntries)
      ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
      ..limit(limit);
    return query.watch().map((rows) => rows.map(_mapScanRow).toList());
  }

  @override
  Future<int> recordScan({
    required ScanMode mode,
    required String parsedSummary,
    required double confidence,
    String? rawText,
    String? currencyCode,
    int? denomination,
    DateTime? createdAt,
  }) {
    final timestamp = (createdAt ?? DateTime.now()).millisecondsSinceEpoch;
    return _database
        .into(_database.scanHistoryEntries)
        .insert(
          ScanHistoryEntriesCompanion.insert(
            mode: _encodeScanMode(mode),
            rawText: Value(rawText),
            parsedSummary: parsedSummary,
            currencyCode: Value(currencyCode),
            denomination: Value(denomination),
            confidence: confidence,
            createdAt: timestamp,
          ),
        );
  }

  @override
  Future<void> deleteScan(int id) {
    return (_database.delete(
      _database.scanHistoryEntries,
    )..where((table) => table.id.equals(id))).go();
  }

  @override
  Future<void> clearScans() {
    return _database.delete(_database.scanHistoryEntries).go();
  }

  @override
  Stream<List<SavedMedicine>> watchSavedMedicines() {
    final query = _database.select(_database.savedMedicines)
      ..orderBy([(table) => OrderingTerm.desc(table.updatedAt)]);
    return query.watch().map((rows) => rows.map(_mapMedicineRow).toList());
  }

  @override
  Future<int> saveMedicine({
    required String drugName,
    String? dosage,
    String? expiryDate,
    String? notes,
    String? audioNotePath,
    DateTime? updatedAt,
  }) {
    final timestamp = (updatedAt ?? DateTime.now()).millisecondsSinceEpoch;
    return _database
        .into(_database.savedMedicines)
        .insert(
          SavedMedicinesCompanion.insert(
            drugName: drugName,
            dosage: Value(dosage),
            expiryDate: Value(expiryDate),
            notes: Value(notes),
            audioNotePath: Value(audioNotePath),
            updatedAt: timestamp,
          ),
        );
  }

  @override
  Future<void> deleteSavedMedicine(int id) {
    return (_database.delete(
      _database.savedMedicines,
    )..where((table) => table.id.equals(id))).go();
  }

  @override
  Stream<List<OfflinePack>> watchOfflinePacks() {
    final query = _database.select(_database.offlinePacks)
      ..orderBy([(table) => OrderingTerm.asc(table.packId)]);
    return query.watch().map((rows) => rows.map(_mapPackRow).toList());
  }

  @override
  Future<void> upsertOfflinePack(OfflinePack pack) {
    return _database
        .into(_database.offlinePacks)
        .insertOnConflictUpdate(
          OfflinePacksCompanion.insert(
            packId: pack.packId,
            packType: _encodePackType(pack.packType),
            version: pack.version,
            sha256: pack.sha256,
            localPath: pack.localPath,
            sizeBytes: pack.sizeBytes,
            installedAt: pack.installedAt.millisecondsSinceEpoch,
          ),
        );
  }

  @override
  Future<void> removeOfflinePack(String packId) {
    return (_database.delete(
      _database.offlinePacks,
    )..where((table) => table.packId.equals(packId))).go();
  }

  ScanRecord _mapScanRow(ScanHistoryRow row) {
    return ScanRecord(
      id: row.id,
      mode: _decodeScanMode(row.mode),
      rawText: row.rawText,
      parsedSummary: row.parsedSummary,
      currencyCode: row.currencyCode,
      denomination: row.denomination,
      confidence: row.confidence,
      createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
    );
  }

  SavedMedicine _mapMedicineRow(SavedMedicineRow row) {
    return SavedMedicine(
      id: row.id,
      drugName: row.drugName,
      dosage: row.dosage,
      expiryDate: row.expiryDate,
      notes: row.notes,
      audioNotePath: row.audioNotePath,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(row.updatedAt),
    );
  }

  OfflinePack _mapPackRow(OfflinePackRow row) {
    return OfflinePack(
      packId: row.packId,
      packType: _decodePackType(row.packType),
      version: row.version,
      sha256: row.sha256,
      localPath: row.localPath,
      sizeBytes: row.sizeBytes,
      installedAt: DateTime.fromMillisecondsSinceEpoch(row.installedAt),
    );
  }

  static String _encodeScanMode(ScanMode mode) => switch (mode) {
    ScanMode.currency => 'CURRENCY',
    ScanMode.medicineLabel => 'MEDICINE_LABEL',
  };

  static ScanMode _decodeScanMode(String raw) => switch (raw) {
    'CURRENCY' => ScanMode.currency,
    'MEDICINE_LABEL' => ScanMode.medicineLabel,
    _ => ScanMode.medicineLabel,
  };

  static String _encodePackType(OfflinePackType type) => switch (type) {
    OfflinePackType.ttsVoice => 'TTS_VOICE',
    OfflinePackType.currencyExpansion => 'CURRENCY_EXPANSION',
    OfflinePackType.ocrLang => 'OCR_LANG',
  };

  static OfflinePackType _decodePackType(String raw) => switch (raw) {
    'TTS_VOICE' => OfflinePackType.ttsVoice,
    'CURRENCY_EXPANSION' => OfflinePackType.currencyExpansion,
    'OCR_LANG' => OfflinePackType.ocrLang,
    _ => OfflinePackType.ttsVoice,
  };
}
