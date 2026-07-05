import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ─── Palette ───────────────────────────────────────────────────────────────
  static const Color background   = Color(0xFFFAF3EA); // warm cream
  static const Color cardWhite    = Color(0xFFFFFFFF);
  static const Color tealLight    = Color(0xFF95C9D6); // softened sky blue
  static const Color tealMed      = Color(0xFF61A9B6);
  static const Color mintGreen    = Color(0xFF9BCBB2); // soft mint
  static const Color mintLight    = Color(0xFFD4E8D8);
  static const Color peach        = Color(0xFFF8B995); // peachy orange
  static const Color peachLight   = Color(0xFFF6E3D4);
  static const Color pinkSoft     = Color(0xFFF5C4D2); // blush pink
  static const Color pinkLight    = Color(0xFFF9E3EA);
  static const Color yellowWarm   = Color(0xFFFFD27D); // warm yellow
  static const Color purpleSoft   = Color(0xFFD0B4E8); // lavender
  static const Color textDark     = Color(0xFF2D3748);
  static const Color textMedium   = Color(0xFF4A5568);
  static const Color textLight    = Color(0xFF718096);
  static const Color shadow       = Color(0x1A000000);

  // ─── Gradients ─────────────────────────────────────────────────────────────
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF6E5D8), Color(0xFFB8D6D2), Color(0xFF98C8D9)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFEEF5F2), Color(0xFFFAF3EA)],
  );

  // ─── Text Styles ───────────────────────────────────────────────────────────
  static TextTheme get textTheme => TextTheme(
    displayLarge: GoogleFonts.nunito(
      fontSize: 36, fontWeight: FontWeight.w800, color: textDark,
    ),
    displayMedium: GoogleFonts.nunito(
      fontSize: 28, fontWeight: FontWeight.w800, color: textDark,
    ),
    headlineLarge: GoogleFonts.nunito(
      fontSize: 24, fontWeight: FontWeight.w700, color: textDark,
    ),
    headlineMedium: GoogleFonts.nunito(
      fontSize: 20, fontWeight: FontWeight.w700, color: textDark,
    ),
    headlineSmall: GoogleFonts.nunito(
      fontSize: 18, fontWeight: FontWeight.w600, color: textDark,
    ),
    bodyLarge: GoogleFonts.nunito(
      fontSize: 16, fontWeight: FontWeight.w500, color: textMedium,
    ),
    bodyMedium: GoogleFonts.nunito(
      fontSize: 14, fontWeight: FontWeight.w400, color: textMedium,
    ),
    labelLarge: GoogleFonts.nunito(
      fontSize: 16, fontWeight: FontWeight.w700, color: textDark,
    ),
  );

  // ─── Theme Data ────────────────────────────────────────────────────────────
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: tealMed,
      secondary: mintGreen,
      tertiary: peach,
      surface: cardWhite,
      onPrimary: Colors.white,
      onSecondary: textDark,
      onSurface: textDark,
    ),
    scaffoldBackgroundColor: background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.nunito(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: textDark,
      ),
      iconTheme: const IconThemeData(color: textDark),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: tealMed,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        textStyle: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: cardWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
  );

  // ─── Shadow helpers ────────────────────────────────────────────────────────
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: shadow,
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: const Color(0x0F000000),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: const Color(0x08000000),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
}
