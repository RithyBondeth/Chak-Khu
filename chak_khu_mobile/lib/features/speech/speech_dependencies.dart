import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application/services/streaming_tts_controller.dart';
import 'domain/services/clause_splitter.dart';

final clauseSplitterProvider = Provider<ClauseSplitter>(
  (ref) => const ClauseSplitter(),
);

final streamingTtsEngineProvider = Provider<StreamingTtsEngine>(
  (ref) => const UnconfiguredTtsEngine(),
);

final audioChunkPlayerProvider = Provider<AudioChunkPlayer>(
  (ref) => const SilentAudioChunkPlayer(),
);

final streamingTtsControllerProvider = Provider<StreamingTtsController>((ref) {
  final controller = StreamingTtsController(
    engine: ref.watch(streamingTtsEngineProvider),
    player: ref.watch(audioChunkPlayerProvider),
    splitter: ref.watch(clauseSplitterProvider),
  );
  ref.onDispose(() => unawaited(controller.stop()));
  return controller;
});
