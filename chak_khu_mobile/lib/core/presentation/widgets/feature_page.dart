import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class FeaturePage extends StatelessWidget {
  const FeaturePage({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.status,
    required this.statusDetails,
    required this.icon,
    this.accent = AppColors.focus,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String status;
  final String statusDetails;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 56),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: textTheme.labelLarge?.copyWith(
                    color: accent,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.text,
                      fontSize: 32,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.secondaryText,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 32),
                Semantics(
                  container: true,
                  label: 'Setup status. $status. $statusDetails',
                  child: ExcludeSemantics(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(icon, size: 36, color: accent),
                            const SizedBox(height: 18),
                            Text(
                              status,
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.text,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              statusDetails,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.secondaryText,
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
