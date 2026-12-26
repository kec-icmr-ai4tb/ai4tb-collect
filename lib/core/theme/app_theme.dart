import 'package:material_ui/material_ui.dart';

import '../ui/quick_page_transition.dart';

abstract final class AppColors {
  static const primary = Color(0xFF0B4F8A);
  static const primaryDark = Color(0xFF083B68);
  static const primarySoft = Color(0xFFE3EEF8);
  static const primaryWash = Color(0xFFEAF2FA);
  static const ground = Color(0xFFF4F7FB);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF0F1B2A);
  static const inkSoft = Color(0xFF4A5868);
  static const line = Color(0xFFE1E8F0);
  static const lineStrong = Color(0xFFC9D6E3);
  static const good = Color(0xFF1B6E34);
  static const goodSoft = Color(0xFFE5F3E8);
  static const warning = Color(0xFF8A5300);
  static const warningSoft = Color(0xFFFFF2DC);
  static const bad = Color(0xFFB3261E);
  static const badSoft = Color(0xFFFCE8E6);
  static const labs = Color(0xFF6B2F86);
  static const labsSoft = Color(0xFFF1E8F6);
  static const testBanner = Color(0xFFC62828);
  static const glow = Color(0xFFF4B740);
}

abstract final class AppSizes {
  static const touchTarget = 56.0;
  static const buttonHeight = 60.0;
  static const gutter = 16.0;
}

abstract final class AppRadii {
  static const card = 20.0;
  static const button = 18.0;
  static const chip = 18.0;
  static const field = 14.0;
  static const dialog = 24.0;
}

abstract final class AppFonts {
  static const sans = 'NotoSans';
  static const tamil = 'NotoSansTamil';
  static const fallback = [tamil];
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.primaryDark,
    error: AppColors.bad,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkSoft,
    outline: AppColors.lineStrong,
    outlineVariant: AppColors.line,
    contrastLevel: 1.0,
  );
  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    fontFamily: AppFonts.sans,
    fontFamilyFallback: AppFonts.fallback,
  );
  TextStyle? style(TextStyle? s, double size, FontWeight weight, [Color color = AppColors.ink]) =>
      s?.copyWith(fontSize: size, fontWeight: weight, color: color, height: 1.35);
  final t = base.textTheme;
  final text = t.copyWith(
    headlineLarge: style(t.headlineLarge, 32, FontWeight.w800),
    headlineMedium: style(t.headlineMedium, 28, FontWeight.w800),
    headlineSmall: style(t.headlineSmall, 24, FontWeight.w800),
    titleLarge: style(t.titleLarge, 22, FontWeight.w800),
    titleMedium: style(t.titleMedium, 20, FontWeight.w700),
    titleSmall: style(t.titleSmall, 18, FontWeight.w700),
    bodyLarge: style(t.bodyLarge, 20, FontWeight.w400),
    bodyMedium: style(t.bodyMedium, 18, FontWeight.w400),
    bodySmall: style(t.bodySmall, 16, FontWeight.w400, AppColors.inkSoft),
    labelLarge: style(t.labelLarge, 18, FontWeight.w700),
    labelMedium: style(t.labelMedium, 16, FontWeight.w600),
    labelSmall: style(t.labelSmall, 14, FontWeight.w600),
  );
  const buttonSize = Size(64, AppSizes.buttonHeight);
  final buttonText = text.labelLarge?.copyWith(fontSize: 19);
  const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.button)));
  OutlineInputBorder fieldBorder(Color color, [double width = 1.5]) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(AppRadii.field)),
    borderSide: BorderSide(color: color, width: width),
  );

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.ground,
    splashFactory: InkRipple.splashFactory,
    pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: QuickPageTransitionsBuilder()}),
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: buttonSize, textStyle: buttonText, shape: buttonShape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        textStyle: buttonText,
        shape: buttonShape,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, AppSizes.touchTarget),
        textStyle: buttonText,
        shape: buttonShape,
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: AppColors.line),
        borderRadius: BorderRadius.all(Radius.circular(AppRadii.card)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primarySoft,
      side: const BorderSide(color: AppColors.lineStrong, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.chip))),
      labelStyle: text.labelMedium,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: fieldBorder(AppColors.lineStrong),
      enabledBorder: fieldBorder(AppColors.lineStrong),
      focusedBorder: fieldBorder(AppColors.primary, 2.5),
      errorBorder: fieldBorder(AppColors.bad, 2),
      focusedErrorBorder: fieldBorder(AppColors.bad, 2.5),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.dialog))),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
    ),
  );
}
