import 'dart:async';
import 'dart:typed_data';

import 'package:chak_khu_mobile/features/speech/application/services/streaming_tts_controller.dart';
import 'package:chak_khu_mobile/features/speech/domain/services/clause_splitter.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingTtsEngine implements StreamingTtsEngine {
  final List<(String, double)> requests = [];

  @override
  Future<Uint8List> synthesize(String clause, {required double speed}) async {
    requests.add((clause, speed));
    return Uint8List.fromList(clause.codeUnits);
  }
}

class _RecordingAudioPlayer implements AudioChunkPlayer {
  final List<String> playedClauses = [];
  int stopCalls = 0;
  Completer<void>? pauseNextPlay;

  @override
  Future<void> playPcm(Uint8List pcmBytes) async {
    playedClauses.add(String.fromCharCodes(pcmBytes));
    final pause = pauseNextPlay;
    if (pause != null) {
      pauseNextPlay = null;
      await pause.future;
    }
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

void main() {
  group('ClauseSplitter', () {
    const splitter = ClauseSplitter();

    test('splits mixed Khmer and English clauses while preserving decimals', () {
      final clauses = splitter.split(
        'Paracetamol 500.5 mg. Take 0.5 tablet every 6 hours! '
        'សូមពិនិត្យជាមួយគ្រូពេទ្យ។ រក្សាទុកកន្លែងស្ងួត។',
      );

      expect(clauses, [
        'Paracetamol 500.5 mg.',
        'Take 0.5 tablet every 6 hours!',
        'សូមពិនិត្យជាមួយគ្រូពេទ្យ។',
        'រក្សាទុកកន្លែងស្ងួត។',
      ]);
    });
  });

  group('StreamingTtsController', () {
    test('synthesizes with speed and plays clauses strictly in FIFO order', () async {
      final engine = _RecordingTtsEngine();
      final player = _RecordingAudioPlayer();
      final controller = StreamingTtsController(
        engine: engine,
        player: player,
        lookahead: 2,
      );

      await controller.speak(
        'Clause one. Clause two. Clause three.',
        speed: 0.85,
      );

      expect(player.playedClauses, [
        'Clause one.',
        'Clause two.',
        'Clause three.',
      ]);
      expect(engine.requests.every((req) => req.$2 == 0.85), isTrue);
      expect(controller.isSpeaking, isFalse);
    });

    test('stop cancels upcoming clauses mid-stream', () async {
      final engine = _RecordingTtsEngine();
      final player = _RecordingAudioPlayer();
      final gate = Completer<void>();
      player.pauseNextPlay = gate;

      final controller = StreamingTtsController(
        engine: engine,
        player: player,
        lookahead: 1,
      );

      final future = controller.speak('First. Second. Third.');
      await Future<void>.delayed(Duration.zero);
      expect(controller.isSpeaking, isTrue);

      await controller.stop();
      gate.complete();
      await future;

      expect(player.playedClauses, ['First.']);
      expect(controller.isSpeaking, isFalse);
    });
  });
}
