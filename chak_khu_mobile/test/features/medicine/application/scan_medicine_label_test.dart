import 'dart:typed_data';

import 'package:chak_khu_mobile/features/medicine/application/use_cases/scan_medicine_label.dart';
import 'package:chak_khu_mobile/features/medicine/data/ocr/on_device_ocr_engine.dart';
import 'package:chak_khu_mobile/features/medicine/data/repositories/on_device_medicine_ocr_repository.dart';
import 'package:chak_khu_mobile/features/medicine/domain/entities/parsed_medicine.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubOcrEngine implements OnDeviceOcrEngine {
  _StubOcrEngine(this._extraction);

  final OcrExtraction _extraction;
  int calls = 0;

  @override
  Future<OcrExtraction> extractText(Uint8List imageBytes) async {
    calls++;
    return _extraction;
  }
}

void main() {
  group('ScanMedicineLabel & OnDeviceMedicineOcrRepository', () {
    test('returns MedicineScanUnclear immediately for empty bytes', () async {
      final engine = _StubOcrEngine(
        const OcrExtraction(rawText: 'Ibuprofen 400 mg', meanConfidence: 0.95),
      );
      final useCase = ScanMedicineLabel(
        OnDeviceMedicineOcrRepository(engine: engine),
      );

      final result = await useCase(Uint8List(0));

      expect(result, isA<MedicineScanUnclear>());
      expect(engine.calls, 0);
    });

    test('maps UnavailableOcrEngine to MedicineOcrUnavailable', () async {
      final useCase = ScanMedicineLabel(
        const OnDeviceMedicineOcrRepository(engine: UnavailableOcrEngine()),
      );

      final result = await useCase(Uint8List.fromList([1, 2, 3]));

      expect(result, isA<MedicineOcrUnavailable>());
    });

    test('returns MedicineScanParsed for clear OCR extraction', () async {
      final engine = _StubOcrEngine(
        const OcrExtraction(
          rawText: 'Ibuprofen\n400 mg\nEXP 10/2028',
          meanConfidence: 0.92,
        ),
      );
      final useCase = ScanMedicineLabel(
        OnDeviceMedicineOcrRepository(engine: engine),
      );

      final result = await useCase(Uint8List.fromList([1, 2, 3]));

      expect(result, isA<MedicineScanParsed>());
      final medicine = (result as MedicineScanParsed).medicine;
      expect(medicine.drugName, 'Ibuprofen');
      expect(medicine.dosage, '400 mg');
      expect(medicine.expiryDate, DateTime(2028, 10, 31));
    });
  });
}
