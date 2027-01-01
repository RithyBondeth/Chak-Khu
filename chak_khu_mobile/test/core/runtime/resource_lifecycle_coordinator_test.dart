import 'package:chak_khu_mobile/core/runtime/resource_lifecycle_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingEngine implements EvictableEngine {
  _RecordingEngine(this.name, this.events);

  final String name;
  final List<String> events;
  bool _loaded = false;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load() async {
    _loaded = true;
    events.add('$name.load');
  }

  @override
  Future<void> evict() async {
    _loaded = false;
    events.add('$name.evict');
  }
}

void main() {
  group('ResourceLifecycleCoordinator (Mutual RAM Eviction)', () {
    test('evicts currency engine before loading OCR and TTS', () async {
      final events = <String>[];
      final currency = _RecordingEngine('currency', events);
      final ocr = _RecordingEngine('ocr', events);
      final tts = _RecordingEngine('tts', events);
      final coordinator = ResourceLifecycleCoordinator(
        currencyEngine: currency,
        ocrEngine: ocr,
        ttsEngine: tts,
      );

      await coordinator.activateCurrencyMode();
      expect(currency.isLoaded, isTrue);
      expect(ocr.isLoaded, isFalse);
      expect(tts.isLoaded, isFalse);

      await coordinator.activateMedicineMode(preloadTts: true);
      expect(currency.isLoaded, isFalse);
      expect(ocr.isLoaded, isTrue);
      expect(tts.isLoaded, isTrue);
      expect(events, ['currency.load', 'currency.evict', 'ocr.load', 'tts.load']);

      events.clear();
      await coordinator.activateCurrencyMode();
      expect(events, ['ocr.evict', 'tts.evict', 'currency.load']);
      expect(currency.isLoaded, isTrue);
      expect(ocr.isLoaded, isFalse);
      expect(tts.isLoaded, isFalse);
    });

    test('releaseAll evicts every loaded native engine', () async {
      final events = <String>[];
      final coordinator = ResourceLifecycleCoordinator(
        currencyEngine: _RecordingEngine('currency', events),
        ocrEngine: _RecordingEngine('ocr', events),
        ttsEngine: _RecordingEngine('tts', events),
      );

      await coordinator.activateMedicineMode(preloadTts: true);
      events.clear();

      await coordinator.releaseAll();
      expect(events, ['ocr.evict', 'tts.evict']);
      expect(coordinator.currencyEngine.isLoaded, isFalse);
      expect(coordinator.ocrEngine.isLoaded, isFalse);
      expect(coordinator.ttsEngine.isLoaded, isFalse);
    });
  });
}
