import 'package:chak_khu_mobile/features/currency/domain/entities/banknote.dart';
import 'package:chak_khu_mobile/features/currency/domain/services/temporal_smoothing_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const khr50k = Banknote(currency: CurrencyCode.khr, denomination: 50000);
  const usd20 = Banknote(currency: CurrencyCode.usd, denomination: 20);
  final t0 = DateTime.utc(2026, 1, 1, 12, 0, 0);

  group('TemporalSmoothingFilter', () {
    test('drops low-confidence and background_negative frames', () {
      final filter = TemporalSmoothingFilter();

      for (var i = 0; i < 6; i++) {
        final result = filter.addFrame(
          banknote: khr50k,
          confidence: 0.84,
          timestamp: t0.add(Duration(milliseconds: i * 150)),
        );
        expect(result, isA<ConsensusPending>());
      }

      for (var i = 0; i < 6; i++) {
        final result = filter.addFrame(
          banknote: null,
          confidence: 0.99,
          timestamp: t0.add(Duration(milliseconds: 1000 + i * 150)),
        );
        expect(result, isA<ConsensusPending>());
      }
    });

    test('announces once 4 of 5 frames agree, tolerating 1 outlier', () {
      final filter = TemporalSmoothingFilter();

      expect(
        filter.addFrame(banknote: khr50k, confidence: 0.90, timestamp: t0),
        isA<ConsensusPending>(),
      );
      expect(
        filter.addFrame(
          banknote: usd20,
          confidence: 0.91,
          timestamp: t0.add(const Duration(milliseconds: 150)),
        ),
        isA<ConsensusPending>(),
      );
      expect(
        filter.addFrame(
          banknote: khr50k,
          confidence: 0.92,
          timestamp: t0.add(const Duration(milliseconds: 300)),
        ),
        isA<ConsensusPending>(),
      );
      expect(
        filter.addFrame(
          banknote: khr50k,
          confidence: 0.94,
          timestamp: t0.add(const Duration(milliseconds: 450)),
        ),
        isA<ConsensusPending>(),
      );

      final result = filter.addFrame(
        banknote: khr50k,
        confidence: 0.96,
        timestamp: t0.add(const Duration(milliseconds: 600)),
      );
      expect(result, isA<ConsensusAnnounce>());
      final announced = result as ConsensusAnnounce;
      expect(announced.banknote, khr50k);
      expect(announced.confidence, closeTo(0.93, 0.0001));
    });

    test('suppresses repeat announcements during 2000ms cooldown', () {
      final filter = TemporalSmoothingFilter();

      for (var i = 0; i < 3; i++) {
        filter.addFrame(
          banknote: khr50k,
          confidence: 0.95,
          timestamp: t0.add(Duration(milliseconds: i * 100)),
        );
      }

      final first = filter.addFrame(
        banknote: khr50k,
        confidence: 0.95,
        timestamp: t0.add(const Duration(milliseconds: 300)),
      );
      expect(first, isA<ConsensusAnnounce>());

      final suppressed = filter.addFrame(
        banknote: khr50k,
        confidence: 0.95,
        timestamp: t0.add(const Duration(milliseconds: 1500)),
      );
      expect(suppressed, isA<ConsensusSuppressedByCooldown>());

      final afterCooldown = filter.addFrame(
        banknote: khr50k,
        confidence: 0.95,
        timestamp: t0.add(const Duration(milliseconds: 2300)),
      );
      expect(afterCooldown, isA<ConsensusAnnounce>());
    });

    test('announces a different banknote without waiting for cooldown', () {
      final filter = TemporalSmoothingFilter();

      for (var i = 0; i < 4; i++) {
        filter.addFrame(
          banknote: khr50k,
          confidence: 0.95,
          timestamp: t0.add(Duration(milliseconds: i * 100)),
        );
      }

      TemporalConsensusResult last = const ConsensusPending();
      for (var i = 0; i < 4; i++) {
        last = filter.addFrame(
          banknote: usd20,
          confidence: 0.96,
          timestamp: t0.add(Duration(milliseconds: 500 + i * 100)),
        );
      }
      expect(last, isA<ConsensusAnnounce>());
      expect((last as ConsensusAnnounce).banknote, usd20);
    });

    test('reset clears ring buffer and cooldown state', () {
      final filter = TemporalSmoothingFilter();

      for (var i = 0; i < 4; i++) {
        filter.addFrame(
          banknote: khr50k,
          confidence: 0.95,
          timestamp: t0.add(Duration(milliseconds: i * 100)),
        );
      }

      filter.reset();

      for (var i = 0; i < 3; i++) {
        expect(
          filter.addFrame(
            banknote: khr50k,
            confidence: 0.95,
            timestamp: t0.add(Duration(milliseconds: 500 + i * 100)),
          ),
          isA<ConsensusPending>(),
        );
      }
      expect(
        filter.addFrame(
          banknote: khr50k,
          confidence: 0.95,
          timestamp: t0.add(const Duration(milliseconds: 800)),
        ),
        isA<ConsensusAnnounce>(),
      );
    });
  });
}
