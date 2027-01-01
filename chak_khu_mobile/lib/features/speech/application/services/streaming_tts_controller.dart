import 'dart:async';
import 'dart:typed_data';

import '../../domain/services/clause_splitter.dart';

abstract interface class StreamingTtsEngine {
  Future<Uint8List> synthesize(String clause, {required double speed});
}

abstract interface class AudioChunkPlayer {
  Future<void> playPcm(Uint8List pcmBytes);

  Future<void> stop();
}

class UnconfiguredTtsEngine implements StreamingTtsEngine {
  const UnconfiguredTtsEngine();

  @override
  Future<Uint8List> synthesize(String clause, {required double speed}) async =>
      Uint8List(0);
}

class SilentAudioChunkPlayer implements AudioChunkPlayer {
  const SilentAudioChunkPlayer();

  @override
  Future<void> playPcm(Uint8List pcmBytes) async {}

  @override
  Future<void> stop() async {}
}

/// Pipelined sentence-streaming TTS controller:
/// synthesizes clause 1 immediately and begins playback while pre-synthesizing
/// up to [lookahead] upcoming clauses concurrently in FIFO order to keep
/// time-to-first-audio below 300 ms (Section 5).
class StreamingTtsController {
  StreamingTtsController({
    required this._engine,
    required this._player,
    this._splitter = const ClauseSplitter(),
    this.lookahead = 2,
  }) : assert(lookahead >= 1, 'lookahead must be at least 1');

  final StreamingTtsEngine _engine;
  final AudioChunkPlayer _player;
  final ClauseSplitter _splitter;
  final int lookahead;

  int _generation = 0;
  bool _speaking = false;

  bool get isSpeaking => _speaking;

  Future<void> speak(String text, {double speed = 1.0}) async {
    final clauses = _splitter.split(text);
    if (clauses.isEmpty) return;

    final generation = ++_generation;
    await _player.stop();
    if (generation != _generation) return;

    _speaking = true;
    try {
      final inFlight = <int, Future<Uint8List>>{};
      var nextToQueue = 0;

      void primeLookahead(int currentIndex) {
        while (nextToQueue < clauses.length &&
            nextToQueue <= currentIndex + lookahead) {
          final index = nextToQueue++;
          inFlight[index] = _engine.synthesize(clauses[index], speed: speed);
        }
      }

      for (var i = 0; i < clauses.length; i++) {
        if (generation != _generation) return;
        primeLookahead(i);
        final pcm = await inFlight.remove(i)!;
        if (generation != _generation) return;
        if (pcm.isNotEmpty) {
          await _player.playPcm(pcm);
        }
      }
    } finally {
      if (generation == _generation) {
        _speaking = false;
      }
    }
  }

  Future<void> stop() async {
    _generation++;
    _speaking = false;
    await _player.stop();
  }
}
