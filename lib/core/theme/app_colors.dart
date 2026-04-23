import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF0B0B1E);
  static const Color backgroundLight = Color(0xFF16162E);
  
  // Accents
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color accentViolet = Color(0xFF7C3AED);
  
  // Cards & Overlays
  static final Color cardBackground = Colors.white.withOpacity(0.05);
  static final Color cardBorder = Colors.white.withOpacity(0.1);
  
  // Feedback
  static const Color success = Color(0xFF10B981);
  static const Color pending = Color(0xFF71717A);
  
  // Text
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textTertiary = Color(0xFF71717A);

  // Gradients
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF16162E),
      Color(0xFF0B0B1E),
    ],
  );
}
