import 'package:chak_khu_mobile/features/currency/domain/entities/banknote.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Banknote', () {
    test('formats KHR and USD display and spoken labels', () {
      const riel50k = Banknote(currency: CurrencyCode.khr, denomination: 50000);
      const usd1 = Banknote(currency: CurrencyCode.usd, denomination: 1);
      const usd20 = Banknote(currency: CurrencyCode.usd, denomination: 20);

      expect(riel50k.displayLabel, '50,000 ៛');
      expect(riel50k.spokenLabel, '50000 Cambodian riel');
      expect(usd1.displayLabel, r'$1');
      expect(usd1.spokenLabel, '1 US dollar');
      expect(usd20.displayLabel, r'$20');
      expect(usd20.spokenLabel, '20 US dollars');
    });

    test('maps denominations to specification haptic tiers', () {
      expect(
        const Banknote(currency: CurrencyCode.khr, denomination: 50).hapticTier,
        BanknoteHapticTier.smallKhr,
      );
      expect(
        const Banknote(
          currency: CurrencyCode.khr,
          denomination: 2000,
        ).hapticTier,
        BanknoteHapticTier.smallKhr,
      );
      expect(
        const Banknote(
          currency: CurrencyCode.khr,
          denomination: 5000,
        ).hapticTier,
        BanknoteHapticTier.mediumKhr,
      );
      expect(
        const Banknote(
          currency: CurrencyCode.khr,
          denomination: 20000,
        ).hapticTier,
        BanknoteHapticTier.mediumKhr,
      );
      expect(
        const Banknote(
          currency: CurrencyCode.khr,
          denomination: 30000,
        ).hapticTier,
        BanknoteHapticTier.largeKhr,
      );
      expect(
        const Banknote(
          currency: CurrencyCode.khr,
          denomination: 200000,
        ).hapticTier,
        BanknoteHapticTier.largeKhr,
      );
      expect(
        const Banknote(currency: CurrencyCode.usd, denomination: 100).hapticTier,
        BanknoteHapticTier.usd,
      );
    });

    test('implements value equality and hashCode', () {
      const a = Banknote(currency: CurrencyCode.khr, denomination: 10000);
      const b = Banknote(currency: CurrencyCode.khr, denomination: 10000);
      const c = Banknote(currency: CurrencyCode.usd, denomination: 10);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
