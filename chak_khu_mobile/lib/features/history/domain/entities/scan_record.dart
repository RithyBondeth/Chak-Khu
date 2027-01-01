enum ScanMode { currency, medicineLabel }

class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.mode,
    required this.parsedSummary,
    required this.confidence,
    required this.createdAt,
    this.rawText,
    this.currencyCode,
    this.denomination,
  });

  final int id;
  final ScanMode mode;
  final String? rawText;
  final String parsedSummary;
  final String? currencyCode;
  final int? denomination;
  final double confidence;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanRecord &&
          other.id == id &&
          other.mode == mode &&
          other.rawText == rawText &&
          other.parsedSummary == parsedSummary &&
          other.currencyCode == currencyCode &&
          other.denomination == denomination &&
          other.confidence == confidence &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    mode,
    rawText,
    parsedSummary,
    currencyCode,
    denomination,
    confidence,
    createdAt,
  );
}
