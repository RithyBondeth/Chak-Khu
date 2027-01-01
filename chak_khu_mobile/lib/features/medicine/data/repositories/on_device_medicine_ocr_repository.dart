import 'dart:typed_data';

import '../../domain/entities/parsed_medicine.dart';
import '../../domain/repositories/medicine_ocr_repository.dart';
import '../../domain/services/medical_label_parser.dart';
import '../ocr/on_device_ocr_engine.dart';

class OnDeviceMedicineOcrRepository implements MedicineOcrRepository {
  const OnDeviceMedicineOcrRepository({
    required this._engine,
    this._parser = const MedicalLabelParser(),
  });

  final OnDeviceOcrEngine _engine;
  final MedicalLabelParser _parser;

  @override
  Future<MedicineScanResult> scanLabel(Uint8List imageBytes) async {
    try {
      final extraction = await _engine.extractText(imageBytes);
      return _parser.parse(extraction.rawText, extraction.meanConfidence);
    } on OcrEngineNotConfigured {
      return const MedicineOcrUnavailable();
    }
  }
}
