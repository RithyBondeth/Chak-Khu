import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'localization/app_language.dart';
import 'localization/language_controller.dart';
import 'navigation/app_shell.dart';
import 'theme/app_theme.dart';

class ChakKhuApp extends ConsumerWidget {
  const ChakKhuApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Chak-Khu (ចក្ខុ)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      // Also tells the screen reader which language the app is in.
      locale: ref.watch(languageProvider).locale,
      supportedLocales: [
        for (final language in AppLanguage.values) language.locale,
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const AppShell(),
    );
  }
}
