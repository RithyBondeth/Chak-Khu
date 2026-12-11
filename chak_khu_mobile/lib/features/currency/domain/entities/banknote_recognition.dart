import 'banknote.dart';

sealed class BanknoteRecognition {
  const BanknoteRecognition();
}

final class BanknoteRecognized extends BanknoteRecognition {
  const BanknoteRecognized({required this.banknote, required this.confidence});

  final Banknote banknote;
  final double confidence;
}

final class BanknoteNotRecognized extends BanknoteRecognition {
  const BanknoteNotRecognized();
}

final class CurrencyModelUnavailable extends BanknoteRecognition {
  const CurrencyModelUnavailable();
}
