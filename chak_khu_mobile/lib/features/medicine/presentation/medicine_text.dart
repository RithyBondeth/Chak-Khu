import '../../../core/localization/app_strings.dart';
import '../domain/entities/parsed_medicine.dart';

extension MedicineText on AppStrings {
  String drugName(ParsedMedicine medicine) => storedText(medicine.drugName);

  String dosage(ParsedMedicine medicine) =>
      medicine.dosage ?? dosageNotDetected;

  String expiry(ParsedMedicine medicine) =>
      medicine.expiryDateRaw ?? expiryNotDetected;

  String medicineSummary(ParsedMedicine medicine) =>
      '${drugName(medicine)} · ${dosage(medicine)}';

  String expiryBadgeFor(ExpiryAlertLevel level) => switch (level) {
    ExpiryAlertLevel.expired => expiredBadge,
    ExpiryAlertLevel.expiringSoon => expiringSoonBadge,
    ExpiryAlertLevel.safe => expiryBadge,
    ExpiryAlertLevel.unknown => expiryUnknownBadge,
  };

  /// Safety-prioritized spoken readout:
  /// Drug Name -> Dosage / Strength -> Expiration Date -> verification advice.
  String spokenMedicine(ParsedMedicine medicine, DateTime now) {
    final dosageValue = medicine.dosage;
    final expiryValue = expiry(medicine);
    return [
      '${drugName(medicine)}$fullStop',
      dosageValue == null ? noDosageSentence : dosageSentence(dosageValue),
      switch (medicine.expiryAlertLevel(now)) {
        ExpiryAlertLevel.expired => expiredSentence(expiryValue),
        ExpiryAlertLevel.expiringSoon => expiringSoonSentence(expiryValue),
        ExpiryAlertLevel.safe => expirySentence(expiryValue),
        ExpiryAlertLevel.unknown => noExpirySentence,
      },
      verifySentence,
    ].join(' ');
  }
}
