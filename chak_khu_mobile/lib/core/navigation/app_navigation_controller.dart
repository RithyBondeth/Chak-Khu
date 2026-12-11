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
}
