import 'package:chak_khu_mobile/core/accessibility/haptic_service.dart';
import 'package:chak_khu_mobile/core/accessibility/semantics_announcer.dart';
import 'package:chak_khu_mobile/core/app.dart';
import 'package:chak_khu_mobile/features/history/history_dependencies.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/in_memory_history_repository.dart';

class _FakeHapticDriver implements HapticDriver {
  final List<List<int>> playedPatterns = [];

  @override
  Future<void> playPattern(List<int> patternMs) async {
    playedPatterns.add(patternMs);
  }
}

class _FakeSemanticsAnnouncer implements SemanticsAnnouncer {
  final List<String> announcements = [];

  @override
  Future<void> announce(BuildContext context, String message) async {
    announcements.add(message);
  }
}

void main() {
  group('HapticService', () {
    test('plays exact specification millisecond patterns', () async {
      final driver = _FakeHapticDriver();
      final service = HapticService(driver: driver);

      await service.trigger(HapticEvent.systemReady);
      await service.trigger(HapticEvent.smallKhr);
      await service.trigger(HapticEvent.mediumKhr);
      await service.trigger(HapticEvent.largeKhr);
      await service.trigger(HapticEvent.usdBill);
      await service.trigger(HapticEvent.framingWarning);
      await service.trigger(HapticEvent.scanSucceeded);

      expect(driver.playedPatterns, [
        [0, 40],
        [0, 80],
        [0, 80, 60, 80],
        [0, 80, 60, 80, 60, 80],
        [0, 200, 80, 60],
        [0, 50, 40, 50, 40, 50],
        [0, 120, 80, 180],
      ]);
    });
  });

  group('Blind-first gesture navigation', () {
    testWidgets('horizontal swipes cycle sections with haptics and speech', (
      tester,
    ) async {
      final repo = InMemoryHistoryRepository();
      addTearDown(repo.dispose);
      final hapticDriver = _FakeHapticDriver();
      final announcer = _FakeSemanticsAnnouncer();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historyRepositoryProvider.overrideWithValue(repo),
            hapticServiceProvider.overrideWithValue(
              HapticService(driver: hapticDriver),
            ),
            semanticsAnnouncerProvider.overrideWithValue(announcer),
          ],
          child: const ChakKhuApp(),
        ),
      );

      // Swipe left: Currency -> Medicine
      await tester.fling(
        find.text('Scan Cambodian riel or US dollars'),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Read medicine and product labels'), findsOneWidget);
      expect(announcer.announcements.last, contains('Medicine mode'));
      expect(hapticDriver.playedPatterns.last, [0, 40]);

      // Swipe left: Medicine -> History
      await tester.fling(
        find.text('Read medicine and product labels'),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.text('Your recent reads'), findsOneWidget);
      expect(announcer.announcements.last, contains('History mode'));

      // Swipe right: History -> Medicine
      await tester.fling(
        find.text('Your recent reads'),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(announcer.announcements.last, contains('Medicine mode'));
    });

    testWidgets('3-finger tap toggles discreet mode and double-tap repeats', (
      tester,
    ) async {
      final repo = InMemoryHistoryRepository();
      addTearDown(repo.dispose);
      final hapticDriver = _FakeHapticDriver();
      final announcer = _FakeSemanticsAnnouncer();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            historyRepositoryProvider.overrideWithValue(repo),
            hapticServiceProvider.overrideWithValue(
              HapticService(driver: hapticDriver),
            ),
            semanticsAnnouncerProvider.overrideWithValue(announcer),
          ],
          child: const ChakKhuApp(),
        ),
      );

      // 3-finger tap turns discreet haptic-only mode on.
      final p1 = await tester.startGesture(const Offset(100, 260), pointer: 1);
      final p2 = await tester.startGesture(const Offset(180, 260), pointer: 2);
      final p3 = await tester.startGesture(const Offset(260, 260), pointer: 3);
      await p1.up();
      await p2.up();
      await p3.up();
      await tester.pump();

      expect(announcer.announcements, ['Discreet haptic-only mode on.']);

      // Swiping in discreet mode still triggers haptics but suppresses mode speech.
      final hapticCountBefore = hapticDriver.playedPatterns.length;
      await tester.fling(
        find.text('Scan Cambodian riel or US dollars'),
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();

      expect(hapticDriver.playedPatterns.length, hapticCountBefore + 1);
      expect(announcer.announcements.length, 1);

      // Double-tap anywhere repeats the last recorded announcement.
      await tester.tapAt(const Offset(200, 300));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(const Offset(200, 300));
      await tester.pumpAndSettle();

      expect(announcer.announcements.last, contains('Medicine mode'));
    });
  });
}
