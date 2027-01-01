import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import 'data/repositories/drift_history_repository.dart';
import 'domain/entities/offline_pack.dart';
import 'domain/entities/saved_medicine.dart';
import 'domain/entities/scan_record.dart';
import 'domain/repositories/history_repository.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return DriftHistoryRepository(ref.watch(appDatabaseProvider));
});

final recentScansProvider = StreamProvider<List<ScanRecord>>((ref) {
  return ref.watch(historyRepositoryProvider).watchRecentScans();
});

final savedMedicinesProvider = StreamProvider<List<SavedMedicine>>((ref) {
  return ref.watch(historyRepositoryProvider).watchSavedMedicines();
});

final offlinePacksProvider = StreamProvider<List<OfflinePack>>((ref) {
  return ref.watch(historyRepositoryProvider).watchOfflinePacks();
});
