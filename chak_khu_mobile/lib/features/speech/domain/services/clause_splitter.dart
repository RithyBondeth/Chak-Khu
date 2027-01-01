/// Splits mixed Khmer and English text into speakable clauses/sentences for
/// low-latency streaming TTS synthesis (Section 5 of the Technical Spec).
///
/// Delimiters:
/// - Khmer: `។` (khan), `៕` (bariyoosan), `៖` (camnuc pii kuuh)
/// - English: `.`, `?`, `!` (preserving decimals like `0.85` and `500.5 mg`)
/// - Line breaks (`\n`)
class ClauseSplitter {
  const ClauseSplitter();

  static const Set<String> _khmerDelimiters = {'។', '៕', '៖'};
  static const Set<String> _englishDelimiters = {'.', '?', '!'};

  List<String> split(String text) {
    final normalized = text.trim();
    if (normalized.isEmpty) return const [];

    final clauses = <String>[];
    final current = StringBuffer();
    final chars = normalized.split('');

    for (var i = 0; i < chars.length; i++) {
      final char = chars[i];

      if (char == '\n' || char == '\r') {
        _flush(current, clauses);
        continue;
      }

      current.write(char);

      if (_khmerDelimiters.contains(char)) {
        _flush(current, clauses);
        continue;
      }

      if (_englishDelimiters.contains(char)) {
        final isDecimal =
            char == '.' &&
            i > 0 &&
            i + 1 < chars.length &&
            _isDigit(chars[i - 1]) &&
            _isDigit(chars[i + 1]);
        if (!isDecimal) {
          _flush(current, clauses);
        }
      }
    }

    _flush(current, clauses);
    return clauses;
  }

  static void _flush(StringBuffer buffer, List<String> clauses) {
    final trimmed = buffer.toString().trim();
    if (trimmed.isNotEmpty) {
      clauses.add(trimmed);
    }
    buffer.clear();
  }

  static bool _isDigit(String char) {
    if (char.length != 1) return false;
    final code = char.codeUnitAt(0);
    return code >= 0x30 && code <= 0x39;
  }
}
