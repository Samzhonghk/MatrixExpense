import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Defines the Matrix-themed design system for the application.
class AppTheme {
  // Matrix Colors
  static const Color matrixBlack = Color(0xFF0D0208); // Very dark background
  static const Color matrixGreen = Color(0xFF00FF41); // Classic terminal green
  static const Color matrixDarkGreen = Color(0xFF008F11); // Darker green for depth
  static const Color matrixLightGreen = Color(0xFF003B00); // Background elements
  static const Color errorRed = Color(0xFFCF6679);

  /// The primary dark theme of the application (Matrix Style).
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: matrixBlack,
      primaryColor: matrixGreen,
      colorScheme: const ColorScheme.dark(
        primary: matrixGreen,
        secondary: matrixDarkGreen,
        surface: Color(0xFF1A1A1A), // Slightly lighter black for cards
        background: matrixBlack,
        error: errorRed,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: matrixGreen,
        onBackground: matrixGreen,
      ),
      
      // Text Theme using a monospaced font for that terminal look
      textTheme: GoogleFonts.shareTechMonoTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: matrixGreen,
        displayColor: matrixGreen,
      ),

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: matrixBlack,
        foregroundColor: matrixGreen,
        elevation: 0,
        centerTitle: true,
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: matrixLightGreen.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: matrixDarkGreen),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: matrixDarkGreen),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: matrixGreen, width: 2),
        ),
        labelStyle: const TextStyle(color: matrixDarkGreen),
        hintStyle: TextStyle(color: matrixDarkGreen.withOpacity(0.7)),
      ),

      // Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: matrixDarkGreen,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: matrixGreen),
          ),
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: matrixGreen.withOpacity(0.3)),
        ),
      ),
    );
  }

  /// Light theme (Optional, but good practice to have).
  /// Currently just a placeholder or a high-contrast version.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: matrixGreen,
        brightness: Brightness.light,
      ),
      textTheme: GoogleFonts.shareTechMonoTextTheme(),
    );
  }
}
