import 'package:chak_khu_mobile/features/medicine/domain/entities/parsed_medicine.dart';
import 'package:chak_khu_mobile/features/medicine/domain/services/medical_label_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = MedicalLabelParser();

  group('MedicalLabelParser', () {
    test('rejects OCR below 0.70 confidence or empty text', () {
      final lowConfidence = parser.parse(
        'Paracetamol 500mg\nEXP 08/2027',
        0.69,
      );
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

    test(
      'classifies expired, expiring soon (<=30 days), safe, and unknown',
      () {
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
        expect(
          past.spokenSummary(now),
          contains('Warning: expired medication'),
        );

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
      },
    );
  });

  ParsedMedicine parsed(String text) =>
      (parser.parse(text, 0.9) as MedicineScanParsed).medicine;

  group('expiry date', () {
    final readable = <String, DateTime>{
      'MFG 01/2025\nEXP 01/2028': DateTime(2028, 1, 31),
      'MFG: 01/2025 EXP: 01/2028': DateTime(2028, 1, 31),
      'EXP 01/2028\nMFG 01/2025': DateTime(2028, 1, 31),
      'Lot 05/28\nEXP 12/2026': DateTime(2026, 12, 31),
      'LOT A123 EXP 12/2026': DateTime(2026, 12, 31),
      'MFG:\nEXP: 01/2028': DateTime(2028, 1, 31),
      'EXP\n12/2026': DateTime(2026, 12, 31),
      'Expiry Date: 15/12/2026': DateTime(2026, 12, 15),
      'Exp. Date 12/26': DateTime(2026, 12, 31),
      'EXP12/2026': DateTime(2026, 12, 31),
      'EXP 12 / 2026': DateTime(2026, 12, 31),
      'EXP 12 2026': DateTime(2026, 12, 31),
      'EXP DEC 2026': DateTime(2026, 12, 31),
      'EXP: 15 December 2026': DateTime(2026, 12, 15),
      'EXP 15-DEC-26': DateTime(2026, 12, 15),
      'EXP 12/2019': DateTime(2019, 12, 31),
      'EXP 12/31/2026': DateTime(2026, 12, 31),
      'EXP 2026/12': DateTime(2026, 12, 31),
      'EXP 02/2028': DateTime(2028, 2, 29),
      'ផុតកំណត់៖ ១២/២០២៦': DateTime(2026, 12, 31),
      'EXP 12/2026\nEXP 31/12/2026': DateTime(2026, 12, 31),
    };
    readable.forEach((label, expected) {
      test('reads "${label.replaceAll('\n', ' | ')}"', () {
        expect(parsed('Paracetamol 500mg\n$label').expiryDate, expected);
      });
    });

    for (final label in [
      'MFG 15/03/2028',
      'Lot 05/28',
      '15/03/2028',
      'MFG/EXP: 01/2025 01/2028',
      'MFG EXP\n01/2025 01/2028',
      'MFG\nEXP\n01/2025\n01/2028',
      'LOT EXP\n05/28 12/2026',
      'EXP LOT\n05/28 12/2026',
      'EXP 12/2026\nEXP 12/2028',
      'EXP 31/02/2027',
      'EXP 13/2026',
      'Latex 12/2026',
    ]) {
      test('does not guess from "${label.replaceAll('\n', ' | ')}"', () {
        final medicine = parsed('Paracetamol 500mg\n$label');
        expect(medicine.expiryDate, isNull);
        expect(
          medicine.expiryAlertLevel(DateTime(2027)),
          ExpiryAlertLevel.unknown,
        );
      });
    }

    test('keeps the matched label text on one line for display', () {
      expect(parsed('Drug\nEXP\nDEC 2026').expiryDateRaw, 'EXP DEC 2026');
    });
  });

  group('dosage', () {
    <String, String?>{
      'Vit C 1,000mg': '1,000mg',
      'Vit D3 1,000.5 IU': '1,000.5 IU',
      'Syrup 2,5 mg': '2,5 mg',
      'Pack of 20 Gel caps\nIbuprofen 400mg': '400mg',
      '២០ គ្រាប់\nIbuprofen ៤០០ mg': '400 mg',
      'Syrup 100ml\n250mg/5ml': '250mg/5ml',
      'Morphine 10mg/ml': '10mg/ml',
      'Co-Amoxiclav 875mg/125mg': '875mg/125mg',
      'Co-trimoxazole 80/400 mg': '80/400 mg',
      'Vitamin B1 100 mg': '100 mg',
      'Hydrocortisone 1% cream': '1%',
      'Saline 500 ml': '500 ml',
      'Drug 1 000 mg': null,
      'Pack of 20 Gel caps': null,
    }.forEach((label, expected) {
      test('reads "${label.replaceAll('\n', ' | ')}" as $expected', () {
        expect(parsed(label).dosage, expected);
      });
    });
  });

  group('drug name', () {
    <String, String>{
      'ABC PHARMA CO LTD\nAmoxicillin\n500mg': 'Amoxicillin',
      'Pack of 20 Gel caps\nIbuprofen 400mg': 'Ibuprofen 400mg',
      '10 x 10 Tablets\nCetirizine': 'Cetirizine',
      'EXP 12/2028\nLOT A12\nAspirin': 'Aspirin',
      '500 mg\nParacetamol': 'Paracetamol',
      '៥០០ មីលីក្រាម\nប៉ារ៉ាសេតាម៉ុល': 'ប៉ារ៉ាសេតាម៉ុល',
      'Paracetamol 500mg (ABC Pharma)': 'Paracetamol 500mg (ABC Pharma)',
      'Zinc\n20 mg': 'Zinc',
      'ABC PHARMA LTD\nEXP 12/2028': 'Unknown Medication',
    }.forEach((label, expected) {
      test('reads "${label.replaceAll('\n', ' | ')}" as $expected', () {
        expect(parsed(label).drugName, expected);
      });
    });
  });
}
