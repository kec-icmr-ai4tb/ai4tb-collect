import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF0B4F8A);
  static const good = Color(0xFF1B6E34);
  static const warning = Color(0xFF8A5300);
  static const bad = Color(0xFFB3261E);
  static const testBanner = Color(0xFFC62828);
}

abstract final class AppSizes {
  static const touchTarget = 56.0;
  static const gutter = 16.0;
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    error: AppColors.bad,
    surface: Colors.white,
    contrastLevel: 1.0,
  );
  final base = ThemeData(colorScheme: scheme, useMaterial3: true);
  final text = base.textTheme.copyWith(
    bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 20, color: Colors.black),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 18, color: Colors.black),
    bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 16, color: Colors.black87),
    titleLarge: base.textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
    titleMedium: base.textTheme.titleMedium?.copyWith(fontSize: 20, fontWeight: FontWeight.w600),
    labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
  );
  const buttonSize = Size(64, AppSizes.touchTarget);
  final buttonText = text.labelLarge;

  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    textTheme: text,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, textStyle: buttonText),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        side: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: buttonSize, textStyle: buttonText),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.black26),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
  );
}
