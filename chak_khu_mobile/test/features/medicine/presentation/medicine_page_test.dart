import 'dart:typed_data';

import 'package:chak_khu_mobile/core/accessibility/haptic_service.dart';
import 'package:chak_khu_mobile/core/accessibility/semantics_announcer.dart';
import 'package:chak_khu_mobile/core/theme/app_theme.dart';
import 'package:chak_khu_mobile/features/medicine/data/ocr/on_device_ocr_engine.dart';
import 'package:chak_khu_mobile/features/medicine/medicine_dependencies.dart';
import 'package:chak_khu_mobile/features/medicine/presentation/medicine_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeOcrEngine implements OnDeviceOcrEngine {
  const _FakeOcrEngine(this._extraction);

  final OcrExtraction _extraction;

  @override
  Future<OcrExtraction> extractText(Uint8List imageBytes) async => _extraction;
}

class _FakeHapticDriver implements HapticDriver {
  final List<List<int>> playedPatterns = [];

  @override
  Future<void> playPattern(List<int> patternMs) async {
    playedPatterns.add(patternMs);
  }
}

class _FakeAnnouncer implements SemanticsAnnouncer {
  final List<String> announcements = [];

  @override
  Future<void> announce(BuildContext context, String message) async {
    announcements.add(message);
  }
}

void main() {
  group('MedicinePage & ScannedMedicineResultSheet', () {
    testWidgets('reports OCR unavailable safely by default', (tester) async {
      final announcer = _FakeAnnouncer();
      final haptics = _FakeHapticDriver();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hapticServiceProvider.overrideWithValue(
              HapticService(driver: haptics),
            ),
            semanticsAnnouncerProvider.overrideWithValue(announcer),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const Scaffold(body: MedicinePage()),
          ),
        ),
      );

      await tester.tap(find.text('Scan Label · ស្កេនស្លាក'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('on-device OCR engine is not installed yet'),
        findsOneWidget,
      );
      expect(announcer.announcements.last, contains('pharmacist or doctor'));
      expect(haptics.playedPatterns.last, kHapticPatterns[HapticEvent.systemReady]);
    });

    testWidgets(
      'opens safety-prioritized result sheet with expired alert and controls',
      (tester) async {
        final announcer = _FakeAnnouncer();
        final haptics = _FakeHapticDriver();
        final now = DateTime(2027, 1, 1);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              onDeviceOcrEngineProvider.overrideWithValue(
                const _FakeOcrEngine(
                  OcrExtraction(
                    rawText:
                        'Paracetamol\n500 mg\nEXP 12/2026\nTake after meals.',
                    meanConfidence: 0.92,
                  ),
                ),
              ),
              hapticServiceProvider.overrideWithValue(
                HapticService(driver: haptics),
              ),
              semanticsAnnouncerProvider.overrideWithValue(announcer),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: Scaffold(body: MedicinePage(now: now)),
            ),
          ),
        );

        await tester.tap(find.text('Scan Label · ស្កេនស្លាក'));
        await tester.pumpAndSettle();

        expect(find.text('Paracetamol'), findsOneWidget);
        expect(find.text('500 mg'), findsOneWidget);
        expect(find.text('EXPIRED'), findsOneWidget);
        expect(find.text('EXP 12/2026'), findsOneWidget);
        expect(
          find.textContaining('Always verify critical prescriptions'),
          findsOneWidget,
        );
        expect(
          haptics.playedPatterns.last,
          kHapticPatterns[HapticEvent.framingWarning],
        );

        await tester.tap(find.text('0.85x'));
        await tester.pump();
        expect(find.text('0.85x On'), findsOneWidget);

        await tester.tap(find.text('Save'));
        await tester.pump();
        expect(find.text('Saved'), findsOneWidget);
      },
    );
  });
}
