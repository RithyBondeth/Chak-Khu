import '../entities/parsed_medicine.dart';

/// Deterministic Khmer + English medical label parser with a low-confidence
/// safety guardrail (Section 5 & Section 9 of the Technical Specification).
class MedicalLabelParser {
  const MedicalLabelParser({this.minimumConfidence = 0.70});

  final double minimumConfidence;

  static const String unclearMessage =
      'Text is blurry — please rescan or verify.';

  static const Map<String, String> _khmerDigits = {
    '០': '0',
    '១': '1',
    '២': '2',
    '៣': '3',
    '៤': '4',
    '៥': '5',
    '៦': '6',
    '៧': '7',
    '៨': '8',
    '៩': '9',
  };

  /// Matches expiration dates in Khmer and Latin formats:
  /// - DD/MM/YYYY or DD-MM-YY
  /// - MM/YYYY or MM/YY
  /// - YYYY-MM-DD or YYYY/MM
  static final RegExp expRegex = RegExp(
    r'(?:EXP|EX|BB|USE\s*BY|BEST\s*BEFORE|ផុតកំណត់)?[:.\s]*'
    r'(?:'
    r'([0-3]?[0-9])[\/\-\.](1[0-2]|0?[1-9])[\/\-\.]((?:20)?[2-3][0-9])(?!\d)'
    r'|((?:20)?[2-3][0-9])[\/\-\.](1[0-2]|0?[1-9])(?:[\/\-\.]([0-3]?[0-9]))?(?!\d)'
    r'|(1[0-2]|0?[1-9])[\/\-\.]((?:20)?[2-3][0-9])(?!\d)'
    r')',
    caseSensitive: false,
  );

  /// Matches active dosages, concentrations, and units in English and Khmer.
  static final RegExp dosageRegex = RegExp(
    r'(\d+(?:\.\d+)?)\s*(mg|ml|mcg|µg|ug|g|iu|%|ថ្នាំគ្រាប់|គ្រាប់|មីលីក្រាម|មីលីលីត្រ)'
    r'(?:\s*\/\s*(\d+(?:\.\d+)?\s*(?:ml|g|ថ្នាំគ្រាប់|គ្រាប់|មីលីលីត្រ)))?',
    caseSensitive: false,
  );

  /// Converts Khmer numerals (`០`–`៩`) to ASCII digits (`0`–`9`) so regexes
  /// and date parsing work consistently across bilingual labels.
  static String normalizeNumerals(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_khmerDigits[char] ?? char);
    }
    return buffer.toString();
  }

  MedicineScanResult parse(String rawOcrText, double meanConfidence) {
    final trimmed = rawOcrText.trim();
    if (trimmed.isEmpty || meanConfidence < minimumConfidence) {
      return MedicineScanUnclear(
        message: unclearMessage,
        confidence: meanConfidence,
      );
    }

    final normalized = normalizeNumerals(trimmed);
    final expMatch = expRegex.firstMatch(normalized);
    final dosageMatch = dosageRegex.firstMatch(normalized);

    final lines = trimmed
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final drugName = lines.isNotEmpty ? lines.first : 'Unknown Medication';

    return MedicineScanParsed(
      ParsedMedicine(
        drugName: drugName,
        dosage: dosageMatch?.group(0)?.trim(),
        expiryDateRaw: expMatch?.group(0)?.trim(),
        expiryDate: expMatch == null ? null : _parseExpiryDate(expMatch),
        rawText: trimmed,
        meanConfidence: meanConfidence,
      ),
    );
  }

  DateTime? _parseExpiryDate(RegExpMatch match) {
    // Group set 1: DD/MM/YYYY (groups 1, 2, 3)
    if (match.group(1) != null &&
        match.group(2) != null &&
        match.group(3) != null) {
      final day = int.tryParse(match.group(1)!);
      final month = int.tryParse(match.group(2)!);
      final year = _expandYear(match.group(3)!);
      if (day != null &&
          month != null &&
          year != null &&
          month >= 1 &&
          month <= 12 &&
          day >= 1 &&
          day <= _daysInMonth(year, month)) {
        return DateTime(year, month, day);
      }
      return null;
    }

    // Group set 2: YYYY-MM(-DD) (groups 4, 5, optional 6)
    if (match.group(4) != null && match.group(5) != null) {
      final year = _expandYear(match.group(4)!);
      final month = int.tryParse(match.group(5)!);
      final day = match.group(6) != null
          ? int.tryParse(match.group(6)!)
          : (year != null && month != null ? _daysInMonth(year, month) : null);
      if (day != null &&
          month != null &&
          year != null &&
          month >= 1 &&
          month <= 12 &&
          day >= 1 &&
          day <= _daysInMonth(year, month)) {
        return DateTime(year, month, day);
      }
      return null;
    }

    // Group set 3: MM/YYYY or MM/YY (groups 7, 8)
    if (match.group(7) != null && match.group(8) != null) {
      final month = int.tryParse(match.group(7)!);
      final year = _expandYear(match.group(8)!);
      if (month != null && year != null && month >= 1 && month <= 12) {
        return DateTime(year, month, _daysInMonth(year, month));
      }
    }

    return null;
  }

  int? _expandYear(String raw) {
    final parsed = int.tryParse(raw);
    if (parsed == null) return null;
    return parsed < 100 ? 2000 + parsed : parsed;
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;
}
