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
import '../localization/app_strings.dart';
import '../localization/language_controller.dart';
import '../runtime/resource_lifecycle_coordinator.dart';
import '../theme/app_theme.dart';
import 'app_navigation_controller.dart';
import 'app_section.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  late final ResourceLifecycleCoordinator _coordinator;

  AppStrings get _strings => ref.read(appStringsProvider);

  @override
  void initState() {
    super.initState();
    _coordinator = ref.read(resourceLifecycleCoordinatorProvider);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_syncResourcesFor(ref.read(appNavigationProvider)));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_coordinator.releaseAll());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(_syncResourcesFor(ref.read(appNavigationProvider)));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _syncResourcesFor(AppSection section) => switch (section) {
    AppSection.currency => _coordinator.activateCurrencyMode(),
    AppSection.medicine => _coordinator.activateMedicineMode(),
    AppSection.history => _coordinator.releaseAll(),
  };

  void _announceMode(AppSection section) {
    unawaited(_syncResourcesFor(section));
    final message = section.announcement(_strings);
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(
        ref.read(semanticsAnnouncerProvider).announce(context, message),
      );
    }
  }

  void _selectSection(AppSection section) {
    if (ref.read(appNavigationProvider) == section) return;
    ref.read(appNavigationProvider.notifier).select(section);
    _announceMode(section);
  }

  void _repeatLastAnnouncement() {
    final state = ref.read(accessibilityProvider);
    final section = ref.read(appNavigationProvider);
    final message = state.lastAnnouncement ?? section.announcement(_strings);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  void _toggleDiscreetMode() {
    final enabled = ref
        .read(accessibilityProvider.notifier)
        .toggleDiscreetMode();
    final message = enabled ? _strings.discreetOn : _strings.discreetOff;
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    unawaited(ref.read(semanticsAnnouncerProvider).announce(context, message));
  }

  void _switchLanguage() {
    unawaited(
      ref
          .read(languageProvider.notifier)
          .select(ref.read(languageProvider).other),
    );
    final message = _strings.languageChanged;
    ref.read(accessibilityProvider.notifier).recordAnnouncement(message);
    unawaited(ref.read(hapticServiceProvider).trigger(HapticEvent.systemReady));
    if (!ref.read(accessibilityProvider).discreetHapticOnly) {
      unawaited(
        ref.read(semanticsAnnouncerProvider).announce(context, message),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final section = ref.watch(appNavigationProvider);
    final strings = ref.watch(appStringsProvider);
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
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Chak-Khu · ចក្ខុ'),
        ),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: _switchLanguage,
            style: TextButton.styleFrom(minimumSize: const Size(64, 64)),
            child: Text(
              strings.otherLanguageName,
              semanticsLabel: strings.switchLanguageLabel,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          Semantics(
            button: true,
            toggled: discreetMode,
            label: discreetMode
                ? strings.discreetOnLabel
                : strings.discreetOffLabel,
            child: IconButton(
              onPressed: _toggleDiscreetMode,
              tooltip: discreetMode
                  ? strings.discreetOnTooltip
                  : strings.discreetOffTooltip,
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
          _announceMode(next);
        },
        onSwipePrevious: () {
          final previous = ref
              .read(appNavigationProvider.notifier)
              .selectPrevious();
          _announceMode(previous);
        },
        onDoubleTap: _repeatLastAnnouncement,
        onThreeFingerTap: _toggleDiscreetMode,
        child: IndexedStack(index: section.index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: section.index,
        onDestinationSelected: (index) {
          _selectSection(AppSection.values[index]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.currency_exchange_outlined),
            selectedIcon: const Icon(Icons.currency_exchange),
            label: strings.currency,
          ),
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: const Icon(Icons.medication),
            label: strings.medicine,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history),
            label: strings.history,
          ),
        ],
      ),
    );
  }
}
