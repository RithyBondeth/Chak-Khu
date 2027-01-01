import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF000000);
  static const surface = Color(0xFF141414);
  static const border = Color(0xFF3A3A3A);
  static const text = Color(0xFFFFFFFF);
  static const secondaryText = Color(0xFFE2E8F0);
  static const focus = Color(0xFFFFD60A);
  static const currency = Color(0xFF38BDF8);
  static const medicine = Color(0xFF4ADE80);
  static const warning = Color(0xFFFF453A);
}

abstract final class AppTheme {
  static ThemeData dark() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.focus,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.focus,
          onPrimary: AppColors.background,
          secondary: AppColors.currency,
          surface: AppColors.surface,
          onSurface: AppColors.text,
          error: AppColors.warning,
          onError: AppColors.background,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Ubuntu',
      fontFamilyFallback: const ['KantumruyPro'],
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
          height: 1.2,
          fontFamilyFallback: ['KantumruyPro'],
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.text,
          height: 1.5,
          fontFamilyFallback: ['KantumruyPro'],
        ),
        titleLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.focus,
          height: 1.5,
          fontFamilyFallback: ['KantumruyPro'],
        ),
        bodyLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
          height: 1.65,
          fontFamilyFallback: ['KantumruyPro'],
        ),
        bodyMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          color: AppColors.secondaryText,
          height: 1.5,
          fontFamilyFallback: ['KantumruyPro'],
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Ubuntu',
          fontFamilyFallback: ['KantumruyPro'],
          color: AppColors.text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.5,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.background,
        indicatorColor: AppColors.focus,
        height: 80,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Ubuntu',
            fontFamilyFallback: const ['KantumruyPro'],
            color: selected ? AppColors.focus : AppColors.secondaryText,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.background : AppColors.secondaryText,
            size: 26,
          );
        }),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 2),
        ),
      ),
    );
  }
}
