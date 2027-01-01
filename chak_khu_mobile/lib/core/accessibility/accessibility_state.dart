import 'package:flutter_riverpod/flutter_riverpod.dart';

class AccessibilityState {
  const AccessibilityState({
    this.discreetHapticOnly = false,
    this.lastAnnouncement,
  });

  final bool discreetHapticOnly;
  final String? lastAnnouncement;

  AccessibilityState copyWith({
    bool? discreetHapticOnly,
    String? lastAnnouncement,
  }) {
    return AccessibilityState(
      discreetHapticOnly: discreetHapticOnly ?? this.discreetHapticOnly,
      lastAnnouncement: lastAnnouncement ?? this.lastAnnouncement,
    );
  }
}

class AccessibilityController extends Notifier<AccessibilityState> {
  @override
  AccessibilityState build() => const AccessibilityState();

  bool toggleDiscreetMode() {
    final next = !state.discreetHapticOnly;
    state = state.copyWith(discreetHapticOnly: next);
    return next;
  }

  void recordAnnouncement(String message) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;
    state = state.copyWith(lastAnnouncement: trimmed);
  }
}

final accessibilityProvider =
    NotifierProvider<AccessibilityController, AccessibilityState>(
      AccessibilityController.new,
    );
