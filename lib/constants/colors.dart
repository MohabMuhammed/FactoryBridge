import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary brand colors
  static const Color primaryBlue = Color(0xFF0D2240);
  static const Color navyBlue = Color(0xFF081B36);
  static const Color accentBeige = Color(0xFFE8D8C4);

  // Background colors
  static const Color lightBackground = Color(0xFFF5EFE8);

  // Interactive colors (semantic aliases for primaryBlue)
  static const Color buttonBlue = primaryBlue;
  static const Color iconBlue = primaryBlue;
  static const Color linkBlue = primaryBlue;

  // Text and borders
  static const Color secondaryText = Color(0xFF8A8A8A);
  static const Color borderGray = Color(0xFFE4DED7);

  // Status colors
  static const Color errorRed = Color(0xFFD32F2F);

  // Effects and overlays
  static const Color darkOverlay = Color.fromARGB(22, 0, 0, 0);
  static const Color shadowColor = Color.fromARGB(30, 0, 0, 0);
}
