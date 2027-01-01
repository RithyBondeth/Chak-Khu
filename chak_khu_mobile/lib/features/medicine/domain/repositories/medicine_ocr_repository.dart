import 'dart:typed_data';

import '../entities/parsed_medicine.dart';

abstract interface class MedicineOcrRepository {
  Future<MedicineScanResult> scanLabel(Uint8List imageBytes);
}
