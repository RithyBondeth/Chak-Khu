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

  static const Map<String, int> _months = {
    'JAN': 1,
    'FEB': 2,
    'MAR': 3,
    'APR': 4,
    'MAY': 5,
    'JUN': 6,
    'JUL': 7,
    'AUG': 8,
    'SEP': 9,
    'OCT': 10,
    'NOV': 11,
    'DEC': 12,
  };

  /// Matches an expiry keyword and the punctuation after it. Dates without one
  /// are never treated as expiry dates: they may be manufacture dates or lots.
  static final RegExp _expiryLabel = RegExp(
    r'(?<![A-Z])(?:EXP(?:IRY|IRES|IRATION)?|EX|BB|USE\s*BY|BEST\s*BEFORE)'
    r'\.?(?:\s*DATE)?[\s:.=\-៖]*'
    r'|ផុតកំណត់[\s:.=\-៖]*',
    caseSensitive: false,
  );

  /// Matches another field's keyword, with no value, right before an expiry
  /// keyword (`MFG/EXP:`), so the date that follows may belong to that field.
  static final RegExp _otherFieldBeforeExpiry = RegExp(
    r'(?<![A-Z])(?:MFG|MFD|MANUFACTURED|PROD|LOT|BATCH|B\.?\s*NO)'
    r'\.?(?:\s*(?:DATE|NO))?[\s:./&|,\-]*$',
    caseSensitive: false,
  );

  static const String _dateEnd = r'(?!\d|[\/\-.]\d)';
  static const String _separator = r'[ \t]*[\/\-.][ \t]*';
  static const String _monthName =
      r'(?<monthName>JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)[A-Z]*';

  /// Supported date layouts, tried in order directly after an expiry keyword.
  static final List<RegExp> _datePatterns = [
    // 15/02/2027, 15-02-27
    '(?<day>\\d{1,2})$_separator(?<month>\\d{1,2})$_separator'
        '(?<year>20\\d{2}|[1-9]\\d)$_dateEnd',
    // 2026-12-31, 2026/12
    '(?<year>20\\d{2}|[23]\\d)[\\/\\-.](?<month>1[0-2]|0?[1-9])'
        '(?:[\\/\\-.](?<day>\\d{1,2}))?$_dateEnd',
    // 08/2027, 08/27
    '(?<month>1[0-2]|0?[1-9])$_separator'
        '(?<year>20\\d{2}|[1-9]\\d)$_dateEnd',
    // 15 02 2027, 08 2027: spaces alone need an unambiguous four-digit year
    '(?:(?<day>\\d{1,2})[ \\t]+)?(?<month>1[0-2]|0?[1-9])[ \\t]+'
        '(?<year>20\\d{2})$_dateEnd',
    // 15 DEC 2026, DEC 2026, DEC-26
    '(?:(?<day>\\d{1,2})[ \\t\\/\\-.]*)?$_monthName[ \\t\\/\\-.,]*'
        '(?<year>20\\d{2}|[1-9]\\d)$_dateEnd',
  ].map((source) => RegExp(source, caseSensitive: false)).toList();

  static const String _number =
      r'(?:\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:[.,]\d+)?)';
  static const String _unit =
      r'(?:(?:mg|ml|mcg|µg|μg|ug|g|iu)(?![A-Za-z])|%'
      r'|ថ្នាំគ្រាប់|គ្រាប់|មីលីក្រាម|មីលីលីត្រ)';

  /// Matches active dosages, concentrations, and units in English and Khmer,
  /// including `1,000mg`, `250mg/5ml`, `10mg/ml`, and `875mg/125mg`.
  ///
  /// A number starting with `00` is the tail of a badly read larger number.
  static final RegExp _dosage = RegExp(
    '(?<![A-Za-z\\d.,/])(?!00)$_number(?:[ \\t]*/[ \\t]*$_number)*'
    '[ \\t]*$_unit'
    '(?:[ \\t]*[/+][ \\t]*(?:$_number[ \\t]*)?$_unit)*',
    caseSensitive: false,
  );

  /// Distinguishes a strength from a bottle volume or tablet count.
  static final RegExp _strengthUnit = RegExp(
    r'(?:mg|mcg|µg|μg|ug|g|iu)(?![A-Za-z])|%|មីលីក្រាម',
    caseSensitive: false,
  );

  static final RegExp _manufacturerLine = RegExp(
    r'\b(?:PHARMA|PHARMACEUTICALS?|LABORATORY|LABORATORIES|LTD|LIMITED|INC'
    r'|CORP|CORPORATION|GMBH|MANUFACTURED|MANUFACTURER)\b|ក្រុមហ៊ុន',
    caseSensitive: false,
  );

  /// Lines that describe the pack or its handling instead of the medicine.
  static final RegExp _nonNameLine = RegExp(
    r'^(?:(?:EXP|EXPIRY|EXPIRES|EXPIRATION|EX|BB|MFG|MFD|LOT|BATCH)\b'
    r'|USE\s*BY\b|BEST\s*BEFORE\b|ផុតកំណត់|B\.?\s*NO\b'
    r'|(?:PACK|BOX|BOTTLE|STRIP|BLISTER)\s+OF\b'
    r'|\d+\s*(?:X\s*\d+\s*)?(?:[A-Z\-]+\s+)?(?:TABLETS?|TABS?|CAPSULES?|CAPS?)\b'
    r'|RX\s+ONLY\b|KEEP\s+OUT\b|STORE\s)',
    caseSensitive: false,
  );

  static final RegExp _letters = RegExp(r'\p{L}', unicode: true);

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
    final expiry = _findExpiry(normalized);

    return MedicineScanParsed(
      ParsedMedicine(
        drugName: _findDrugName(trimmed),
        dosage: _findDosage(normalized),
        expiryDateRaw: expiry?.raw,
        expiryDate: expiry?.date,
        rawText: trimmed,
        meanConfidence: meanConfidence,
      ),
    );
  }

  /// Returns the labelled expiry date, or null when there is none or when the
  /// label is ambiguous. A wrong date is more harmful than a missing one.
  ({String raw, DateTime? date})? _findExpiry(String text) {
    ({String raw, DateTime? date})? found;
    for (final label in _expiryLabel.allMatches(text)) {
      RegExpMatch? value;
      for (final pattern in _datePatterns) {
        value = pattern.matchAsPrefix(text, label.end) as RegExpMatch?;
        if (value != null) break;
      }
      if (value == null || _mayBelongToOtherField(text, label)) continue;

      final raw = text
          .substring(label.start, value.end)
          .replaceAll(RegExp(r'\s+'), ' ');
      final date = _parseDate(value);
      if (found?.date != null && date != null && found!.date != date) {
        return null;
      }
      if (found?.date == null) found = (raw: raw, date: date);
    }
    return found;
  }

  bool _mayBelongToOtherField(String text, Match label) {
    final other = _otherFieldBeforeExpiry.firstMatch(
      text.substring(0, label.start),
    );
    if (other == null) return false;
    final sameLineAsLabel = !other.group(0)!.contains('\n');
    final dateOnLaterLine = label.group(0)!.contains('\n');
    return sameLineAsLabel || dateOnLaterLine;
  }

  /// Prefers a strength (`400mg`) over a pack size (`20 គ្រាប់`, `100ml`).
  String? _findDosage(String text) {
    final matches = _dosage
        .allMatches(text)
        .map((match) => match.group(0)!.trim())
        .toList();
    if (matches.isEmpty) return null;
    return matches.firstWhere(
      _strengthUnit.hasMatch,
      orElse: () => matches.first,
    );
  }

  String _findDrugName(String text) {
    for (final rawLine in text.split('\n')) {
      final line = rawLine.trim();
      if (_nonNameLine.hasMatch(line)) continue;

      final normalized = normalizeNumerals(line);
      final withoutDosage = normalized.replaceAll(_dosage, '');
      if (_letters.allMatches(withoutDosage).length < 2) continue;

      // "Paracetamol 500mg (ABC Pharma)" still names the medicine.
      final hasDosage = withoutDosage != normalized;
      if (!hasDosage && _manufacturerLine.hasMatch(line)) continue;
      return line;
    }
    return 'Unknown Medication';
  }

  DateTime? _parseDate(RegExpMatch match) {
    final names = match.groupNames;
    String? group(String name) =>
        names.contains(name) ? match.namedGroup(name) : null;

    final parsedYear = int.parse(group('year')!);
    final year = parsedYear < 100 ? 2000 + parsedYear : parsedYear;
    final monthName = group('monthName');
    var month = monthName == null
        ? int.parse(group('month')!)
        : _months[monthName.toUpperCase()]!;
    final rawDay = group('day');
    var day = rawDay == null ? null : int.parse(rawDay);

    // 12/31/2026 can only be month-first; otherwise day-first is assumed.
    if (day != null && month > 12 && day <= 12) (day, month) = (month, day);
    if (month < 1 || month > 12) return null;

    // Without a day, the medicine is usable until the end of the month.
    final lastDay = DateTime(year, month + 1, 0).day;
    day ??= lastDay;
    if (day < 1 || day > lastDay) return null;
    return DateTime(year, month, day);
  }
}
