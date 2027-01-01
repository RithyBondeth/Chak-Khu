import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_section.dart';

final appNavigationProvider =
    NotifierProvider<AppNavigationController, AppSection>(
      AppNavigationController.new,
    );

class AppNavigationController extends Notifier<AppSection> {
  @override
  AppSection build() => AppSection.currency;

  void select(AppSection section) {
    state = section;
  }

  AppSection selectNext() {
    const sections = AppSection.values;
    final next = sections[(state.index + 1) % sections.length];
    state = next;
    return next;
  }

  AppSection selectPrevious() {
    const sections = AppSection.values;
    final previous =
        sections[(state.index - 1 + sections.length) % sections.length];
    state = previous;
    return previous;
  }
}
