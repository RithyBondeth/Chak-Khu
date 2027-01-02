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

      // The note stays in view until the cooldown ends.
      TemporalConsensusResult afterCooldown = const ConsensusPending();
      for (var ms = 1650; ms <= 2300; ms += 130) {
        afterCooldown = filter.addFrame(
          banknote: khr50k,
          confidence: 0.95,
          timestamp: t0.add(Duration(milliseconds: ms)),
        );
      }
      expect(afterCooldown, isA<ConsensusAnnounce>());
      expect((first as ConsensusAnnounce).isRepeat, isFalse);
      expect((afterCooldown as ConsensusAnnounce).isRepeat, isTrue);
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

    TemporalConsensusResult sight(
      TemporalSmoothingFilter filter,
      int milliseconds, {
      Banknote? banknote = khr50k,
    }) => filter.addFrame(
      banknote: banknote,
      confidence: 0.95,
      timestamp: t0.add(Duration(milliseconds: milliseconds)),
    );

    test('does not combine old sightings with a much later one', () {
      for (final emptyFramesBetween in [true, false]) {
        final filter = TemporalSmoothingFilter();
        for (var i = 0; i < 3; i++) {
          sight(filter, i * 150);
        }
        if (emptyFramesBetween) {
          for (var ms = 450; ms < 30000; ms += 150) {
            sight(filter, ms, banknote: null);
          }
        }
        expect(sight(filter, 30000), isA<ConsensusPending>());
      }
    });

    test('tolerates a few unreadable frames within one sighting', () {
      final filter = TemporalSmoothingFilter();
      sight(filter, 0);
      sight(filter, 150);
      sight(filter, 300, banknote: null);
      sight(filter, 450, banknote: null);
      sight(filter, 600);
      expect(sight(filter, 750), isA<ConsensusAnnounce>());
    });

    test('treats the same note shown again later as a new sighting', () {
      final filter = TemporalSmoothingFilter();
      for (var i = 0; i < 4; i++) {
        sight(filter, i * 150);
      }
      TemporalConsensusResult last = const ConsensusPending();
      for (var i = 0; i < 4; i++) {
        last = sight(filter, 10000 + i * 150);
      }
      expect((last as ConsensusAnnounce).isRepeat, isFalse);
    });

    test('markAnnounced starts the cooldown', () {
      final filter = TemporalSmoothingFilter()..markAnnounced(khr50k, t0);
      for (var i = 1; i < 4; i++) {
        sight(filter, i * 150);
      }
      expect(sight(filter, 600), isA<ConsensusSuppressedByCooldown>());
    });
  });
}
