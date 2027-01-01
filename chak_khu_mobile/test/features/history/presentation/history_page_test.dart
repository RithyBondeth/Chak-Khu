import 'dart:typed_data';

import 'package:chak_khu_mobile/core/accessibility/haptic_service.dart';
import 'package:chak_khu_mobile/core/accessibility/semantics_announcer.dart';
import 'package:chak_khu_mobile/core/theme/app_theme.dart';
import 'package:chak_khu_mobile/features/history/domain/entities/offline_pack.dart';
import 'package:chak_khu_mobile/features/history/domain/entities/scan_record.dart';
import 'package:chak_khu_mobile/features/history/history_dependencies.dart';
import 'package:chak_khu_mobile/features/history/presentation/history_page.dart';
import 'package:chak_khu_mobile/features/medicine/data/ocr/on_device_ocr_engine.dart';
import 'package:chak_khu_mobile/features/medicine/medicine_dependencies.dart';
import 'package:chak_khu_mobile/features/medicine/presentation/medicine_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/in_memory_history_repository.dart';

class _FakeHapticDriver implements HapticDriver {
  @override
  Future<void> playPattern(List<int> patternMs) async {}
}

class _FakeAnnouncer implements SemanticsAnnouncer {
  final List<String> announcements = [];

  @override
  Future<void> announce(BuildContext context, String message) async {
    announcements.add(message);
  }
}

class _FakeOcrEngine implements OnDeviceOcrEngine {
  const _FakeOcrEngine(this._extraction);

  final OcrExtraction _extraction;

  @override
  Future<OcrExtraction> extractText(Uint8List imageBytes) async => _extraction;
}

void main() {
  group('HistoryPage', () {
    testWidgets('displays scans, saved medicines, and packs reactively', (
      tester,
    ) async {
      final repo = InMemoryHistoryRepository();
      addTearDown(repo.dispose);
      final announcer = _FakeAnnouncer();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historyRepositoryProvider.overrideWithValue(repo),
            hapticServiceProvider.overrideWithValue(
              HapticService(driver: _FakeHapticDriver()),
            ),
            semanticsAnnouncerProvider.overrideWithValue(announcer),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const Scaffold(body: HistoryPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No scans saved yet'), findsOneWidget);

      await repo.recordScan(
        mode: ScanMode.currency,
        parsedSummary: '20,000 ៛',
        currencyCode: 'KHR',
        denomination: 20000,
        confidence: 0.95,
      );
      await repo.saveMedicine(
        drugName: 'Amoxicillin',
        dosage: '500 mg',
        expiryDate: 'EXP 09/2028',
      );
      await repo.upsertOfflinePack(
        OfflinePack(
          packId: 'tts-khm-mms-int8',
          packType: OfflinePackType.ttsVoice,
          version: '1.0.0',
          sha256: 'deadbeef',
          localPath: '/packs/khm',
          sizeBytes: 28 * 1024 * 1024,
          installedAt: DateTime.utc(2027, 1, 1),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('20,000 ៛'), findsOneWidget);
      await tester.tap(find.text('20,000 ៛'));
      await tester.pump();
      expect(announcer.announcements.last, contains('20,000 ៛'));

      await tester.tap(find.text('Medicines (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Amoxicillin'), findsOneWidget);

      await tester.tap(find.text('Packs (1)'));
      await tester.pumpAndSettle();
      expect(find.text('tts-khm-mms-int8'), findsOneWidget);
    });

    testWidgets(
      'MedicinePage Save persists to both scan_history and saved_medicines',
      (tester) async {
        final repo = InMemoryHistoryRepository();
        addTearDown(repo.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              historyRepositoryProvider.overrideWithValue(repo),
              hapticServiceProvider.overrideWithValue(
                HapticService(driver: _FakeHapticDriver()),
              ),
              semanticsAnnouncerProvider.overrideWithValue(_FakeAnnouncer()),
              onDeviceOcrEngineProvider.overrideWithValue(
                const _FakeOcrEngine(
                  OcrExtraction(
                    rawText: 'Ibuprofen\n400 mg\nEXP 10/2028',
                    meanConfidence: 0.94,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: Scaffold(body: MedicinePage(now: DateTime(2027, 1, 1))),
            ),
          ),
        );

        await tester.tap(find.text('Scan Label · ស្កេនស្លាក'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        final scans = await repo.watchRecentScans().first;
        final saved = await repo.watchSavedMedicines().first;

        expect(scans, hasLength(1));
        expect(scans.single.parsedSummary, 'Ibuprofen · 400 mg');
        expect(saved, hasLength(1));
        expect(saved.single.drugName, 'Ibuprofen');
      },
    );
  });
}
