import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryPurple = Color(0xFF667EEA);
  static const Color primaryViolet = Color(0xFF764BA2);
  static const Color primaryBlue = Color(0xFF4FACFE);
  static const Color primaryCyan = Color(0xFF00F2FE);
  static const Color primaryGreen = Color(0xFF11998E);
  static const Color primaryLightGreen = Color(0xFF38EF7D);

  // Gradients
  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, primaryViolet],
  );

  static const LinearGradient waterGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, primaryCyan],
  );

  static const LinearGradient psychometricGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryPurple, primaryViolet],
  );

  static const LinearGradient consultationGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryGreen, primaryLightGreen],
  );

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textHint = Color(0xFF999999);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Background Colors
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundGrey = Color(0xFFF5F5F5);
  static const Color backgroundLight = Color(0xFFF8F9FF);

  // Border Colors
  static const Color borderGrey = Color(0xFFE0E0E0);
  static const Color borderFocus = primaryPurple;
  static const Color borderSuccess = primaryLightGreen;

  // Button Colors
  static const Color buttonDisabled = Color(0xFFDDDDDD);
}