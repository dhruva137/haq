import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HaqTheme {
  // Color Palette
  static const Color bgPrimary = Color(0xFF0C1A0E);
  static const Color bgElevated = Color(0xFF162018);
  static const Color bgCard = Color(0xFF1E2D20);
  static const Color accentPrimary = Color(0xFFE8A020);
  static const Color accentSecondary = Color(0xFF4CAF72);
  static const Color textPrimary = Color(0xFFF0EBE0);
  static const Color textSecondary = Color(0xFF9EA89F);
  static const Color danger = Color(0xFFD64232);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgPrimary,
      colorScheme: ColorScheme.dark(
        primary: accentPrimary,
        secondary: accentSecondary,
        surface: bgElevated,
        background: bgPrimary,
        error: danger,
        onPrimary: bgPrimary,
        onSurface: textPrimary,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.bebasNeue(color: accentPrimary, fontSize: 48),
        displayMedium: GoogleFonts.bebasNeue(color: accentPrimary, fontSize: 36),
        headlineLarge: GoogleFonts.bebasNeue(color: textPrimary, fontSize: 32),
        bodyLarge: GoogleFonts.dmSans(color: textPrimary, fontSize: 18),
        bodyMedium: GoogleFonts.dmSans(color: textPrimary, fontSize: 16),
        labelSmall: GoogleFonts.jetBrainsMono(color: textSecondary, fontSize: 12),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bgPrimary,
        elevation: 0,
        titleTextStyle: GoogleFonts.bebasNeue(color: accentPrimary, fontSize: 24),
        iconTheme: const IconThemeData(color: accentPrimary),
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: Colors.transparent),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentPrimary,
          foregroundColor: bgPrimary,
          textStyle: GoogleFonts.bebasNeue(fontSize: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: accentPrimary, width: 2),
        ),
        labelStyle: GoogleFonts.dmSans(color: textSecondary),
      ),
    );
  }
}
