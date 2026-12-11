import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/widgets/feature_page.dart';
import '../../../core/theme/app_theme.dart';

class CurrencyPage extends StatelessWidget {
  const CurrencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePage(
      eyebrow: 'CURRENCY · លុយ',
      title: 'Recognize Cambodian riel and US dollars',
      description: 'Pointing the camera at a banknote will be supported in a later build.',
      status: 'Currency reader not connected',
      statusDetails: 'This starter has no active camera or recognition model. Offline banknote reading remains a project goal.',
      icon: Icons.currency_exchange_outlined,
      accent: AppColors.currency,
    );
  }
}
