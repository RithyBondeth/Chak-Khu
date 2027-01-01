import 'package:chak_khu_mobile/features/medicine/domain/entities/parsed_medicine.dart';
import 'package:chak_khu_mobile/features/medicine/domain/services/medical_label_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = MedicalLabelParser();

  group('MedicalLabelParser', () {
    test('rejects OCR below 0.70 confidence or empty text', () {
      final lowConfidence = parser.parse('Paracetamol 500mg\nEXP 08/2027', 0.69);
      expect(lowConfidence, isA<MedicineScanUnclear>());
      expect(
        (lowConfidence as MedicineScanUnclear).message,
        MedicalLabelParser.unclearMessage,
      );

      final empty = parser.parse('   \n  ', 0.95);
      expect(empty, isA<MedicineScanUnclear>());
    });

    test('parses English drug name, dosage, and MM/YYYY expiry', () {
      final result = parser.parse(
        'Paracetamol Tablets\n500 mg\nEXP 08/2027\nTake 1 tablet every 6 hours.',
        0.91,
      );

      expect(result, isA<MedicineScanParsed>());
      final medicine = (result as MedicineScanParsed).medicine;
      expect(medicine.drugName, 'Paracetamol Tablets');
      expect(medicine.dosage, '500 mg');
      expect(medicine.expiryDateRaw, 'EXP 08/2027');
      expect(medicine.expiryDate, DateTime(2027, 8, 31));
    });

    test('normalizes Khmer numerals and parses bilingual Khmer labels', () {
      final result = parser.parse(
        'ប៉ារ៉ាសេតាម៉ុល\n៥០០ មីលីក្រាម\nផុតកំណត់ ១៥/០២/២០២៧',
        0.88,
      );

      expect(result, isA<MedicineScanParsed>());
      final medicine = (result as MedicineScanParsed).medicine;
      expect(medicine.drugName, 'ប៉ារ៉ាសេតាម៉ុល');
      expect(medicine.dosage, '500 មីលីក្រាម');
      expect(medicine.expiryDate, DateTime(2027, 2, 15));
    });

    test('parses ratio concentrations and ISO dates', () {
      final result = parser.parse(
        'Amoxicillin Oral Suspension\n250mg/5ml\nUSE BY 2026-12-31',
        0.85,
      );

      expect(result, isA<MedicineScanParsed>());
      final medicine = (result as MedicineScanParsed).medicine;
      expect(medicine.dosage, '250mg/5ml');
      expect(medicine.expiryDate, DateTime(2026, 12, 31));
    });

    test('classifies expired, expiring soon (<=30 days), safe, and unknown', () {
      final now = DateTime(2027, 1, 1);

      const expired = ParsedMedicine(
        drugName: 'A',
        rawText: 'A',
        meanConfidence: 0.9,
        expiryDateRaw: 'EXP 12/2026',
        expiryDate: null,
      );
      expect(expired.expiryAlertLevel(now), ExpiryAlertLevel.unknown);

      final past = ParsedMedicine(
        drugName: 'A',
        rawText: 'A',
        meanConfidence: 0.9,
        expiryDateRaw: 'EXP 12/2026',
        expiryDate: DateTime(2026, 12, 31),
      );
      expect(past.expiryAlertLevel(now), ExpiryAlertLevel.expired);
      expect(past.spokenSummary(now), contains('Warning: expired medication'));

      final soon = ParsedMedicine(
        drugName: 'B',
        rawText: 'B',
        meanConfidence: 0.9,
        expiryDateRaw: 'EXP 20/01/2027',
        expiryDate: DateTime(2027, 1, 20),
      );
      expect(soon.expiryAlertLevel(now), ExpiryAlertLevel.expiringSoon);
      expect(soon.spokenSummary(now), contains('expires within 30 days'));

      final safe = ParsedMedicine(
        drugName: 'C',
        rawText: 'C',
        meanConfidence: 0.9,
        expiryDateRaw: 'EXP 08/2027',
        expiryDate: DateTime(2027, 8, 31),
      );
      expect(safe.expiryAlertLevel(now), ExpiryAlertLevel.safe);
      expect(safe.spokenSummary(now), contains('pharmacist or doctor'));
    });
  });
}
