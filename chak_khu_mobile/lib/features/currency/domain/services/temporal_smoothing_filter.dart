import 'dart:collection';

import '../entities/banknote.dart';

sealed class TemporalConsensusResult {
  const TemporalConsensusResult();
}

final class ConsensusAnnounce extends TemporalConsensusResult {
  const ConsensusAnnounce({
    required this.banknote,
    required this.confidence,
    this.isRepeat = false,
  });

  final Banknote banknote;
  final double confidence;

  /// True when this note was already announced and has stayed in view since.
  final bool isRepeat;
}

final class ConsensusSuppressedByCooldown extends TemporalConsensusResult {
  const ConsensusSuppressedByCooldown({required this.banknote});

  final Banknote banknote;
}

final class ConsensusPending extends TemporalConsensusResult {
  const ConsensusPending();
}

/// 5-frame temporal consensus filter with confidence gating and cooldown
/// suppression for live banknote recognition.
///
/// Votes expire after [maxVoteAge], so sightings of a note that has left the
/// view never count towards a later announcement.
class TemporalSmoothingFilter {
  TemporalSmoothingFilter({
    this.windowSize = 5,
    this.consensusThreshold = 4,
    this.minimumConfidence = 0.85,
    this.cooldown = const Duration(milliseconds: 2000),
    this.maxVoteAge = const Duration(milliseconds: 1500),
  }) : assert(windowSize > 0, 'windowSize must be positive'),
       assert(
         consensusThreshold > 0 && consensusThreshold <= windowSize,
         'consensusThreshold must be between 1 and windowSize',
       );

  final int windowSize;
  final int consensusThreshold;
  final double minimumConfidence;
  final Duration cooldown;
  final Duration maxVoteAge;

  final Queue<({Banknote banknote, double confidence, DateTime timestamp})>
  _buffer = Queue();
  Banknote? _lastAnnounced;
  DateTime? _lastAnnouncedAt;

  /// Last sighting of [_lastAnnounced], to tell a held note from a new one.
  DateTime? _lastAnnouncedSeenAt;

  /// Evaluates a single classifier frame.
  ///
  /// Frames with a null banknote (`background_negative`) or confidence below
  /// [minimumConfidence] are dropped without entering the ring buffer.
  TemporalConsensusResult addFrame({
    required Banknote? banknote,
    required double confidence,
    required DateTime timestamp,
  }) {
    _buffer.removeWhere(
      (vote) => timestamp.difference(vote.timestamp) > maxVoteAge,
    );

    if (banknote == null || confidence < minimumConfidence) {
      return const ConsensusPending();
    }

    if (_buffer.length == windowSize) {
      _buffer.removeFirst();
    }
    _buffer.addLast((
      banknote: banknote,
      confidence: confidence,
      timestamp: timestamp,
    ));

    final lastSeenAt = _lastAnnouncedSeenAt;
    final stillInView =
        lastSeenAt != null && timestamp.difference(lastSeenAt) <= maxVoteAge;
    if (banknote == _lastAnnounced && stillInView) {
      _lastAnnouncedSeenAt = timestamp;
    }

    final counts = <Banknote, int>{};
    final confidenceSums = <Banknote, double>{};
    for (final entry in _buffer) {
      counts[entry.banknote] = (counts[entry.banknote] ?? 0) + 1;
      confidenceSums[entry.banknote] =
          (confidenceSums[entry.banknote] ?? 0) + entry.confidence;
    }

    Banknote? winner;
    var winnerCount = 0;
    for (final entry in counts.entries) {
      if (entry.value >= consensusThreshold && entry.value > winnerCount) {
        winner = entry.key;
        winnerCount = entry.value;
      }
    }

    if (winner == null) {
      return const ConsensusPending();
    }

    final lastAnnouncedAt = _lastAnnouncedAt;
    if (_lastAnnounced == winner &&
        lastAnnouncedAt != null &&
        timestamp.difference(lastAnnouncedAt) < cooldown) {
      return ConsensusSuppressedByCooldown(banknote: winner);
    }

    final isRepeat = winner == _lastAnnounced && stillInView;
    markAnnounced(winner, timestamp);
    final meanConfidence = confidenceSums[winner]! / winnerCount;
    return ConsensusAnnounce(
      banknote: winner,
      confidence: meanConfidence,
      isRepeat: isRepeat,
    );
  }

  /// Records that [banknote] was announced, starting its cooldown.
  void markAnnounced(Banknote banknote, DateTime timestamp) {
    _lastAnnounced = banknote;
    _lastAnnouncedAt = timestamp;
    _lastAnnouncedSeenAt = timestamp;
  }

  /// Clears the ring buffer and cooldown state (e.g. when pausing the camera).
  void reset() {
    _buffer.clear();
    _lastAnnounced = null;
    _lastAnnouncedAt = null;
    _lastAnnouncedSeenAt = null;
  }
}
