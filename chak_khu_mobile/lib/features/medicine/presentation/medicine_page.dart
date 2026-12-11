import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/widgets/feature_page.dart';
import '../../../core/theme/app_theme.dart';

class MedicinePage extends StatelessWidget {
  const MedicinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePage(
      eyebrow: 'MEDICINE · ថ្នាំ',
      title: 'Read medicine and product labels',
      description: 'Label scanning and spoken reading will be added as the next feature work.',
      status: 'Text reader not connected',
      statusDetails: 'This starter has no camera or OCR engine. Any future reading is assistive and critical medicine instructions must be verified with a pharmacist or clinician.',
      icon: Icons.medication_outlined,
      accent: AppColors.medicine,
    );
  }
}
