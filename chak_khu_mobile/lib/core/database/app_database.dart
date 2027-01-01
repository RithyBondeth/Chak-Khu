import 'package:drift/drift.dart';

import 'database_connection.dart';

part 'app_database.g.dart';

@DataClassName('ScanHistoryRow')
class ScanHistoryEntries extends Table {
  @override
  String get tableName => 'scan_history';

  @override
  List<String> get customConstraints => const [
    "CHECK(mode IN ('CURRENCY', 'MEDICINE_LABEL'))",
    "CHECK(currency_code IS NULL OR currency_code IN ('KHR', 'USD'))",
  ];

  IntColumn get id => integer().autoIncrement()();
  TextColumn get mode => text()();
  TextColumn get rawText => text().nullable()();
  TextColumn get parsedSummary => text()();
  TextColumn get currencyCode => text().nullable()();
  IntColumn get denomination => integer().nullable()();
  RealColumn get confidence => real()();
  IntColumn get createdAt => integer()();
}

@DataClassName('SavedMedicineRow')
class SavedMedicines extends Table {
  @override
  String get tableName => 'saved_medicines';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get drugName => text()();
  TextColumn get dosage => text().nullable()();
  TextColumn get expiryDate => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get audioNotePath => text().nullable()();
  IntColumn get updatedAt => integer()();
}

@DataClassName('OfflinePackRow')
class OfflinePacks extends Table {
  @override
  String get tableName => 'offline_packs';

  @override
  List<String> get customConstraints => const [
    "CHECK(pack_type IN ('TTS_VOICE', 'CURRENCY_EXPANSION', 'OCR_LANG'))",
  ];

  TextColumn get packId => text()();
  TextColumn get packType => text()();
  TextColumn get version => text()();
  TextColumn get sha256 => text()();
  TextColumn get localPath => text()();
  IntColumn get sizeBytes => integer()();
  IntColumn get installedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {packId};
}

@DriftDatabase(tables: [ScanHistoryEntries, SavedMedicines, OfflinePacks])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? openLocalDatabaseConnection());

  @override
  int get schemaVersion => 1;
}
