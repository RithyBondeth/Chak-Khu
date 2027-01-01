import 'dart:async';

import 'package:chak_khu_mobile/features/history/domain/entities/offline_pack.dart';
import 'package:chak_khu_mobile/features/history/domain/entities/saved_medicine.dart';
import 'package:chak_khu_mobile/features/history/domain/entities/scan_record.dart';
import 'package:chak_khu_mobile/features/history/domain/repositories/history_repository.dart';

/// Pure-Dart in-memory [HistoryRepository] for deterministic widget tests
/// running inside Flutter's `FakeAsync` zone.
class InMemoryHistoryRepository implements HistoryRepository {
  final List<ScanRecord> _scans = [];
  final List<SavedMedicine> _medicines = [];
  final Map<String, OfflinePack> _packs = {};
  int _nextScanId = 1;
  int _nextMedicineId = 1;

  final _scansController = StreamController<List<ScanRecord>>.broadcast();
  final _medicinesController =
      StreamController<List<SavedMedicine>>.broadcast();
  final _packsController = StreamController<List<OfflinePack>>.broadcast();

  void dispose() {
    unawaited(_scansController.close());
    unawaited(_medicinesController.close());
    unawaited(_packsController.close());
  }

  List<ScanRecord> _sortedScans(int limit) {
    final sorted = [..._scans]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }

  List<SavedMedicine> _sortedMedicines() {
    return [..._medicines]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  List<OfflinePack> _sortedPacks() {
    return _packs.values.toList()..sort((a, b) => a.packId.compareTo(b.packId));
  }

  @override
  Stream<List<ScanRecord>> watchRecentScans({int limit = 50}) async* {
    yield _sortedScans(limit);
    await for (final _ in _scansController.stream) {
      yield _sortedScans(limit);
    }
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
  }) async {
    final id = _nextScanId++;
    _scans.add(
      ScanRecord(
        id: id,
        mode: mode,
        rawText: rawText,
        parsedSummary: parsedSummary,
        currencyCode: currencyCode,
        denomination: denomination,
        confidence: confidence,
        createdAt: createdAt ?? DateTime.now(),
      ),
    );
    _scansController.add(_sortedScans(50));
    return id;
  }

  @override
  Future<void> deleteScan(int id) async {
    _scans.removeWhere((item) => item.id == id);
    _scansController.add(_sortedScans(50));
  }

  @override
  Future<void> clearScans() async {
    _scans.clear();
    _scansController.add(const []);
  }

  @override
  Stream<List<SavedMedicine>> watchSavedMedicines() async* {
    yield _sortedMedicines();
    await for (final _ in _medicinesController.stream) {
      yield _sortedMedicines();
    }
  }

  @override
  Future<int> saveMedicine({
    required String drugName,
    String? dosage,
    String? expiryDate,
    String? notes,
    String? audioNotePath,
    DateTime? updatedAt,
  }) async {
    final id = _nextMedicineId++;
    _medicines.add(
      SavedMedicine(
        id: id,
        drugName: drugName,
        dosage: dosage,
        expiryDate: expiryDate,
        notes: notes,
        audioNotePath: audioNotePath,
        updatedAt: updatedAt ?? DateTime.now(),
      ),
    );
    _medicinesController.add(_sortedMedicines());
    return id;
  }

  @override
  Future<void> deleteSavedMedicine(int id) async {
    _medicines.removeWhere((item) => item.id == id);
    _medicinesController.add(_sortedMedicines());
  }

  @override
  Stream<List<OfflinePack>> watchOfflinePacks() async* {
    yield _sortedPacks();
    await for (final _ in _packsController.stream) {
      yield _sortedPacks();
    }
  }

  @override
  Future<void> upsertOfflinePack(OfflinePack pack) async {
    _packs[pack.packId] = pack;
    _packsController.add(_sortedPacks());
  }

  @override
  Future<void> removeOfflinePack(String packId) async {
    _packs.remove(packId);
    _packsController.add(_sortedPacks());
  }
}
