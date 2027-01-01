import 'package:chak_khu_mobile/core/database/app_database.dart';
import 'package:chak_khu_mobile/features/history/data/repositories/drift_history_repository.dart';
import 'package:chak_khu_mobile/features/history/domain/entities/offline_pack.dart';
import 'package:chak_khu_mobile/features/history/domain/entities/scan_record.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftHistoryRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftHistoryRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftHistoryRepository', () {
    test('records, watches newest-first, deletes, and clears scans', () async {
      final t1 = DateTime.utc(2027, 1, 1, 10, 0);
      final t2 = DateTime.utc(2027, 1, 1, 10, 5);

      final id1 = await repository.recordScan(
        mode: ScanMode.currency,
        parsedSummary: '50,000 ៛',
        currencyCode: 'KHR',
        denomination: 50000,
        confidence: 0.96,
        createdAt: t1,
      );
      await repository.recordScan(
        mode: ScanMode.medicineLabel,
        parsedSummary: 'Paracetamol · 500 mg',
        rawText: 'Paracetamol\n500 mg\nEXP 08/2027',
        confidence: 0.91,
        createdAt: t2,
      );

      final scans = await repository.watchRecentScans().first;
      expect(scans, hasLength(2));
      expect(scans.first.mode, ScanMode.medicineLabel);
      expect(scans.last.currencyCode, 'KHR');
      expect(scans.last.denomination, 50000);

      await repository.deleteScan(id1);
      expect(await repository.watchRecentScans().first, hasLength(1));

      await repository.clearScans();
      expect(await repository.watchRecentScans().first, isEmpty);
    });

    test('saves, watches, and deletes saved medicines', () async {
      final id = await repository.saveMedicine(
        drugName: 'Paracetamol',
        dosage: '500 mg',
        expiryDate: 'EXP 08/2027',
        notes: 'Take after meals',
        updatedAt: DateTime.utc(2027, 1, 1, 12, 0),
      );

      final saved = await repository.watchSavedMedicines().first;
      expect(saved, hasLength(1));
      expect(saved.single.drugName, 'Paracetamol');
      expect(saved.single.dosageLabel, '500 mg');
      expect(saved.single.expiryLabel, 'EXP 08/2027');

      await repository.deleteSavedMedicine(id);
      expect(await repository.watchSavedMedicines().first, isEmpty);
    });

    test('upserts and removes offline packs in registry', () async {
      final pack = OfflinePack(
        packId: 'tts-khm-mms-int8',
        packType: OfflinePackType.ttsVoice,
        version: '1.0.0',
        sha256: 'abc123',
        localPath: '/packs/mms-khm',
        sizeBytes: 28 * 1024 * 1024,
        installedAt: DateTime.utc(2027, 1, 1),
      );

      await repository.upsertOfflinePack(pack);
      var packs = await repository.watchOfflinePacks().first;
      expect(packs, hasLength(1));
      expect(packs.single.formattedSize, '28.0 MB');

      await repository.upsertOfflinePack(
        OfflinePack(
          packId: 'tts-khm-mms-int8',
          packType: OfflinePackType.ttsVoice,
          version: '1.1.0',
          sha256: 'def456',
          localPath: '/packs/mms-khm-v1.1',
          sizeBytes: 29 * 1024 * 1024,
          installedAt: DateTime.utc(2027, 1, 2),
        ),
      );
      packs = await repository.watchOfflinePacks().first;
      expect(packs, hasLength(1));
      expect(packs.single.version, '1.1.0');

      await repository.removeOfflinePack('tts-khm-mms-int8');
      expect(await repository.watchOfflinePacks().first, isEmpty);
    });
  });
}
