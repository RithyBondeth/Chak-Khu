enum CurrencyCode { khr, usd }

class Banknote {
  const Banknote({required this.currency, required this.denomination});

  final CurrencyCode currency;
  final int denomination;

  String get spokenLabel => switch (currency) {
    CurrencyCode.khr => '$denomination Cambodian riel',
    CurrencyCode.usd => '$denomination US dollars',
  };

  String get displayLabel => switch (currency) {
    CurrencyCode.khr => '$denomination ៛',
    CurrencyCode.usd => '\$$denomination',
  };
}
