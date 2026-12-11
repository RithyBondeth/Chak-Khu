import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/currency/presentation/currency_page.dart';
import '../../features/history/presentation/history_page.dart';
import '../../features/medicine/presentation/medicine_page.dart';
import 'app_navigation_controller.dart';
import 'app_section.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(appNavigationProvider);
    final pages = <Widget>[
      CurrencyPage(isActive: section == AppSection.currency),
      const MedicinePage(),
      const HistoryPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chak-Khu · ចក្ខុ'),
        automaticallyImplyLeading: false,
      ),
      body: IndexedStack(index: section.index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: section.index,
        onDestinationSelected: (index) {
          ref
              .read(appNavigationProvider.notifier)
              .select(AppSection.values[index]);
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
