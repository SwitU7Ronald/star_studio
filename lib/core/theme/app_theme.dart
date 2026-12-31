import 'package:flutter/material.dart';

class AppTheme {
  // Brand & Background Colors - Obsidian Pro Audio Suite
  static const Color background = Color(0xFF090D16);
  static const Color surface = Color(0xFF111726);
  static const Color surfaceLight = Color(0xFF182135);
  static const Color surfaceHighlight = Color(0xFF22304C);
  static const Color border = Color(0xFF23324C);
  static const Color borderSubtle = Color(0xFF1B273D);
  
  // Neon Hardware Accents
  static const Color primaryCyan = Color(0xFF00E5FF);
  static const Color accentRose = Color(0xFFFF2E63);
  static const Color accentAmber = Color(0xFFFFAA00);
  static const Color accentEmerald = Color(0xFF00E676);
  static const Color accentPurple = Color(0xFFB388FF);

  // High-Contrast Studio Typography
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Hardware Pad Matrix Colors & Surfaces
  static const Color padSurface = Color(0xFF141C2E);
  static const Color padSurfaceSubtle = Color(0xFF141C2B);
  static const Color padSurfaceSelected = Color(0xFF1E2B45);
  static const Color padSurfaceAuxSelected = Color(0xFF1C263B);
  static const Color padBorder = Color(0xFF2A3A56);
  static const Color padActiveGlow = Color(0x6600E5FF);
  static const Color padHitGlow = Color(0x99FF2E63);

  // Design Tokens: Border Radii
  static const double radiusSmall = 6.0;
  static const double radiusMedium = 10.0;
  static const double radiusLarge = 14.0;
  static BorderRadius get borderRadiusSmall => BorderRadius.circular(radiusSmall);
  static BorderRadius get borderRadiusMedium => BorderRadius.circular(radiusMedium);
  static BorderRadius get borderRadiusLarge => BorderRadius.circular(radiusLarge);

  // Design Tokens: Spacing & Insets
  static const EdgeInsets paddingScreen = EdgeInsets.symmetric(horizontal: 14, vertical: 10);
  static const EdgeInsets paddingCard = EdgeInsets.all(12);
  static const EdgeInsets paddingCompact = EdgeInsets.symmetric(horizontal: 10, vertical: 6);

  // Responsive Breakpoints
  static bool isCompact(BuildContext context) => MediaQuery.of(context).size.width < 1120;
  static bool isMedium(BuildContext context) => MediaQuery.of(context).size.width >= 1120 && MediaQuery.of(context).size.width < 1440;
  static bool isExpanded(BuildContext context) => MediaQuery.of(context).size.width >= 1440;

  static ThemeData get darkTheme {
    final baseTextTheme = ThemeData.dark().textTheme.apply(fontFamily: 'Segoe UI');

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primaryCyan,
      cardColor: surface,
      dividerColor: border,
      colorScheme: const ColorScheme.dark(
        primary: primaryCyan,
        secondary: accentRose,
        surface: surface,
        error: accentRose,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: baseTextTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold, color: textPrimary),
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, color: textPrimary),
        titleLarge: baseTextTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: textPrimary),
        titleMedium: baseTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: textPrimary),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(color: textPrimary),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(color: textSecondary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadiusMedium,
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryCyan,
          foregroundColor: Colors.black,
          elevation: 1,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.4, fontSize: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryCyan,
          side: const BorderSide(color: primaryCyan, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryCyan, width: 1.5),
        ),
      ),
    );
  }
}
