import '../entities/banknote.dart';

enum SpeechLanguage { khmer, english }

enum SystemChime { ready, idleSuspend }

/// Pure-Dart contract for zero-latency pre-recorded `.wav` currency callouts.
abstract interface class CurrencySoundboard {
  Future<void> playBanknote(
    Banknote banknote, {
    SpeechLanguage language = SpeechLanguage.khmer,
  });

  Future<void> playChime(SystemChime chime);

  /// Resolves the bundled `.wav` asset path matching Section 8 of the spec:
  /// `assets/audio/khm/50000_riel.wav`, `assets/audio/eng/20_dollar.wav`, etc.
  static String assetPathFor(Banknote banknote, SpeechLanguage language) {
    final langDir = switch (language) {
      SpeechLanguage.khmer => 'khm',
      SpeechLanguage.english => 'eng',
    };
    final unit = switch (banknote.currency) {
      CurrencyCode.khr => 'riel',
      CurrencyCode.usd => 'dollar',
    };
    return 'assets/audio/$langDir/${banknote.denomination}_$unit.wav';
  }
}

/// Safe no-op soundboard used until pre-recorded `.wav` clips are bundled.
class UnconfiguredCurrencySoundboard implements CurrencySoundboard {
  const UnconfiguredCurrencySoundboard();

  @override
  Future<void> playBanknote(
    Banknote banknote, {
    SpeechLanguage language = SpeechLanguage.khmer,
  }) async {}

  @override
  Future<void> playChime(SystemChime chime) async {}
}
