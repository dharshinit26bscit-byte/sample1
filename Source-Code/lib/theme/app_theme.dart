import 'package:flutter/material.dart';

/// Brand color tokens for Polliva (Purple, Blue, Violet, and White).
abstract final class PollivaColors {
  static const Color deepViolet = Color(0xFF3B0764);
  static const Color royalPurple = Color(0xFF6D28D9);
  static const Color vividViolet = Color(0xFF7C3AED);
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color skyBlue = Color(0xFF3B82F6);
  static const Color softViolet = Color(0xFFEDE9FE);
  static const Color mistViolet = Color(0xFFF5F3FF);
  static const Color iceWhite = Color(0xFFF9F8FF);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color borderViolet = Color(0xFFE4DFFE);
  static const Color inkIndigo = Color(0xFF1E1B4B);
  static const Color mutedSlate = Color(0xFF64748B);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalPurple, vividViolet, electricBlue],
  );

  static const LinearGradient softSurfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pureWhite, mistViolet],
  );
}

/// Material 3 light and dark themes for Polliva.
abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: PollivaColors.royalPurple,
      primary: PollivaColors.royalPurple,
      secondary: PollivaColors.electricBlue,
      tertiary: PollivaColors.vividViolet,
      surface: PollivaColors.pureWhite,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: PollivaColors.iceWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: PollivaColors.iceWhite,
        foregroundColor: PollivaColors.inkIndigo,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: PollivaColors.pureWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: PollivaColors.borderViolet, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: PollivaColors.pureWhite,
        indicatorColor: PollivaColors.softViolet,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? PollivaColors.royalPurple : PollivaColors.mutedSlate,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? PollivaColors.royalPurple : PollivaColors.mutedSlate,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: PollivaColors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PollivaColors.borderViolet),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PollivaColors.borderViolet),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: PollivaColors.royalPurple, width: 1.6),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: PollivaColors.vividViolet,
      primary: const Color(0xFFA78BFA),
      secondary: const Color(0xFF60A5FA),
      tertiary: const Color(0xFFC084FC),
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0F0B1E),
      cardTheme: CardThemeData(
        color: const Color(0xFF1A1433),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFF2E2559), width: 1),
        ),
      ),
    );
  }
}
