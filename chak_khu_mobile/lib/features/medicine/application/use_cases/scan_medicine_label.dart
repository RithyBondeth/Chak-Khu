import 'dart:typed_data';

import '../../domain/entities/parsed_medicine.dart';
import '../../domain/repositories/medicine_ocr_repository.dart';
import '../../domain/services/medical_label_parser.dart';

class ScanMedicineLabel {
  const ScanMedicineLabel(this._repository);

  final MedicineOcrRepository _repository;

  Future<MedicineScanResult> call(Uint8List imageBytes) {
    if (imageBytes.isEmpty) {
      return Future.value(
        const MedicineScanUnclear(
          message: MedicalLabelParser.unclearMessage,
          confidence: 0,
        ),
      );
    }
    return _repository.scanLabel(imageBytes);
  }
}
