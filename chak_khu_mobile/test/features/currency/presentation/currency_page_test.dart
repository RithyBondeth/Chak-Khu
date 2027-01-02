import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:chak_khu_mobile/core/accessibility/accessibility_state.dart';
import 'package:chak_khu_mobile/core/accessibility/haptic_service.dart';
import 'package:chak_khu_mobile/core/accessibility/semantics_announcer.dart';
import 'package:chak_khu_mobile/core/theme/app_theme.dart';
import 'package:chak_khu_mobile/features/currency/application/services/currency_live_scanner.dart';
import 'package:chak_khu_mobile/features/currency/currency_dependencies.dart';
import 'package:chak_khu_mobile/features/currency/data/camera/currency_camera_service.dart';
import 'package:chak_khu_mobile/features/currency/data/recognition/on_device_banknote_classifier.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote_image.dart';
import 'package:chak_khu_mobile/features/currency/presentation/currency_page.dart';
import 'package:chak_khu_mobile/features/history/history_dependencies.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/in_memory_history_repository.dart';

class _FakeHapticDriver implements HapticDriver {
  final List<List<int>> played = [];

  @override
  Future<void> playPattern(List<int> patternMs) async => played.add(patternMs);
}

class _FakeAnnouncer implements SemanticsAnnouncer {
  final List<String> announcements = [];

  @override
  Future<void> announce(BuildContext context, String message) async {
    announcements.add(message);
  }
}

class _FakeCameraController extends CameraController {
  _FakeCameraController()
    : super(
        const CameraDescription(
          name: 'back',
          lensDirection: CameraLensDirection.back,
          sensorOrientation: 90,
        ),
        ResolutionPreset.medium,
      ) {
    value = value.copyWith(
      isInitialized: true,
      previewSize: const Size(640, 480),
    );
  }

  @override
  Widget buildPreview() => const SizedBox.expand();
}

class _FakeCameraService extends CurrencyCameraService {
  void Function(BanknoteImage frame)? onFrame;
  int initializations = 0;
  int captures = 0;

  @override
  Future<CameraController> initialize() async {
    initializations++;
    return _FakeCameraController();
  }

  @override
  Future<void> startFrames(void Function(BanknoteImage frame) onFrame) async {
    this.onFrame = onFrame;
  }

  @override
  Future<void> stopFrames() async => onFrame = null;

  @override
  Future<Uint8List> capture() async {
    expect(onFrame, isNull, reason: 'the stream must stop before a capture');
    captures++;
    return Uint8List.fromList([1]);
  }

  @override
  Future<void> dispose() async => onFrame = null;
}

class _FakeClassifier implements OnDeviceBanknoteClassifier {
  BanknotePrediction? prediction;
  final List<BanknoteImageFormat> formats = [];

  @override
  Future<BanknotePrediction?> classify(BanknoteImage image) async {
    formats.add(image.format);
    return prediction;
  }
}

const _riel = BanknotePrediction(
  currency: CurrencyCode.khr,
  denomination: 50000,
  confidence: 0.95,
);

final _frame = BanknoteImage(
  format: BanknoteImageFormat.yuv420,
  width: 2,
  height: 1,
  planes: [
    BanknoteImagePlane(bytes: Uint8List.fromList([1, 2]), bytesPerRow: 2),
  ],
);

class _Harness {
  final camera = _FakeCameraService();
  final classifier = _FakeClassifier();
  final announcer = _FakeAnnouncer();
  final haptics = _FakeHapticDriver();
  final history = InMemoryHistoryRepository();
  DateTime now = DateTime.utc(2027, 1, 1, 12);
  late ProviderContainer container;

  Future<void> pump(WidgetTester tester, {bool withModel = true}) async {
    addTearDown(history.dispose);
    container = ProviderContainer(
      overrides: [
        currencyCameraServiceProvider.overrideWithValue(camera),
        if (withModel)
          onDeviceBanknoteClassifierProvider.overrideWithValue(classifier),
        currencyLiveScannerProvider.overrideWith(
          (ref) => CurrencyLiveScanner(
            recognizeBanknote: ref.watch(recognizeBanknoteProvider),
            clock: () => now,
          ),
        ),
        historyRepositoryProvider.overrideWithValue(history),
        hapticServiceProvider.overrideWithValue(HapticService(driver: haptics)),
        semanticsAnnouncerProvider.overrideWithValue(announcer),
      ],
    );
    addTearDown(container.dispose);
    await show(tester);
    await tester.pumpAndSettle();
  }

