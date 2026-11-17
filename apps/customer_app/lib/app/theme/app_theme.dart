import 'package:flutter/material.dart';

import 'app_colors.dart';

/// ثيم التطبيق: هوية «حليلي + سماوي كهربائي»، واجهة عربية من اليمين إلى اليسار.
///
/// الألوان مبنية يدوياً لا من `ColorScheme.fromSeed`: البذرة تُبهت السماوي إلى
/// أزرق مكتبي، وتخالف الهوية. كل عنصر هنا مقصود، والنصوص محسوبة التباين.
class AppTheme {
  const AppTheme._();

  static const _radius = 14.0;

  static ColorScheme get scheme => const ColorScheme(
    brightness: Brightness.light,
    // الأزرار الرئيسية والنص القوي.
    primary: AppColors.midnight,
    onPrimary: AppColors.white,
    // السماوي الكهربائي: خلفية بارزة، والكحلي يقرأ فوقه (≈ 9:1).
    primaryContainer: AppColors.cyan,
    onPrimaryContainer: AppColors.midnight,
    // نص سماوي عند الحاجة على الأبيض.
    secondary: AppColors.cyanInk,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.cyanSoft,
    onSecondaryContainer: AppColors.midnight,
    tertiary: AppColors.slate,
    onTertiary: AppColors.white,
    error: Color(0xFFB3261E),
    onError: AppColors.white,
    errorContainer: Color(0xFFFDE8E6),
    onErrorContainer: Color(0xFF8C1D18),
    surface: AppColors.white,
    onSurface: AppColors.midnight,
    onSurfaceVariant: AppColors.slate,
    surfaceContainerLowest: AppColors.white,
    surfaceContainerLow: Color(0xFFFAFCFE),
    surfaceContainer: AppColors.mist,
    surfaceContainerHigh: Color(0xFFEDF3F9),
    surfaceContainerHighest: Color(0xFFE6EEF6),
    outline: Color(0xFF9AACBF),
    outlineVariant: AppColors.line,
    shadow: AppColors.midnight,
    scrim: AppColors.midnight,
    inverseSurface: AppColors.midnight,
    onInverseSurface: AppColors.white,
    inversePrimary: AppColors.cyan,
  );

  static ThemeData get light {
    final colors = scheme;
    final radius = BorderRadius.circular(_radius);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: colors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius + 2),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        // التركيز هو اللحظة الوحيدة التي يظهر فيها السماوي الكهربائي كخط.
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: AppColors.cyan, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error, width: 1.8),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.midnight,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: colors.surfaceContainerHighest,
          disabledForegroundColor: colors.onSurfaceVariant,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.cyanInk,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.midnight,
          side: BorderSide(color: colors.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        // المؤشر السماوي هو توقيع الهوية في الشريط السفلي.
        indicatorColor: AppColors.cyan,
        elevation: 0,
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.midnight : AppColors.slate,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.midnight : AppColors.slate,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.cyanSoft,
        labelStyle: const TextStyle(color: AppColors.midnight),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.midnight,
        contentTextStyle: TextStyle(color: AppColors.white),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.cyanInk,
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, thickness: 1),
    );
  }
}
