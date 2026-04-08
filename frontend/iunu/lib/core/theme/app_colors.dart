import 'package:flutter/material.dart';

/// Futuristic 2030 Color Palette
/// Theme: Deep Space & Neon Glassmorphism
class AppColors {
  // Primary: Gold (#D4AF37)
  static const Color primary = Color(0xFFD4AF37); // Gold

  // Accent: Muted Ivory (#F5F1E7)
  static const Color accent = Color(0xFFF5F1E7); // Muted Ivory

  // Secondary: Sandstone (#C2A37A), Deep Brown (#4B3A2F)
  static const Color secondary = Color(0xFFC2A37A); // Sandstone
  static const Color secondaryDark = Color(0xFF4B3A2F); // Deep Brown

  // error: Crimson Red (#DC143C)
  static const Color error = Color(0xFFDC143C); // Crimson Red

  // success: Emerald Green (#50C878)
  static const Color success = Color(0xFF50C878); // Emerald Green

  // Neutral: Space Black (#0B0C10), Cosmic Gray (#1F2833), Nebula White (#C5C6C7)
  static const Color spaceBlack = Color(0xFF0B0C10); // Space Black
  static const Color cosmicGray = Color(0xFF1F2833); // Cosmic Gray
  static const Color nebulaWhite = Color(0xFFC5C6C7); // Nebula White

  // Surface & Background
  static const Color surface = Color(0xFF1E2330); // Dark Surface
  static const Color background = Color(0xFF151A25); // Dark Background

  static const Color textSecondary = const Color(0xFFAAAAAA); // Soft Gray for secondary text
  static const Color border = const Color(0xFF333333); // Darker Gray for borders

  static const Color textPrimary = const Color(0xFFFFFFFF); // Pure White for primary text
  // Additional Colors
  static const Color highlight = Color(0xFF9B59B6); // Vibrant Purple for highlights
  static const Color shadow = Color(0xFF000000); // Pure Black for shadows
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4361EE), Color(0xFFF72585)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF151A25), Color(0xFF1E2330)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x1AFFFFFF), Color(0x05FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static List<BoxShadow> get glowPrimary => [
    BoxShadow(
      color: primary.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get glowAccent => [
    BoxShadow(
      color: accent.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}
