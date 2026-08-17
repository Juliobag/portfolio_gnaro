import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF0A192F); // Bleu marine profond
  static const Color accentColor = Color(0xFFC5A028);  // Or élégant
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
    final Color currentPrimary = isDark ? const Color(0xFF050B16) : primaryColor;
    final Color currentBackground = isDark ? const Color(0xFF0A192F) : backgroundColor;
    final Color currentSurface = isDark ? const Color(0xFF112240) : Colors.white;
    final Color currentText = isDark ? const Color(0xFFCCD6F6) : textColor;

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
          fontSize: 26,
          fontWeight: FontWeight.w400,
          color: isDark ? Colors.white : primaryColor,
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
          color: currentText,
        ),
        bodySmall: TextStyle(
          fontSize: 14,
          color: isDark ? const Color(0xFF8892B0) : secondaryTextColor,
        ),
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
          side: BorderSide(color: accentColor.withOpacity(0.2)),
        ),
      ),
    );
  }
}
