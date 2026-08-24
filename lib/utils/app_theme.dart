import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF0A192F); // Bleu marine profond
  static const Color accentColor = Color(0xFFC5A028); // Or élégant
  static const Color backgroundColor = Color(0xFFF8F9FA); // Fond clair raffiné
  static const Color textColor = Color(0xFF0A192F);
  static const Color secondaryTextColor = Color(0xFF546E7A);

  static ThemeData get lightTheme {
    return _buildTheme(Brightness.light);
  }

  static ThemeData get darkTheme {
    return _buildTheme(Brightness.dark);
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    // Couleurs raffinées
    final Color currentPrimary = isDark
        ? const Color(0xFF020617)
        : primaryColor; // Slate 950
    final Color currentBackground = isDark
        ? const Color(0xFF020617)
        : backgroundColor;
    final Color currentSurface = isDark
        ? const Color(0xFF0F172A)
        : Colors.white; // Slate 900
    final Color currentText = isDark
        ? const Color(0xFFF8FAFC)
        : textColor; // Slate 50
    final Color currentSecondaryText = isDark
        ? const Color(0xFF94A3B8)
        : secondaryTextColor; // Slate 400

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: brightness,
        primary: currentPrimary,
        secondary: accentColor,
        surface: currentBackground,
        onSurface: currentText,
      ),
      iconTheme: IconThemeData(
        color: isDark ? accentColor.withValues(alpha: 0.9) : primaryColor,
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Serif',
          fontSize: 42,
          fontWeight: FontWeight.w300,
          color: isDark ? accentColor : primaryColor,
          letterSpacing: 2,
        ),
        displayMedium: TextStyle(
          fontFamily: 'Serif',
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: isDark ? const Color(0xFFF1F5F9) : primaryColor,
          letterSpacing: 1.2,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Serif',
          fontSize: 18,
          height: 1.7,
          color: currentText,
        ),
        bodyMedium: TextStyle(
          fontSize: 16,
          height: 1.6,
          color: currentText.withValues(alpha: 0.9),
        ),
        bodySmall: TextStyle(fontSize: 14, color: currentSecondaryText),
        labelLarge: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 3,
          color: accentColor,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: isDark ? accentColor : primaryColor),
        titleTextStyle: TextStyle(
          color: isDark ? accentColor : primaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          textStyle: const TextStyle(
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF111F33) : const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        labelStyle: TextStyle(
          color: isDark ? const Color(0xFFC7D2E2) : secondaryTextColor,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelStyle: const TextStyle(
          color: accentColor,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: TextStyle(
          color: isDark
              ? const Color(0xFF94A3B8)
              : secondaryTextColor.withValues(alpha: 0.75),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark
                ? const Color(0xFF62748D)
                : primaryColor.withValues(alpha: 0.35),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: accentColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accentColor,
        selectionColor: accentColor.withValues(alpha: 0.32),
        selectionHandleColor: accentColor,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? accentColor : primaryColor,
          foregroundColor: isDark ? primaryColor : accentColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(0),
            side: const BorderSide(color: accentColor, width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: currentSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
          side: BorderSide(color: accentColor.withValues(alpha: 0.2)),
        ),
      ),
    );
  }
}
