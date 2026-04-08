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

  // Surface & Background - Dark Mode
  static const Color surface = Color(0xFF1E2330); // Dark Surface
  static const Color background = Color(0xFF151A25); // Dark Background
  
  // Surface & Background - Light Mode
  static const Color surfaceLight = Color(0xFFFAFAFA); // Light Surface
  static const Color backgroundLight = Color(0xFFFFFFFF); // Light Background

  // Text Colors - Dark Mode
  static const Color textPrimary = Color(0xFFFFFFFF); // Pure White for primary text
  static const Color textSecondary = Color(0xFFAAAAAA); // Soft Gray for secondary text
  static const Color textTertiary = Color(0xFF666666); // Medium Gray for tertiary text
  
  // Text Colors - Light Mode
  static const Color textPrimaryLight = Color(0xFF1A1A1A); // Almost Black for primary text light mode
  static const Color textSecondaryLight = Color(0xFF666666); // Gray for secondary text light mode
  static const Color textTertiaryLight = Color(0xFF999999); // Light Gray for tertiary text light mode
  
  // Border Colors
  static const Color border = Color(0xFF333333); // Darker Gray for borders (dark mode)
  static const Color borderLight = Color(0xFFE0E0E0); // Light Gray for borders (light mode)

  // Additional Colors
  static const Color highlight = Color(0xFF9B59B6); // Vibrant Purple for highlights
  static const Color shadow = Color(0xFF000000); // Pure Black for shadows
  
  // Semantic Status Colors
  static const Color statusPending = Color(0xFFFFA500); // Orange
  static const Color statusProcessing = Color(0xFF2196F3); // Blue
  static const Color statusCompleted = Color(0xFF4CAF50); // Green
  static const Color statusCancelled = Color(0xFFFF6B6B); // Red
  static const Color statusWarning = Color(0xFFFF9800); // Amber
  
  // Helper colors for theme-aware selections
  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? background : backgroundLight;
  }
  
  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? surface : surfaceLight;
  }
  
  static Color getTextPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? textPrimary : textPrimaryLight;
  }
  
  static Color getTextSecondaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? textSecondary : textSecondaryLight;
  }
  
  static Color getTextTertiaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? textTertiary : textTertiaryLight;
  }
  
  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? border : borderLight;
  }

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