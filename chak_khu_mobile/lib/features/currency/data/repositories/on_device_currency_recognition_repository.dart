import '../../domain/entities/banknote.dart';
import '../../domain/entities/banknote_image.dart';
import '../../domain/entities/banknote_recognition.dart';
import '../../domain/repositories/currency_recognition_repository.dart';
import '../recognition/on_device_banknote_classifier.dart';

class OnDeviceCurrencyRecognitionRepository
    implements CurrencyRecognitionRepository {
  const OnDeviceCurrencyRecognitionRepository({
    required this._classifier,
    this.minimumConfidence = 0.85,
  });

  final OnDeviceBanknoteClassifier _classifier;
  final double minimumConfidence;

  @override
  Future<BanknoteRecognition> recognize(BanknoteImage image) async {
    try {
      final prediction = await _classifier.classify(image);
      if (prediction == null || prediction.confidence < minimumConfidence) {
        return const BanknoteNotRecognized();
      }

      return BanknoteRecognized(
        banknote: Banknote(
          currency: prediction.currency,
          denomination: prediction.denomination,
        ),
        confidence: prediction.confidence,
      );
    } on CurrencyModelNotConfigured {
      return const CurrencyModelUnavailable();
    }
  }
}
