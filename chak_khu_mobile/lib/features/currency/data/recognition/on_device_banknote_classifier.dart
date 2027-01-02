import '../../domain/entities/banknote.dart';
import '../../domain/entities/banknote_image.dart';

class BanknotePrediction {
  const BanknotePrediction({
    required this.currency,
    required this.denomination,
    required this.confidence,
  });

  final CurrencyCode currency;
  final int denomination;
  final double confidence;
}

abstract interface class OnDeviceBanknoteClassifier {
  Future<BanknotePrediction?> classify(BanknoteImage image);
}

class CurrencyModelNotConfigured implements Exception {
  const CurrencyModelNotConfigured();
}

/// Explicit placeholder until a trained, licensed model is added to the app.
class UnavailableBanknoteClassifier implements OnDeviceBanknoteClassifier {
  const UnavailableBanknoteClassifier();

  @override
  Future<BanknotePrediction?> classify(BanknoteImage image) {
    throw const CurrencyModelNotConfigured();
  }
}
