import 'package:material_ui/material_ui.dart';

/// Design system da direção A, "Phone + Terminal".
abstract final class AppColors {
  static const bg = Color(0xFF0B0F14);
  static const surface = Color(0xFF121821);
  static const surfaceHigh = Color(0xFF19222E);
  static const border = Color(0xFF1F2A37);
  static const text = Color(0xFFE6EDF3);
  // Contraste com #121821 ≈ 6:1 e com #0B0F14 ≈ 6,5:1 (WCAG AA para texto normal).
  static const textMuted = Color(0xFF8B98A5);
  static const go = Color(0xFF00ADD8);
  static const flutter = Color(0xFF54C5F8);
  static const success = Color(0xFF3FB950);
}

abstract final class Fonts {
  static const sans = 'Inter';
  static const mono = 'JetBrainsMono';
}

abstract final class Breakpoints {
  static const tablet = 760.0;
  static const desktop = 1040.0;
  static const maxContent = 1200.0;
}

const mono = TextStyle(fontFamily: Fonts.mono, color: AppColors.textMuted, fontSize: 13, height: 1.6);

ThemeData buildTheme() {
  const base = TextStyle(fontFamily: Fonts.sans, color: AppColors.text, height: 1.6);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: Fonts.sans,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.go,
      secondary: AppColors.flutter,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      outline: AppColors.border,
    ),
    focusColor: AppColors.go.withValues(alpha: 0.25),
    textTheme: TextTheme(
      displayLarge: base.copyWith(fontSize: 64, fontWeight: FontWeight.w700, letterSpacing: -2, height: 1.05),
      headlineLarge: base.copyWith(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -1, height: 1.15),
      headlineSmall: base.copyWith(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.3),
      titleLarge: base.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      bodyLarge: base.copyWith(fontSize: 17, color: AppColors.textMuted),
      bodyMedium: base.copyWith(fontSize: 15, color: AppColors.textMuted),
      labelLarge: base.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
    ),
  );
}
