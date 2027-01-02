import 'dart:typed_data';

import 'package:chak_khu_mobile/features/currency/application/use_cases/recognize_banknote.dart';
import 'package:chak_khu_mobile/features/currency/data/recognition/on_device_banknote_classifier.dart';
import 'package:chak_khu_mobile/features/currency/data/repositories/on_device_currency_recognition_repository.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote_image.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote_recognition.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubClassifier implements OnDeviceBanknoteClassifier {
  _StubClassifier(this._prediction);

  final BanknotePrediction? _prediction;
  int calls = 0;

  @override
  Future<BanknotePrediction?> classify(BanknoteImage image) async {
    calls++;
    return _prediction;
  }
}

void main() {
  group('RecognizeBanknote & OnDeviceCurrencyRecognitionRepository', () {
    test('returns BanknoteNotRecognized immediately for empty bytes', () async {
      final classifier = _StubClassifier(
        const BanknotePrediction(
          currency: CurrencyCode.khr,
          denomination: 10000,
          confidence: 0.99,
        ),
      );
      final useCase = RecognizeBanknote(
        OnDeviceCurrencyRecognitionRepository(classifier: classifier),
      );

      final result = await useCase(BanknoteImage.encoded(Uint8List(0)));

      expect(result, isA<BanknoteNotRecognized>());
      expect(classifier.calls, 0);
    });

    test(
      'maps UnavailableBanknoteClassifier to CurrencyModelUnavailable',
      () async {
        final useCase = RecognizeBanknote(
          const OnDeviceCurrencyRecognitionRepository(
            classifier: UnavailableBanknoteClassifier(),
          ),
        );

        final result = await useCase(
          BanknoteImage.encoded(Uint8List.fromList([1, 2, 3])),
        );

        expect(result, isA<CurrencyModelUnavailable>());
      },
    );

    test('rejects predictions below minimum confidence', () async {
      final classifier = _StubClassifier(
        const BanknotePrediction(
          currency: CurrencyCode.usd,
          denomination: 20,
          confidence: 0.84,
        ),
      );
      final useCase = RecognizeBanknote(
        OnDeviceCurrencyRecognitionRepository(classifier: classifier),
      );

      final result = await useCase(
        BanknoteImage.encoded(Uint8List.fromList([1, 2, 3])),
      );

      expect(result, isA<BanknoteNotRecognized>());
      expect(classifier.calls, 1);
    });

    test(
      'returns BanknoteRecognized for high-confidence predictions',
      () async {
        final classifier = _StubClassifier(
          const BanknotePrediction(
            currency: CurrencyCode.khr,
            denomination: 50000,
            confidence: 0.94,
          ),
        );
        final useCase = RecognizeBanknote(
          OnDeviceCurrencyRecognitionRepository(classifier: classifier),
        );

        final result = await useCase(
          BanknoteImage.encoded(Uint8List.fromList([1, 2, 3])),
        );

        expect(result, isA<BanknoteRecognized>());
        final recognized = result as BanknoteRecognized;
        expect(
          recognized.banknote,
          const Banknote(currency: CurrencyCode.khr, denomination: 50000),
        );
        expect(recognized.confidence, 0.94);
      },
    );
  });
}
