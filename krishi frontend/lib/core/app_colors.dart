import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF2FA36B);
  static const Color secondary = Color(0xFF58C38E);

  // Buttons
  static const Color buttonPrimary = Color(0xFF2FA36B);
  static const Color buttonSecondary = Color(0xFFEAF5EF);

  // Text
  static const Color textWhite = Colors.white;
  static const Color textDark = Color(0xFF1C1C1C);
  static const Color textGrey = Color(0xFF8A8A8A);

  // Background
  static const Color background = Color(0xFFF7FBF9);
  static const Color card = Colors.white;

  // Border
  static const Color border = Color(0xFFE0E0E0);

  // Shadow (withOpacity hata ke safe alpha use kar rahe hain)
  static Color shadow = Colors.black.withAlpha(10);
}
