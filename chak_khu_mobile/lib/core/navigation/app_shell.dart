import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/currency/presentation/currency_page.dart';
import '../../features/history/presentation/history_page.dart';
import '../../features/medicine/presentation/medicine_page.dart';
import '../accessibility/accessibility_state.dart';
import '../accessibility/blind_first_gesture_layer.dart';
import '../accessibility/haptic_service.dart';
import '../accessibility/semantics_announcer.dart';
import '../theme/app_theme.dart';
import 'app_navigation_controller.dart';
import 'app_section.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  void _announceMode(
    BuildContext context,
    WidgetRef ref,
    AppSection section,
  ) {
    final message = section.spokenAnnouncement;
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
    }
  }

  void _selectSection(
    BuildContext context,
    WidgetRef ref,
    AppSection section,
  ) {
    if (ref.read(appNavigationProvider) == section) return;
    ref.read(appNavigationProvider.notifier).select(section);
    _announceMode(context, ref, section);
  }

  void _repeatLastAnnouncement(BuildContext context, WidgetRef ref) {
    final state = ref.read(accessibilityProvider);
    final section = ref.read(appNavigationProvider);
    final message = state.lastAnnouncement ?? section.spokenAnnouncement;
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  void _toggleDiscreetMode(BuildContext context, WidgetRef ref) {
    final enabled =
        ref.read(accessibilityProvider.notifier).toggleDiscreetMode();
    final message = enabled
        ? 'Discreet haptic-only mode on.'
        : 'Discreet haptic-only mode off.';
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(appNavigationProvider);
    final discreetMode = ref.watch(
      accessibilityProvider.select((state) => state.discreetHapticOnly),
    );
    final pages = <Widget>[
      CurrencyPage(isActive: section == AppSection.currency),
      const MedicinePage(),
      const HistoryPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chak-Khu · ចក្ខុ'),
        automaticallyImplyLeading: false,
        actions: [
          Semantics(
            button: true,
            toggled: discreetMode,
            label: discreetMode
                ? 'Discreet haptic-only mode on. Double tap to turn off.'
                : 'Discreet haptic-only mode off. Double tap to turn on.',
            child: IconButton(
              onPressed: () => _toggleDiscreetMode(context, ref),
              tooltip: discreetMode
                  ? 'Discreet haptic mode on'
                  : 'Discreet haptic mode off',
              constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
              icon: Icon(
                discreetMode ? Icons.vibration : Icons.volume_up_outlined,
                color: discreetMode ? AppColors.focus : AppColors.text,
              ),
            ),
          ),
        ],
      ),
      body: BlindFirstGestureLayer(
        onSwipeNext: () {
          final next = ref.read(appNavigationProvider.notifier).selectNext();
          _announceMode(context, ref, next);
        },
        onSwipePrevious: () {
          final previous =
              ref.read(appNavigationProvider.notifier).selectPrevious();
          _announceMode(context, ref, previous);
        },
        onDoubleTap: () => _repeatLastAnnouncement(context, ref),
        onThreeFingerTap: () => _toggleDiscreetMode(context, ref),
        child: IndexedStack(index: section.index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: section.index,
        onDestinationSelected: (index) {
          _selectSection(context, ref, AppSection.values[index]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.currency_exchange_outlined),
            selectedIcon: Icon(Icons.currency_exchange),
            label: 'Currency',
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: 'Medicine',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