  Future<void> show(WidgetTester tester, {bool isActive = true}) {
    return tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(body: CurrencyPage(isActive: isActive)),
        ),
      ),
    );
  }

  Future<void> sendFrames(WidgetTester tester, int count) async {
    for (var i = 0; i < count; i++) {
      now = now.add(const Duration(milliseconds: 150));
      camera.onFrame?.call(_frame);
      await tester.pump(); // Classify the frame.
      await tester.pump(); // Draw the result.
    }
  }

  Future<int> savedScans() async =>
      (await history.watchRecentScans().first).length;
}

void main() {
  testWidgets('announces and saves a note seen in live frames', (tester) async {
    final h = _Harness()..classifier.prediction = _riel;
    await h.pump(tester);

    await h.sendFrames(tester, 3);
    expect(h.announcer.announcements, isEmpty);
    expect(find.textContaining('Live scanning is on'), findsOneWidget);

    await h.sendFrames(tester, 1);
    expect(h.announcer.announcements, ['50000 Cambodian riel.']);
    expect(h.haptics.played, [kHapticPatterns[HapticEvent.largeKhr]]);
    expect(find.text('50,000 ៛'), findsOneWidget);
    expect(h.classifier.formats, everyElement(BanknoteImageFormat.yuv420));
    expect(await h.savedScans(), 1);
  });

  testWidgets('repeats a held note aloud but saves it once', (tester) async {
    final h = _Harness()..classifier.prediction = _riel;
    await h.pump(tester);

    await h.sendFrames(tester, 40); // 6 seconds
    expect(h.announcer.announcements.length, 3);
    expect(await h.savedScans(), 1);
  });

  testWidgets('uses haptics only in discreet mode', (tester) async {
    final h = _Harness()..classifier.prediction = _riel;
    await h.pump(tester);
    h.container.read(accessibilityProvider.notifier).toggleDiscreetMode();

    await h.sendFrames(tester, 4);
    expect(h.announcer.announcements, isEmpty);
    expect(h.haptics.played, [kHapticPatterns[HapticEvent.largeKhr]]);
  });

  testWidgets('pauses when idle and resumes with a tap', (tester) async {
    final h = _Harness();
    await h.pump(tester);
    await h.sendFrames(tester, 1);

    h.now = h.now.add(const Duration(seconds: 45));
    await h.sendFrames(tester, 1);
    await tester.pumpAndSettle();
    expect(h.camera.onFrame, isNull);
    expect(h.announcer.announcements.single, contains('Scanning paused'));
    expect(find.text('Resume scanning'), findsOneWidget);

    await tester.tap(find.text('Scan Cambodian riel or US dollars'));
    await tester.pumpAndSettle();
    expect(h.camera.initializations, 2);
    expect(find.text('Resume scanning'), findsNothing);

    h.classifier.prediction = _riel;
    await h.sendFrames(tester, 4);
    expect(h.announcer.announcements.last, '50000 Cambodian riel.');
  });

  testWidgets('stops streaming once when no model is installed', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester, withModel: false);

    await h.sendFrames(tester, 1);
    expect(h.camera.onFrame, isNull);
    expect(find.textContaining('Live scanning is off'), findsOneWidget);

    await tester.ensureVisible(find.text('Check banknote'));
    await tester.tap(find.text('Check banknote'));
    await tester.pumpAndSettle();
    expect(h.camera.captures, 1);
    expect(h.camera.onFrame, isNull);
    expect(h.announcer.announcements.single, contains('No denomination was'));
  });

  testWidgets('a manual check pauses live frames and is not saved twice', (
    tester,
  ) async {
    final h = _Harness()..classifier.prediction = _riel;
    await h.pump(tester);

    await tester.ensureVisible(find.text('Check banknote'));
    await tester.tap(find.text('Check banknote'));
    await tester.pumpAndSettle();
    expect(h.camera.onFrame, isNotNull);
    expect(h.classifier.formats, [BanknoteImageFormat.encoded]);

    await h.sendFrames(tester, 5);
    expect(h.announcer.announcements.length, 1);
    expect(await h.savedScans(), 1);
  });

  testWidgets(
    'ignores frames after leaving the section and restarts on return',
    (tester) async {
      final h = _Harness()..classifier.prediction = _riel;
      await h.pump(tester);
      await h.sendFrames(tester, 3);
      final oldCallback = h.camera.onFrame!;

      await h.show(tester, isActive: false);
      await tester.pumpAndSettle();
      expect(h.camera.onFrame, isNull);
      h.now = h.now.add(const Duration(milliseconds: 150));
      oldCallback(_frame);
      await tester.pump();
      expect(h.announcer.announcements, isEmpty);

      await h.show(tester);
      await tester.pumpAndSettle();
      await h.sendFrames(tester, 3);
      expect(h.announcer.announcements, isEmpty);
      await h.sendFrames(tester, 1);
      expect(h.announcer.announcements, hasLength(1));
    },
  );
}
