import 'package:material_ui/material_ui.dart';

import 'navigation/app_shell.dart';
import 'theme/app_theme.dart';

class ChakKhuApp extends StatelessWidget {
  const ChakKhuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chak-Khu (ចក្ខុ)',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const AppShell(),
    );
  }
}
