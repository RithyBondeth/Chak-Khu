import '../entities/offline_pack.dart';
import '../entities/saved_medicine.dart';
import '../entities/scan_record.dart';

abstract interface class HistoryRepository {
  Stream<List<ScanRecord>> watchRecentScans({int limit = 50});

  Future<int> recordScan({
    required ScanMode mode,
    required String parsedSummary,
    required double confidence,
    String? rawText,
    String? currencyCode,
    int? denomination,
    DateTime? createdAt,
  });

  Future<void> deleteScan(int id);

  Future<void> clearScans();

  Stream<List<SavedMedicine>> watchSavedMedicines();

  Future<int> saveMedicine({
    required String drugName,
    String? dosage,
    String? expiryDate,
    String? notes,
    String? audioNotePath,
    DateTime? updatedAt,
  });

  Future<void> deleteSavedMedicine(int id);

  Stream<List<OfflinePack>> watchOfflinePacks();

  Future<void> upsertOfflinePack(OfflinePack pack);

  Future<void> removeOfflinePack(String packId);
}
