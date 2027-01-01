class SavedMedicine {
  const SavedMedicine({
    required this.id,
    required this.drugName,
    required this.updatedAt,
    this.dosage,
    this.expiryDate,
    this.notes,
    this.audioNotePath,
  });

  final int id;
  final String drugName;
  final String? dosage;
  final String? expiryDate;
  final String? notes;
  final String? audioNotePath;
  final DateTime updatedAt;

  String get dosageLabel => dosage ?? 'Dosage not detected';
  String get expiryLabel => expiryDate ?? 'Expiry not detected';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SavedMedicine &&
          other.id == id &&
          other.drugName == drugName &&
          other.dosage == dosage &&
          other.expiryDate == expiryDate &&
          other.notes == notes &&
          other.audioNotePath == audioNotePath &&
          other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    drugName,
    dosage,
    expiryDate,
    notes,
    audioNotePath,
    updatedAt,
  );
}
