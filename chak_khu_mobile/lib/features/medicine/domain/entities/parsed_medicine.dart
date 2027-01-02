enum ExpiryAlertLevel { safe, expiringSoon, expired, unknown }

class ParsedMedicine {
  const ParsedMedicine({
    required this.drugName,
    required this.rawText,
    required this.meanConfidence,
    this.dosage,
    this.expiryDateRaw,
    this.expiryDate,
  });

  final String drugName;
  final String? dosage;
  final String? expiryDateRaw;
  final DateTime? expiryDate;
  final String rawText;
  final double meanConfidence;

  ExpiryAlertLevel expiryAlertLevel(DateTime now) {
    final expiry = expiryDate;
    if (expiry == null) return ExpiryAlertLevel.unknown;
    final today = DateTime(now.year, now.month, now.day);
    final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
    if (expiryDay.isBefore(today)) return ExpiryAlertLevel.expired;
    if (expiryDay.difference(today).inDays <= 30) {
      return ExpiryAlertLevel.expiringSoon;
    }
    return ExpiryAlertLevel.safe;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParsedMedicine &&
          other.drugName == drugName &&
          other.dosage == dosage &&
          other.expiryDateRaw == expiryDateRaw &&
          other.expiryDate == expiryDate &&
          other.rawText == rawText &&
          other.meanConfidence == meanConfidence;

  @override
  int get hashCode => Object.hash(
    drugName,
    dosage,
    expiryDateRaw,
    expiryDate,
    rawText,
    meanConfidence,
  );
}

sealed class MedicineScanResult {
  const MedicineScanResult();
}

final class MedicineScanParsed extends MedicineScanResult {
  const MedicineScanParsed(this.medicine);

  final ParsedMedicine medicine;
}

final class MedicineScanUnclear extends MedicineScanResult {
  const MedicineScanUnclear({required this.confidence});

  final double confidence;
}

final class MedicineOcrUnavailable extends MedicineScanResult {
  const MedicineOcrUnavailable();
}
