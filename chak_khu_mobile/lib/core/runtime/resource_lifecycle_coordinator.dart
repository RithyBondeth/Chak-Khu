import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Native ML/OCR/TTS engine whose native memory can be loaded and evicted on
/// demand to stay below the 200 MB RAM budget on 3 GB entry-level phones.
abstract interface class EvictableEngine {
  bool get isLoaded;

  Future<void> load();

  Future<void> evict();
}

/// Safe placeholder engine used before native ONNX/Tesseract/Sherpa bindings
/// are attached.
class NoOpEvictableEngine implements EvictableEngine {
  NoOpEvictableEngine();

  bool _loaded = false;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load() async {
    _loaded = true;
  }

  @override
  Future<void> evict() async {
    _loaded = false;
  }
}

/// Enforces Golden Rule #1 (Mutual RAM Eviction) and immediate native release
/// on `AppLifecycleState.paused` (Section 4 of the Technical Specification).
///
/// The Currency ONNX session is always evicted *before* OCR or TTS buffers are
/// allocated, and vice versa.
class ResourceLifecycleCoordinator {
  ResourceLifecycleCoordinator({
    EvictableEngine? currencyEngine,
    EvictableEngine? ocrEngine,
    EvictableEngine? ttsEngine,
  }) : currencyEngine = currencyEngine ?? NoOpEvictableEngine(),
       ocrEngine = ocrEngine ?? NoOpEvictableEngine(),
       ttsEngine = ttsEngine ?? NoOpEvictableEngine();

  final EvictableEngine currencyEngine;
  final EvictableEngine ocrEngine;
  final EvictableEngine ttsEngine;

  Future<void> _pending = Future<void>.value();

  Future<void> _serialized(Future<void> Function() action) {
    final next = _pending.then((_) => action());
    _pending = next.catchError((_) {});
    return next;
  }

  /// Evicts OCR and TTS engines first, then loads the Currency ONNX engine.
  Future<void> activateCurrencyMode() {
    return _serialized(() async {
      if (ocrEngine.isLoaded) await ocrEngine.evict();
      if (ttsEngine.isLoaded) await ttsEngine.evict();
      if (!currencyEngine.isLoaded) await currencyEngine.load();
    });
  }

  /// Evicts the Currency ONNX engine first, then prepares the OCR engine.
  Future<void> activateMedicineMode({bool preloadTts = false}) {
    return _serialized(() async {
      if (currencyEngine.isLoaded) await currencyEngine.evict();
      if (!ocrEngine.isLoaded) await ocrEngine.load();
      if (preloadTts && !ttsEngine.isLoaded) await ttsEngine.load();
    });
  }

  /// Ensures TTS is ready while keeping the Currency ONNX engine evicted.
  Future<void> activateSpeechPlayback() {
    return _serialized(() async {
      if (currencyEngine.isLoaded) await currencyEngine.evict();
      if (!ttsEngine.isLoaded) await ttsEngine.load();
    });
  }

  /// Releases all native pointers immediately (e.g. on AppLifecycleState.paused
  /// or when entering History mode).
  Future<void> releaseAll() {
    return _serialized(() async {
      if (currencyEngine.isLoaded) await currencyEngine.evict();
      if (ocrEngine.isLoaded) await ocrEngine.evict();
      if (ttsEngine.isLoaded) await ttsEngine.evict();
    });
  }
}

final resourceLifecycleCoordinatorProvider =
    Provider<ResourceLifecycleCoordinator>((ref) {
      final coordinator = ResourceLifecycleCoordinator();
      ref.onDispose(coordinator.releaseAll);
      return coordinator;
    });
