import 'package:flutter/material.dart';

class AppTheme {
  // ============ COLOR PALETTE ============
  // Primary Brand Colors
  static const Color primary = Color(0xFF1A3A52); // Deep Navy Blue
  static const Color primaryLight = Color(0xFF2D5A7B);
  static const Color primaryDark = Color(0xFF0F2438);

  // Secondary Accent Colors
  static const Color secondary = Color(0xFFD4A574); // Warm Gold
  static const Color secondaryLight = Color(0xFFE8C4A0);
  static const Color secondaryDark = Color(0xFFB8825C);

  // Tertiary Colors
  static const Color tertiary = Color(0xFF6B9E7F); // Sage Green
  static const Color tertiaryLight = Color(0xFF8DB899);
  static const Color tertiaryDark = Color(0xFF4A7660);

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFF57C00);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // Background & Surface Colors
  static const Color background = Color(0xFFFAF8F3); // Warm White
  static const Color surface = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceVariant = Color(0xFFF5F1ED);

  // Text Colors
  static const Color textPrimary = Color(0xFF1F1F1F); // Charcoal
  static const Color textSecondary = Color(0xFF6F6F6F); // Gray
  static const Color textTertiary = Color(0xFF9E9E9E); // Light Gray
  static const Color textInverse = Color(0xFFFFFAF0);

  // Neutral Colors
  static const Color divider = Color(0xFFE0E0E0);
  static const Color disabled = Color(0xFFBDBDBD);
  static const Color hint = Color(0xFFA0A0A0);

  // ============ SPACING ============
  static const double spacing2 = 2;
  static const double spacing4 = 4;
  static const double spacing8 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing20 = 20;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
  static const double spacing40 = 40;
  static const double spacing48 = 48;

  // ============ BORDER RADIUS ============
  static const double radiusSmall = 4;
  static const double radiusMedium = 8;
  static const double radiusLarge = 12;
  static const double radiusXL = 16;
  static const double radiusXXL = 24;
  static const double radiusFull = 999;

  // ============ ELEVATION ============
  static const double elevationNone = 0;
  static const double elevationSmall = 2;
  static const double elevationMedium = 4;
  static const double elevationLarge = 8;
  static const double elevationXL = 12;

  // ============ TYPOGRAPHY ============
  static const String fontFamilyPrimary = 'Poppins';
  static const String fontFamilySecondary = 'Inter';

  // Font Weights
  static const FontWeight fontWeightLight = FontWeight.w300;
  static const FontWeight fontWeightRegular = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w700;

  // ============ DURATIONS & CURVES ============
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationXSlow = Duration(milliseconds: 800);

  static const Curve curveDefault = Curves.easeInOut;
  static const Curve curveSmooth = Curves.easeOutCubic;
  static const Curve curveSnappy = Curves.easeOutQuint;

  // ============ SHADOWS ============
  static const List<BoxShadow> shadowSmall = [
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowLarge = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 12,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Color(0x24000000),
      blurRadius: 16,
      offset: Offset(0, 12),
    ),
  ];

  // ============ THEME DATA ============
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: secondary,
        tertiary: tertiary,
        surface: surface,
        error: error,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: elevationSmall,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: fontWeightSemiBold,
          color: textPrimary,
          fontFamily: fontFamilyPrimary,
        ),
        iconTheme: const IconThemeData(color: primary),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: elevationMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing20,
            vertical: spacing12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          elevation: elevationMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing20,
            vertical: spacing12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          side: const BorderSide(color: primary, width: 1.5),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing16,
            vertical: spacing8,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: error),
        ),
        hintStyle: const TextStyle(color: textTertiary),
        labelStyle: const TextStyle(color: primary),
      ),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: fontWeightBold,
          color: textPrimary,
          fontFamily: fontFamilyPrimary,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: fontWeightBold,
          color: textPrimary,
          fontFamily: fontFamilyPrimary,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: fontWeightBold,
          color: textPrimary,
          fontFamily: fontFamilyPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: fontWeightSemiBold,
          color: textPrimary,
          fontFamily: fontFamilyPrimary,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: fontWeightSemiBold,
          color: textPrimary,
          fontFamily: fontFamilySecondary,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: fontWeightSemiBold,
          color: textPrimary,
          fontFamily: fontFamilySecondary,
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: fontWeightMedium,
          color: textPrimary,
          fontFamily: fontFamilySecondary,
        ),
        titleSmall: TextStyle(
          fontSize: 12,
          fontWeight: fontWeightMedium,
          color: textSecondary,
          fontFamily: fontFamilySecondary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: fontWeightRegular,
          color: textPrimary,
          fontFamily: fontFamilySecondary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: fontWeightRegular,
          color: textPrimary,
          fontFamily: fontFamilySecondary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: fontWeightRegular,
          color: textSecondary,
          fontFamily: fontFamilySecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 12,
          fontWeight: fontWeightSemiBold,
          color: primary,
          fontFamily: fontFamilySecondary,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        elevation: elevationLarge,
        type: BottomNavigationBarType.fixed,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: textSecondary,
        indicatorSize: TabBarIndicatorSize.label,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: primary, width: 3),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
        space: spacing16,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: elevationLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: textPrimary,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: fontWeightMedium,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
      ),
    );
  }
}
