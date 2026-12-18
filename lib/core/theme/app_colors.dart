import 'package:flutter/material.dart';

abstract class AppColors {
  static const Color background = Color(0xFF0A0E27);
  static const Color surface = Color(0xFF12162E);
  static const Color surfaceVariant = Color(0xFF1A1F3E);

  static const Color accent = Color(0xFF6C63FF);
  static const Color accentCyan = Color(0xFF00D4FF);
  static const Color success = Color(0xFF00C896);
  static const Color error = Color(0xFFFF6B6B);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8892B0);
  static const Color textDisabled = Color(0xFF4A5270);
  static const Color divider = Color(0xFF1E2444);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [accent, accentCyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0A0E27), Color(0xFF0D1235)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGlow = LinearGradient(
    colors: [Color(0x336C63FF), Color(0x1100D4FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
