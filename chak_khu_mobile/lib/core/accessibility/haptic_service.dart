import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tactile events defined in the Chak-Khu Haptic Feedback Dictionary.
enum HapticEvent {
  systemReady,
  smallKhr,
  mediumKhr,
  largeKhr,
  usdBill,
  framingWarning,
  scanSucceeded,
}

/// Millisecond vibration patterns `[delay, vibrate, pause, vibrate, ...]`
/// matching Section 6.8 of the Chak-Khu Technical Specification.
const Map<HapticEvent, List<int>> kHapticPatterns = {
  HapticEvent.systemReady: [0, 40],
  HapticEvent.smallKhr: [0, 80],
  HapticEvent.mediumKhr: [0, 80, 60, 80],
  HapticEvent.largeKhr: [0, 80, 60, 80, 60, 80],
  HapticEvent.usdBill: [0, 200, 80, 60],
  HapticEvent.framingWarning: [0, 50, 40, 50, 40, 50],
  HapticEvent.scanSucceeded: [0, 120, 80, 180],
};

/// Platform-agnostic driver so tests and future native vibration backends
/// can swap out the underlying motor trigger without changing callers.
abstract interface class HapticDriver {
  Future<void> playPattern(List<int> patternMs);
}

/// Default driver backed by Flutter's built-in [HapticFeedback] channels.
class FlutterHapticDriver implements HapticDriver {
  const FlutterHapticDriver();

  @override
  Future<void> playPattern(List<int> patternMs) async {
    for (var i = 0; i < patternMs.length; i++) {
      final durationMs = patternMs[i];
      if (i.isEven) {
        if (durationMs > 0) {
          await Future<void>.delayed(Duration(milliseconds: durationMs));
        }
      } else {
        await _pulseForDuration(durationMs);
      }
    }
  }

  Future<void> _pulseForDuration(int durationMs) {
    if (durationMs <= 45) return HapticFeedback.selectionClick();
    if (durationMs <= 90) return HapticFeedback.lightImpact();
    if (durationMs <= 150) return HapticFeedback.mediumImpact();
    return HapticFeedback.heavyImpact();
  }
}

class HapticService {
  const HapticService({this._driver = const FlutterHapticDriver()});

  final HapticDriver _driver;

  List<int> patternFor(HapticEvent event) => kHapticPatterns[event]!;

  Future<void> trigger(HapticEvent event) =>
      _driver.playPattern(patternFor(event));
}

final hapticServiceProvider = Provider<HapticService>(
  (ref) => const HapticService(),
);
