import 'package:flutter/material.dart';
import 'dart:ui';

class AppTheme {
  // ============================================
  // BACKGROUNDS - DARK MODE
  // ============================================
  static const Color primaryBackground = Color(0xFF000000);      // Pure black - main bg
  static const Color secondaryBackground = Color(0xFF121212);    // Material Dark Surface - cards
  static const Color tertiaryBackground = Color(0xFF1E1E1E);     // Slightly lighter - nested cards
  static const Color surfaceBackground = Color(0xFF2C2C2C);      // Surface elements
  
  // ============================================
  // BACKGROUNDS - NIGHT MODE (AMOLED)
  // ============================================
  static const Color nightPrimaryBackground = Color(0xFF000000);      // Pure black - main bg
  static const Color nightSecondaryBackground = Color(0xFF000000);    // Pure black - cards
  static const Color nightTertiaryBackground = Color(0xFF121212);     // Almost black - nested cards
  static const Color nightSurfaceBackground = Color(0xFF1E1E1E);      // Surface elements
  
  // ============================================
  // PRIMARY BRAND COLORS
  // ============================================
  static const Color primaryPurple = Color(0xFF8B5CF6);          // Vibrant purple - main brand
  static const Color primaryBlue = Color(0xFF3B82F6);            // Electric blue - secondary brand
  static const Color primaryCyan = Color(0xFF06B6D4);            // Cyan accent
  
  // ============================================
  // ACCENT COLORS (for specific features)
  // ============================================
  static const Color accentRed = Color(0xFFEF4444);              // Active workout, alerts
  static const Color accentOrange = Color(0xFFF97316);           // Warnings, recovering
  static const Color accentAmber = Color(0xFFFBBF24);            // Gold/achievements
  static const Color accentGreen = Color(0xFF10B981);            // Success, completed
  static const Color accentEmerald = Color(0xFF059669);          // Positive trends
  static const Color accentPink = Color(0xFFEC4899);             // Special highlights
  
  // ============================================
  // TEXT COLORS
  // ============================================
  static const Color textPrimary = Color(0xFFF8FAFC);            // White - main text
  static const Color textSecondary = Color(0xFFCBD5E1);          // Light gray - secondary
  static const Color textTertiary = Color(0xFF64748B);           // Medium gray - hints
  static const Color textDisabled = Color(0xFF475569);           // Dark gray - disabled
  
  // ============================================
  // BORDER & DIVIDER COLORS
  // ============================================
  static const Color borderPrimary = Color(0xFF334155);          // Subtle borders
  static const Color borderSecondary = Color(0xFF1E293B);        // Even more subtle
  static const Color borderAccent = Color(0xFF8B5CF6);           // Highlighted borders
  
