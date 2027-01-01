import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'application/use_cases/scan_medicine_label.dart';
import 'data/ocr/on_device_ocr_engine.dart';
import 'data/repositories/on_device_medicine_ocr_repository.dart';
import 'domain/repositories/medicine_ocr_repository.dart';
import 'domain/services/medical_label_parser.dart';

final medicalLabelParserProvider = Provider<MedicalLabelParser>(
  (ref) => const MedicalLabelParser(),
);

final onDeviceOcrEngineProvider = Provider<OnDeviceOcrEngine>(
  (ref) => const UnavailableOcrEngine(),
);

final medicineOcrRepositoryProvider = Provider<MedicineOcrRepository>((ref) {
  return OnDeviceMedicineOcrRepository(
    engine: ref.watch(onDeviceOcrEngineProvider),
    parser: ref.watch(medicalLabelParserProvider),
  );
});

final scanMedicineLabelProvider = Provider<ScanMedicineLabel>((ref) {
  return ScanMedicineLabel(ref.watch(medicineOcrRepositoryProvider));
});
