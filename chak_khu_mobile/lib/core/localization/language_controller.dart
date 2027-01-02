import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_language.dart';
import 'app_strings.dart';
import 'language_storage.dart';

final languageStorageProvider = Provider<LanguageStorage>(
  (ref) => const LanguageStorage(),
);

/// The language chosen earlier, loaded in `main` before the app starts.
final savedLanguageProvider = Provider<AppLanguage?>((ref) => null);

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(
  LanguageController.new,
);

final appStringsProvider = Provider<AppStrings>(
  (ref) => AppStrings(ref.watch(languageProvider)),
);

class LanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() =>
      ref.watch(savedLanguageProvider) ??
      AppLanguage.forDevice(WidgetsBinding.instance.platformDispatcher.locale);

  Future<void> select(AppLanguage language) async {
    state = language;
    try {
      await ref.read(languageStorageProvider).write(language.code);
    } on Object {
      // The choice still applies until the app closes.
    }
  }
}

/// Returns null when nothing was saved or storage cannot be read, so a storage
/// problem never stops the app from opening.
Future<AppLanguage?> loadSavedLanguage(LanguageStorage storage) async {
  try {
    return AppLanguage.fromCode(
      await storage.read().timeout(const Duration(seconds: 2)),
    );
  } on Object {
    return null;
  }
}
