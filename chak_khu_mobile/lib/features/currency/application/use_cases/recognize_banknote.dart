import '../../domain/entities/banknote_image.dart';
import '../../domain/entities/banknote_recognition.dart';
import '../../domain/repositories/currency_recognition_repository.dart';

class RecognizeBanknote {
  const RecognizeBanknote(this._repository);

  final CurrencyRecognitionRepository _repository;

  Future<BanknoteRecognition> call(BanknoteImage image) {
    if (image.isEmpty) {
      return Future.value(const BanknoteNotRecognized());
    }
    return _repository.recognize(image);
  }
}
