import 'package:flutter/material.dart';

class AppColors {
  // ============ PRIMARY COLORS (Deep Navy - Trust & Professionalism) ============
  static const Color primary = Color(0xFF1A3A52); // Deep Navy Blue
  static const Color primaryLight = Color(0xFF2D5A7B);
  static const Color primaryDark = Color(0xFF0F2438);

  // ============ SECONDARY COLORS (Warm Gold - Luxury & Hospitality) ============
  static const Color secondary = Color(0xFFD4A574); // Warm Gold
  static const Color secondaryLight = Color(0xFFE8C4A0);
  static const Color secondaryDark = Color(0xFFB8825C);

  // ============ TERTIARY COLORS (Sage Green - Wellness) ============
  static const Color tertiary = Color(0xFF6B9E7F); // Sage Green
  static const Color tertiaryLight = Color(0xFF8DB899);
  static const Color tertiaryDark = Color(0xFF4A7660);

  // ============ BACKGROUND & SURFACE ============
  static const Color background = Color(0xFFFAF8F3); // Warm White
  static const Color surface = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceVariant = Color(0xFFF5F1ED);

  // ============ TEXT COLORS ============
  static const Color textPrimary = Color(0xFF1F1F1F); // Charcoal
  static const Color textSecondary = Color(0xFF6F6F6F); // Gray
  static const Color textTertiary = Color(0xFF9E9E9E); // Light Gray

  // ============ STATUS COLORS ============
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color error = Color(0xFFE53935); // Red
  static const Color warning = Color(0xFFF57C00); // Orange
  static const Color info = Color(0xFF2196F3); // Blue

  // ============ NEUTRAL COLORS ============
  static const Color neutral50 = Color(0xFFFAF8F3);
  static const Color neutral100 = Color(0xFFF5F1ED);
  static const Color neutral200 = Color(0xFFE8E4DD);
  static const Color neutral300 = Color(0xFFD9D3CA);
  static const Color neutral400 = Color(0xFFC0B8AD);
  static const Color neutral500 = Color(0xFFA39F96);
  static const Color neutral600 = Color(0xFF7A756E);
  static const Color neutral700 = Color(0xFF5A544D);
  static const Color neutral800 = Color(0xFF3A3430);
  static const Color neutral900 = Color(0xFF1F1F1F);

  // ============ UTILITY COLORS ============
  static const Color divider = Color(0xFFE0E0E0);
  static const Color disabled = Color(0xFFBDBDBD);
  static const Color hint = Color(0xFFA0A0A0);

  // ============ TRANSPARENCY ============
  static const Color transparent = Color(0x00000000);
  static Color black54 = Colors.black.withValues(alpha: 0.54);
  static Color black12 = Colors.black.withValues(alpha: 0.12);
  static Color white54 = Colors.white.withValues(alpha: 0.54);

  // ============ GRADIENTS ============
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondaryDark],
  );

  // ============ PREMIUM GRADIENTS (Luxury Feel) ============
  static const LinearGradient luxuryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondary],
  );
}