  // ============================================
  // SEMANTIC COLORS
  // ============================================
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // ============================================
  // GRADIENTS
  // ============================================
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient activeWorkoutGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFF97316)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF3B82F6), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryBackground, secondaryBackground],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [tertiaryBackground, secondaryBackground],
  );
  
  // ============================================
  // OVERLAY COLORS (for modals, sheets)
  // ============================================
  static const Color overlayDark = Color(0xCC000000);            // 80% black
  static const Color overlayLight = Color(0x33FFFFFF);           // 20% white
  
  // ============================================
  // SHADOW COLORS
  // ============================================
  static Color shadowPurple = const Color(0xFF8B5CF6).withOpacity(0.4);
  static Color shadowBlue = const Color(0xFF3B82F6).withOpacity(0.4);
  static Color shadowGreen = const Color(0xFF10B981).withOpacity(0.4);
  static Color shadowRed = const Color(0xFFEF4444).withOpacity(0.4);

  // Legacy compatibility
  static const Color deepPurple = primaryPurple;
  static const Color vibrantBlue = primaryBlue;
  static const Color energeticCoral = accentRed;
  static const Color softMint = accentGreen;
  static const Color warmAmber = accentAmber;
  static const Color darkBackground = primaryBackground;
  static const Color darkCard = secondaryBackground;
  static const Color darkCardSecondary = tertiaryBackground;
  static const Color darkText = textPrimary;
  static const Color darkTextSecondary = textSecondary;
  static const Color secondaryBlue = primaryBlue;
  static const Color accentPinkLegacy = accentPink;
  static const Color successGreen = accentGreen;
  static const Color warningOrange = accentOrange;
  
  // Additional legacy constants
  static const Color darkBgStart = primaryBackground;
  static const Color darkBgEnd = secondaryBackground;
  static const Color surfaceDark = secondaryBackground;
  static const Color surfaceLight = tertiaryBackground;

  // Light theme colors (for future use)
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF2D3436);
  static const Color lightTextSecondary = Color(0xFF636E72);

  // Legacy gradients
  static const LinearGradient purpleGradient = primaryGradient;

  static const LinearGradient blueGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [accentPink, Color(0xFFEE5A6F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = successGradient;

  // Recovery-specific gradients
  static LinearGradient recoveryGradient(double recovery) {
    if (recovery < 0.3) {
      return const LinearGradient(
        colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
      );
    } else if (recovery < 0.7) {
      return const LinearGradient(
        colors: [warmAmber, Color(0xFFF97316)],
      );
    } else {
      return const LinearGradient(
        colors: [softMint, Color(0xFF059669)],
      );
    }
  }

  // Shadow Styles
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: primaryPurple.withOpacity(0.1),
      blurRadius: 40,
      offset: const Offset(0, 20),
    ),
  ];

  static List<BoxShadow> glowShadow(Color color) => [
    BoxShadow(
      color: color.withOpacity(0.5),
      blurRadius: 30,
      spreadRadius: 0,
    ),
  ];

  // Border Radius
  static const BorderRadius radiusSmall = BorderRadius.all(Radius.circular(12));
  static const BorderRadius radiusMedium = BorderRadius.all(Radius.circular(16));
  static const BorderRadius radiusLarge = BorderRadius.all(Radius.circular(24));
  static const BorderRadius radiusXL = BorderRadius.all(Radius.circular(32));

  // Legacy
  static const BorderRadius cardRadius = radiusLarge;
  static const BorderRadius smallRadius = radiusSmall;
  static const BorderRadius largeRadius = radiusXL;

  // Typography System
  static const TextStyle headlineXL = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w900,
    color: textPrimary,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.2,
    height: 1.4,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textTertiary,
    height: 1.4,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.5,
  );

  // Animations
  static const Duration fastAnimation = Duration(milliseconds: 200);
  static const Duration normalAnimation = Duration(milliseconds: 300);
  static const Duration slowAnimation = Duration(milliseconds: 500);

  static const Curve defaultCurve = Curves.easeInOutCubic;

  // Glassmorphism Effect
  static BoxDecoration glassDecoration({
    double blur = 10,
    double opacity = 0.1,
    BorderRadius? borderRadius,
    Border? border,
  }) {
    return BoxDecoration(
      borderRadius: borderRadius ?? radiusMedium,
      border: border ?? Border.all(
        color: Colors.white.withOpacity(0.1),
        width: 1.5,
      ),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withOpacity(opacity),
          Colors.white.withOpacity(opacity * 0.5),
        ],
      ),
    );
  }

  // Muscle Group Icons
  static IconData getMuscleIcon(String muscleGroup) {
    switch (muscleGroup.toLowerCase()) {
      case 'chest':
        return Icons.fitness_center;
      case 'back':
        return Icons.accessibility_new;
      case 'shoulders':
        return Icons.sports_gymnastics;
      case 'biceps':
        return Icons.sports_handball;
      case 'triceps':
        return Icons.sports_martial_arts;
      case 'legs':
        return Icons.directions_run;
      case 'abs':
        return Icons.accessibility;
      case 'cardio':
        return Icons.favorite;
      default:
        return Icons.fitness_center;
    }
  }

  // Muscle Group Colors
  static LinearGradient getMuscleGradient(String muscleGroup) {
    switch (muscleGroup.toLowerCase()) {
      case 'chest':
        return const LinearGradient(colors: [accentRed, Color(0xFFEE5A6F)]);
      case 'back':
        return primaryGradient;
      case 'shoulders':
        return secondaryGradient;
      case 'biceps':
        return successGradient;
      case 'triceps':
        return const LinearGradient(colors: [accentAmber, Color(0xFFFBBF24)]);
      case 'legs':
        return const LinearGradient(colors: [accentPink, Color(0xFFF472B6)]);
      case 'abs':
        return const LinearGradient(colors: [primaryCyan, Color(0xFF2DD4BF)]);
      case 'cardio':
        return const LinearGradient(colors: [accentRed, Color(0xFFFB7185)]);
      default:
        return primaryGradient;
    }
  }

  // Dark Theme
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: primaryBackground,
    colorScheme: const ColorScheme.dark(
      primary: primaryPurple,
      secondary: primaryBlue,
      tertiary: primaryCyan,
      surface: secondaryBackground,
      background: primaryBackground,
      error: accentRed,
      onPrimary: textPrimary,
      onSecondary: textPrimary,
      onSurface: textPrimary,
      onBackground: textPrimary,
      onError: textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      iconTheme: IconThemeData(color: textPrimary),
    ),
    cardTheme: CardThemeData(
      color: secondaryBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: cardRadius),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: secondaryBackground,
      selectedItemColor: primaryPurple,
      unselectedItemColor: textTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 12),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryPurple,
      foregroundColor: textPrimary,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: radiusMedium),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tertiaryBackground,
      border: OutlineInputBorder(
        borderRadius: radiusSmall,
        borderSide: const BorderSide(color: borderPrimary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radiusSmall,
        borderSide: const BorderSide(color: borderPrimary),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radiusSmall,
        borderSide: const BorderSide(color: primaryPurple, width: 2),
      ),
      labelStyle: const TextStyle(color: textSecondary),
      hintStyle: const TextStyle(color: textTertiary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: secondaryBackground,
      shape: RoundedRectangleBorder(borderRadius: radiusLarge),
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: secondaryBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: tertiaryBackground,
      selectedColor: primaryPurple,
      labelStyle: const TextStyle(color: textPrimary),
      shape: RoundedRectangleBorder(borderRadius: radiusSmall),
    ),
    dividerTheme: const DividerThemeData(
      color: borderPrimary,
      thickness: 1,
    ),
    iconTheme: const IconThemeData(color: textSecondary),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textPrimary,
        letterSpacing: -1,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: textSecondary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: smallRadius),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryPurple,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryPurple,
        side: const BorderSide(color: primaryPurple),
        shape: RoundedRectangleBorder(borderRadius: smallRadius),
      ),
    ),
  );

  // Night Theme (AMOLED)
  static ThemeData nightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: nightPrimaryBackground,
    colorScheme: const ColorScheme.dark(
      primary: primaryPurple,
      secondary: primaryBlue,
      tertiary: primaryCyan,
      surface: nightSecondaryBackground,
      background: nightPrimaryBackground,
      error: accentRed,
      onPrimary: textPrimary,
      onSecondary: textPrimary,
      onSurface: textPrimary,
      onBackground: textPrimary,
      onError: textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      iconTheme: IconThemeData(color: textPrimary),
    ),
    cardTheme: CardThemeData(
      color: nightSecondaryBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: cardRadius),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: nightSecondaryBackground,
      selectedItemColor: primaryPurple,
      unselectedItemColor: textTertiary,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 12),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primaryPurple,
      foregroundColor: textPrimary,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: radiusMedium),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: nightTertiaryBackground,
      border: OutlineInputBorder(
        borderRadius: radiusSmall,
        borderSide: const BorderSide(color: borderSecondary),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radiusSmall,
        borderSide: const BorderSide(color: borderSecondary),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radiusSmall,
        borderSide: const BorderSide(color: primaryPurple, width: 2),
      ),
      labelStyle: const TextStyle(color: textSecondary),
      hintStyle: const TextStyle(color: textTertiary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: nightSecondaryBackground,
      shape: RoundedRectangleBorder(borderRadius: radiusLarge),
      titleTextStyle: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textPrimary,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: nightSecondaryBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: nightTertiaryBackground,
      selectedColor: primaryPurple,
      labelStyle: const TextStyle(color: textPrimary),
      shape: RoundedRectangleBorder(borderRadius: radiusSmall),
    ),
    dividerTheme: const DividerThemeData(
      color: borderSecondary,
      thickness: 1,
    ),
    iconTheme: const IconThemeData(color: textSecondary),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textPrimary,
        letterSpacing: -1,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textPrimary,
        letterSpacing: -0.5,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      headlineLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: textSecondary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: smallRadius),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primaryPurple,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryPurple,
        side: const BorderSide(color: primaryPurple),
        shape: RoundedRectangleBorder(borderRadius: smallRadius),
      ),
    ),
  );

  // Light Theme
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBackground,
    colorScheme: const ColorScheme.light(
      primary: primaryPurple,
      secondary: primaryBlue,
      surface: lightCard,
      background: lightBackground,
      error: accentRed,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: lightText,
        letterSpacing: -0.5,
      ),
      iconTheme: IconThemeData(color: lightText),
    ),
    cardTheme: CardThemeData(
      color: lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: cardRadius),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: lightText,
        letterSpacing: -1,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: lightText,
        letterSpacing: -0.5,
      ),
      displaySmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: lightText,
      ),
      headlineLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: lightText,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: lightText,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: lightTextSecondary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: smallRadius),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
