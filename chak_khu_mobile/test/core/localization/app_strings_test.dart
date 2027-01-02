import 'dart:io';
import 'dart:ui';

import 'package:chak_khu_mobile/core/localization/app_language.dart';
import 'package:chak_khu_mobile/core/localization/app_strings.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote.dart';
import 'package:chak_khu_mobile/features/currency/domain/entities/banknote_recognition.dart';
import 'package:chak_khu_mobile/features/currency/presentation/currency_text.dart';
import 'package:chak_khu_mobile/features/medicine/domain/entities/parsed_medicine.dart';
import 'package:chak_khu_mobile/features/medicine/domain/services/medical_label_parser.dart';
import 'package:chak_khu_mobile/features/medicine/presentation/medicine_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const english = AppStrings.english;
  const khmer = AppStrings(AppLanguage.khmer);
  final now = DateTime(2027, 1, 1);

  ParsedMedicine medicine({String? dosage, String? raw, DateTime? expiry}) =>
      ParsedMedicine(
        drugName: 'Paracetamol',
        dosage: dosage,
        expiryDateRaw: raw,
        expiryDate: expiry,
        rawText: 'Paracetamol',
        meanConfidence: 0.9,
      );

  test('the phone language is used, with Khmer as the fallback', () {
    expect(AppLanguage.forDevice(const Locale('km', 'KH')), AppLanguage.khmer);
    expect(
      AppLanguage.forDevice(const Locale('en', 'US')),
      AppLanguage.english,
    );
    expect(AppLanguage.forDevice(const Locale('fr')), AppLanguage.khmer);
  });

  test('announces banknotes in each language', () {
    const riel = Banknote(currency: CurrencyCode.khr, denomination: 50000);
    const oneDollar = Banknote(currency: CurrencyCode.usd, denomination: 1);
    const dollars = Banknote(currency: CurrencyCode.usd, denomination: 20);

    expect(english.banknoteSentence(riel), '50000 Cambodian riel.');
    expect(english.banknoteSentence(oneDollar), '1 US dollar.');
    expect(english.banknoteSentence(dollars), '20 US dollars.');
    expect(khmer.banknoteSentence(riel), '50000 រៀល។');
    expect(khmer.banknoteSentence(dollars), '20 ដុល្លារអាមេរិក។');
    expect(
      khmer.recognition(
        const BanknoteRecognized(banknote: riel, confidence: 0.96),
      ),
      '50000 រៀល។ ភាពជាក់លាក់ 96 ភាគរយ។',
    );
  });

  test('warns about expiry in each language', () {
    final expired = medicine(
      dosage: '500 mg',
      raw: 'EXP 12/2026',
      expiry: DateTime(2026, 12, 31),
    );
    final soon = medicine(raw: 'EXP 20/01/2027', expiry: DateTime(2027, 1, 20));

    expect(
      english.spokenMedicine(expired, now),
      'Paracetamol. Dosage: 500 mg. Warning: expired medication. '
      'Expiry date: EXP 12/2026. Assistive reading tool only. '
      'Always verify with a pharmacist or doctor.',
    );
    expect(
      english.spokenMedicine(soon, now),
      contains('expires within 30 days'),
    );

    final khmerExpired = khmer.spokenMedicine(expired, now);
    expect(khmerExpired, contains('ប្រយ័ត្ន! ថ្នាំនេះផុតកំណត់ហើយ'));
    expect(khmerExpired, contains('500 mg'));
    expect(khmerExpired, contains('EXP 12/2026'));
    expect(khmerExpired, contains('ឱសថការី'));
    expect(khmer.spokenMedicine(soon, now), contains('ក្នុងរយៈពេល 30 ថ្ងៃ'));
  });

  test('says when dosage and expiry are missing, in each language', () {
    final unknown = medicine();
    expect(
      english.spokenMedicine(unknown, now),
      allOf(
        contains('Dosage not detected'),
        contains('Expiry date not detected'),
      ),
    );
    expect(
      khmer.spokenMedicine(unknown, now),
      allOf(contains('រកមិនឃើញកម្រិតថ្នាំ'), contains('រកមិនឃើញថ្ងៃផុតកំណត់')),
    );
  });

  test('translates only the placeholders in stored history', () {
    final parsed = const MedicalLabelParser().parse('EXP 12/2028', 0.9);
    final stored = english.medicineSummary(
      (parsed as MedicineScanParsed).medicine,
    );
    expect(stored, 'Unknown Medication · Dosage not detected');
    expect(
      khmer.storedText(stored),
      'មិនស្គាល់ឈ្មោះថ្នាំ · រកមិនឃើញកម្រិតថ្នាំ',
    );
    expect(khmer.storedText('Ibuprofen · 400 mg'), 'Ibuprofen · 400 mg');
    expect(khmer.storedText('20,000 ៛'), '20,000 ៛');
  });

  test('every Khmer entry in the text file is written in Khmer', () {
    final source = File(
      'lib/core/localization/app_strings.dart',
    ).readAsStringSync();
    final letters = RegExp(r'[\u1780-\u17FF]');
    final calls = source.split(RegExp(r'=>\s*_t\(')).skip(1);
    expect(calls.length, greaterThan(100));
    for (final call in calls) {
      final entry = call.split(RegExp(r'\n\s*(?:String|///|//) ')).first;
      expect(letters.hasMatch(entry), isTrue, reason: entry);
    }
  });
}
