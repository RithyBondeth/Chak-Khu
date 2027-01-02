import '../entities/banknote_image.dart';
import '../entities/banknote_recognition.dart';

abstract interface class CurrencyRecognitionRepository {
  Future<BanknoteRecognition> recognize(BanknoteImage image);
}
