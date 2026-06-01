import 'package:flutter/material.dart';

class AppColors {
  // Ultra Premium Dark Palette
  static const Color background = Color(0xFF0A0A0B);
  static const Color surface = Color(0xFF161618);
  static const Color surfaceLight = Color(0xFF232326);
  
  static const Color primary = Color(0xFF7000FF); // Electric Purple
  static const Color secondary = Color(0xFF00F0FF); // Cyan Neon
  
  static const Color accent = Color(0xFFFF007A); // Pink Accent
  
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFCFD0D7);
  static const Color textMuted = Color(0xFF8E8E93);

  static const Color error = Color(0xFFFF3B30);
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFCC00);

  // Gradients
  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF7000FF), Color(0xFFAD00FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkOverlay = LinearGradient(
    colors: [Colors.transparent, Color(0xAA000000), Color(0xFF000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x33FFFFFF), Color(0x11FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
