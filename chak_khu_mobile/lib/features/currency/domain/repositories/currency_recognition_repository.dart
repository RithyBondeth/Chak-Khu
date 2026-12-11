import 'dart:typed_data';

import '../entities/banknote_recognition.dart';

abstract interface class CurrencyRecognitionRepository {
  Future<BanknoteRecognition> recognize(Uint8List imageBytes);
}
