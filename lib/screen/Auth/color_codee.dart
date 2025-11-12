import 'package:flutter/material.dart';

class GopalCode {
  // Background color for all screens
  static const Color backgroundColor = Color(0xFFF5F7FA);

  // Button gradient colors
  static const Color buttonGradientStart = Color(0xFF3498DB);
  static const Color buttonGradientEnd = Color(0xFF1ABC9C);

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [buttonGradientStart, buttonGradientEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Icon color
  static const Color iconColor = Color(0xFF168F89);

  // Text colors
  static const Color headingTextColor = Color(0xFF1A365D);
  static const Color descriptionTextColor = Color(0xFF4A5568);

  // TextField colors
  static const Color textFieldBackgroundColor = Color(0xFFFFFFFF);
  static const Color textFieldBorderColor = Color(0xFFCBD5E0);

  // Card colors
  static const Color cardBackgroundColor = Color(0xFFFFFFFF);
  static const Color cardBorderColor = Color(0xFFE2E8F0);

  // Accent color (use everywhere for consistency)
  static const Color accentColor = Color(0xFF00B5AD);

  // Additional useful colors
  static const Color errorColor = Color(0xFFE53E3E);
  static const Color successColor = Color(0xFF38A169);
  static const Color warningColor = Color(0xFFECC94B);
  static const Color disabledColor = Color(0xFFCBD5E0);

  // Card background gradient
  static const LinearGradient cardBackgroundGradient = LinearGradient(
    colors: [
      Color(0xFFFFFFFF), // White
      Color(0xFFE6F7FF), // Light blue highlight
      Color(0xFFEDFAFA), // Light teal highlight that complements accentColor
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.6, 1.0], // Control gradient distribution
  );

  // Category overlay gradient
  static const LinearGradient categoryOverlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      Colors.transparent,
      Color(0xFF00B5AD), // accentColor with opacity
    ],
  );

  // Additional gradients for future use
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00B5AD),
      Color(0xFF168F89),
    ],
  );

  static const LinearGradient lightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF5F7FA),
      Color(0xFFE6F7FF),
    ],
  );
}