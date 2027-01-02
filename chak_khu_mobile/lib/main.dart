import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app.dart';
import 'core/localization/language_controller.dart';
import 'core/localization/language_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final savedLanguage = await loadSavedLanguage(const LanguageStorage());
  runApp(
    ProviderScope(
      overrides: [savedLanguageProvider.overrideWithValue(savedLanguage)],
      child: const ChakKhuApp(),
    ),
  );
}
