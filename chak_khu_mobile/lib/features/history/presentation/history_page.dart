import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/widgets/feature_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePage(
      eyebrow: 'HISTORY · ប្រវត្តិ',
      title: 'Your recent reads',
      description: 'This space will show saved scans after local history is implemented.',
      status: 'No scans saved',
      statusDetails: 'History storage is not connected yet. There is no scan data in this starter app.',
      icon: Icons.history_outlined,
    );
  }
}
