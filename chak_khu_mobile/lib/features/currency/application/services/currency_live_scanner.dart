import 'dart:async';

import '../../domain/entities/banknote.dart';
import '../../domain/entities/banknote_image.dart';
import '../../domain/entities/banknote_recognition.dart';
import '../../domain/services/temporal_smoothing_filter.dart';
import '../use_cases/recognize_banknote.dart';

enum CurrencyLiveScanOutcomeType {
  throttled,
  suspended,
  pending,
  announced,
  suppressedByCooldown,
  modelUnavailable,
}

class CurrencyLiveScanOutcome {
  const CurrencyLiveScanOutcome._({required this.type, this.announcement});

  const CurrencyLiveScanOutcome.throttled()
    : this._(type: CurrencyLiveScanOutcomeType.throttled);

  const CurrencyLiveScanOutcome.suspended()
    : this._(type: CurrencyLiveScanOutcomeType.suspended);

  const CurrencyLiveScanOutcome.pending()
    : this._(type: CurrencyLiveScanOutcomeType.pending);

  const CurrencyLiveScanOutcome.announced(ConsensusAnnounce announcement)
    : this._(
        type: CurrencyLiveScanOutcomeType.announced,
        announcement: announcement,
      );

  const CurrencyLiveScanOutcome.suppressedByCooldown()
    : this._(type: CurrencyLiveScanOutcomeType.suppressedByCooldown);

  const CurrencyLiveScanOutcome.modelUnavailable()
    : this._(type: CurrencyLiveScanOutcomeType.modelUnavailable);

  final CurrencyLiveScanOutcomeType type;
  final ConsensusAnnounce? announcement;
}

/// Coordinates 6-8 FPS frame throttling, 5-frame temporal consensus, and
/// 45-second idle auto-suspend for battery and thermal safety (Section 4 & 5).
class CurrencyLiveScanner {
  CurrencyLiveScanner({
    required this._recognizeBanknote,
    TemporalSmoothingFilter? filter,
    this.minFrameInterval = const Duration(milliseconds: 140),
    this.idleSuspendAfter = const Duration(seconds: 45),
    DateTime Function()? clock,
    this.onIdleSuspend,
  }) : _filter = filter ?? TemporalSmoothingFilter(),
       _clock = clock ?? DateTime.now;

  final RecognizeBanknote _recognizeBanknote;
  final TemporalSmoothingFilter _filter;
  final Duration minFrameInterval;
  final Duration idleSuspendAfter;
  final DateTime Function() _clock;
  final VoidCallback? onIdleSuspend;

  DateTime? _lastProcessedFrameAt;
  DateTime? _lastActivityAt;
  bool _inFlight = false;
  bool _suspended = false;

  /// Changes on every wake or reset, so a result that was still in flight is
  /// not counted as a vote in the new session.
  int _session = 0;

  bool get isSuspended => _suspended;

  /// Marks the scanner active and resets the 45-second idle timeout.
  void wake() {
    _session++;
    _suspended = false;
    _lastActivityAt = _clock();
    _lastProcessedFrameAt = null;
    _filter.reset();
  }

  /// Starts the cooldown for a note announced outside the live stream.
  void markAnnounced(Banknote banknote) {
    _filter.markAnnounced(banknote, _clock());
  }

  /// Resets consensus state without triggering the idle callback.
  void reset() {
    _session++;
    _filter.reset();
    _lastProcessedFrameAt = null;
    _lastActivityAt = null;
    _suspended = false;
  }

  /// Processes a raw frame from the live camera stream, enforcing:
  /// 1. 45-second idle auto-suspend when no banknote is detected
  /// 2. 6-8 FPS throttling (~140 ms minimum interval) + single in-flight guard
  /// 3. 5-frame temporal consensus + 2000 ms cooldown suppression
  Future<CurrencyLiveScanOutcome> processFrame(BanknoteImage frame) async {
    if (_suspended) return const CurrencyLiveScanOutcome.suspended();

    final now = _clock();
    _lastActivityAt ??= now;

    if (now.difference(_lastActivityAt!) >= idleSuspendAfter) {
      _suspend();
      return const CurrencyLiveScanOutcome.suspended();
    }

    if (_inFlight) return const CurrencyLiveScanOutcome.throttled();
    final lastFrameAt = _lastProcessedFrameAt;
    if (lastFrameAt != null && now.difference(lastFrameAt) < minFrameInterval) {
      return const CurrencyLiveScanOutcome.throttled();
    }

    final session = _session;
    _inFlight = true;
    _lastProcessedFrameAt = now;
    try {
      final recognition = await _recognizeBanknote(frame);
      if (session != _session) return const CurrencyLiveScanOutcome.throttled();
      switch (recognition) {
        case CurrencyModelUnavailable():
          return const CurrencyLiveScanOutcome.modelUnavailable();
        case BanknoteNotRecognized():
          _filter.addFrame(banknote: null, confidence: 0, timestamp: now);
          return const CurrencyLiveScanOutcome.pending();
        case BanknoteRecognized(:final banknote, :final confidence):
          _lastActivityAt = now;
          final consensus = _filter.addFrame(
            banknote: banknote,
            confidence: confidence,
            timestamp: now,
          );
          return switch (consensus) {
            ConsensusAnnounce() => CurrencyLiveScanOutcome.announced(consensus),
            ConsensusSuppressedByCooldown() =>
              const CurrencyLiveScanOutcome.suppressedByCooldown(),
            ConsensusPending() => const CurrencyLiveScanOutcome.pending(),
          };
      }
    } finally {
      _inFlight = false;
    }
  }

  void _suspend() {
    if (_suspended) return;
    _suspended = true;
    _filter.reset();
    onIdleSuspend?.call();
  }
}

typedef VoidCallback = void Function();
