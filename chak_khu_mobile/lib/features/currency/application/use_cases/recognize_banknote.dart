import 'dart:typed_data';

import '../../domain/entities/banknote_recognition.dart';
import '../../domain/repositories/currency_recognition_repository.dart';

class RecognizeBanknote {
  const RecognizeBanknote(this._repository);

  final CurrencyRecognitionRepository _repository;

  Future<BanknoteRecognition> call(Uint8List imageBytes) {
    if (imageBytes.isEmpty) {
      return Future.value(const BanknoteNotRecognized());
    }
    return _repository.recognize(imageBytes);
  }
}
