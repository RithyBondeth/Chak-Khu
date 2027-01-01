enum CurrencyCode { khr, usd }

enum BanknoteHapticTier { smallKhr, mediumKhr, largeKhr, usd }

class Banknote {
  const Banknote({required this.currency, required this.denomination});

  final CurrencyCode currency;
  final int denomination;

  BanknoteHapticTier get hapticTier => switch (currency) {
    CurrencyCode.usd => BanknoteHapticTier.usd,
    CurrencyCode.khr when denomination <= 2000 => BanknoteHapticTier.smallKhr,
    CurrencyCode.khr when denomination <= 20000 => BanknoteHapticTier.mediumKhr,
    CurrencyCode.khr => BanknoteHapticTier.largeKhr,
  };

  String get spokenLabel => switch (currency) {
    CurrencyCode.khr => '$denomination Cambodian riel',
    CurrencyCode.usd =>
      denomination == 1 ? '1 US dollar' : '$denomination US dollars',
  };

  String get displayLabel => switch (currency) {
    CurrencyCode.khr => '${_formatWithCommas(denomination)} ៛',
    CurrencyCode.usd => '\$${_formatWithCommas(denomination)}',
  };

  static String _formatWithCommas(int value) {
    final raw = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buffer.write(',');
      buffer.write(raw[i]);
    }
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Banknote &&
          other.currency == currency &&
          other.denomination == denomination;

  @override
  int get hashCode => Object.hash(currency, denomination);

  @override
  String toString() => 'Banknote($currency, $denomination)';
}
