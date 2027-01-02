import 'dart:async';
import 'dart:typed_data';

import 'package:chak_khu_mobile/features/currency/application/services/currency_live_scanner.dart';
import 'package:chak_khu_mobile/features/currency/application/use_cases/recognize_banknote.dart';
import 'package:chak_khu_mobile/features/currency/data/recognition/on_device_banknote_classifier.dart';
import 'package:chak_khu_mobile/features/currency/data/repositories/on_device_currency_recognition_repository.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote_image.dart';
import 'package:chak_khu_mobile/features/currency/domain/services/currency_soundboard.dart';
import 'package:flutter_test/flutter_test.dart';

class _ConfigurableClassifier implements OnDeviceBanknoteClassifier {
  BanknotePrediction? nextPrediction;
  int calls = 0;
  Completer<void>? gate;

  @override
  Future<BanknotePrediction?> classify(BanknoteImage image) async {
    calls++;
    await gate?.future;
    return nextPrediction;
  }
}

void main() {
  final frame = BanknoteImage.encoded(Uint8List.fromList([1, 2, 3, 4]));

  group('CurrencySoundboard.assetPathFor', () {
    test('resolves Khmer and English KHR and USD audio paths', () {
      const riel = Banknote(currency: CurrencyCode.khr, denomination: 50000);
      const usd = Banknote(currency: CurrencyCode.usd, denomination: 20);

      expect(
        CurrencySoundboard.assetPathFor(riel, SpeechLanguage.khmer),
        'assets/audio/khm/50000_riel.wav',
      );
      expect(
        CurrencySoundboard.assetPathFor(riel, SpeechLanguage.english),
        'assets/audio/eng/50000_riel.wav',
      );
      expect(
        CurrencySoundboard.assetPathFor(usd, SpeechLanguage.khmer),
        'assets/audio/khm/20_dollar.wav',
      );
      expect(
        CurrencySoundboard.assetPathFor(usd, SpeechLanguage.english),
        'assets/audio/eng/20_dollar.wav',
      );
    });
  });

  group('CurrencyLiveScanner', () {
    test('throttles frames faster than 6-8 FPS (140ms interval)', () async {
      final classifier = _ConfigurableClassifier()
        ..nextPrediction = const BanknotePrediction(
          currency: CurrencyCode.khr,
          denomination: 10000,
          confidence: 0.94,
        );
      var now = DateTime.utc(2027, 1, 1, 12, 0, 0);
      final scanner = CurrencyLiveScanner(
        recognizeBanknote: RecognizeBanknote(
          OnDeviceCurrencyRecognitionRepository(classifier: classifier),
        ),
        clock: () => now,
      );

      final first = await scanner.processFrame(frame);
      expect(first.type, CurrencyLiveScanOutcomeType.pending);
      expect(classifier.calls, 1);

      now = now.add(const Duration(milliseconds: 50));
      final throttled = await scanner.processFrame(frame);
      expect(throttled.type, CurrencyLiveScanOutcomeType.throttled);
      expect(classifier.calls, 1);

      now = now.add(const Duration(milliseconds: 100));
      final next = await scanner.processFrame(frame);
      expect(next.type, CurrencyLiveScanOutcomeType.pending);
      expect(classifier.calls, 2);
    });

    test(
      'announces upon 4/5 consensus and suppresses during cooldown',
      () async {
        final classifier = _ConfigurableClassifier()
          ..nextPrediction = const BanknotePrediction(
            currency: CurrencyCode.usd,
            denomination: 20,
            confidence: 0.95,
          );
        var now = DateTime.utc(2027, 1, 1, 12, 0, 0);
        final scanner = CurrencyLiveScanner(
          recognizeBanknote: RecognizeBanknote(
            OnDeviceCurrencyRecognitionRepository(classifier: classifier),
          ),
          clock: () => now,
        );

        for (var i = 0; i < 3; i++) {
          final out = await scanner.processFrame(frame);
          expect(out.type, CurrencyLiveScanOutcomeType.pending);
          now = now.add(const Duration(milliseconds: 150));
        }

        final announced = await scanner.processFrame(frame);
        expect(announced.type, CurrencyLiveScanOutcomeType.announced);
        expect(
          announced.announcement?.banknote,
          const Banknote(currency: CurrencyCode.usd, denomination: 20),
        );

        now = now.add(const Duration(milliseconds: 150));
        final suppressed = await scanner.processFrame(frame);
        expect(
          suppressed.type,
          CurrencyLiveScanOutcomeType.suppressedByCooldown,
        );
      },
    );

    test(
      'auto-suspends after 45 seconds of idle frames and wakes cleanly',
      () async {
        final classifier = _ConfigurableClassifier()..nextPrediction = null;
        var now = DateTime.utc(2027, 1, 1, 12, 0, 0);
        var suspendCallbacks = 0;
        final scanner = CurrencyLiveScanner(
          recognizeBanknote: RecognizeBanknote(
            OnDeviceCurrencyRecognitionRepository(classifier: classifier),
          ),
          clock: () => now,
          onIdleSuspend: () => suspendCallbacks++,
        );

        await scanner.processFrame(frame);
        expect(scanner.isSuspended, isFalse);

        now = now.add(const Duration(seconds: 45));
        final suspended = await scanner.processFrame(frame);
        expect(suspended.type, CurrencyLiveScanOutcomeType.suspended);
        expect(scanner.isSuspended, isTrue);
        expect(suspendCallbacks, 1);

        // Subsequent frames stay suspended without re-invoking callback.
        now = now.add(const Duration(seconds: 1));
        expect(
          (await scanner.processFrame(frame)).type,
          CurrencyLiveScanOutcomeType.suspended,
        );
        expect(suspendCallbacks, 1);

        // Single tap wake resets idle timer and resumes scanning.
        scanner.wake();
        expect(scanner.isSuspended, isFalse);
        final resumed = await scanner.processFrame(frame);
        expect(resumed.type, CurrencyLiveScanOutcomeType.pending);
      },
    );

    test(
      'ignores a result that finishes after the scanner was woken',
      () async {
        final classifier = _ConfigurableClassifier()
          ..nextPrediction = const BanknotePrediction(
            currency: CurrencyCode.usd,
            denomination: 20,
            confidence: 0.95,
          );
        var now = DateTime.utc(2027, 1, 1, 12, 0, 0);
        final scanner = CurrencyLiveScanner(
          recognizeBanknote: RecognizeBanknote(
            OnDeviceCurrencyRecognitionRepository(classifier: classifier),
          ),
          clock: () => now,
        );

        classifier.gate = Completer<void>();
        final late = scanner.processFrame(frame);
        scanner.wake();
        classifier.gate!.complete();
        expect((await late).type, CurrencyLiveScanOutcomeType.throttled);

        // Three votes in the new session must not reach consensus.
        for (var i = 0; i < 3; i++) {
          now = now.add(const Duration(milliseconds: 150));
          expect(
            (await scanner.processFrame(frame)).type,
            CurrencyLiveScanOutcomeType.pending,
          );
        }
      },
    );
  });
}
