import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Common
  static const Color orange = Color(0xFFE1730A);
  static const Color yellow = Color(0xFFF0C100);
  static const Color gold = Color(0xFFF0C100);
  static const Color white = Color(0xFFFFFFFF);
  
  // Dark Palette (Stitch Purple & Gold)
  static const Color background = Color(0xFF1B0B2F);
  static const Color surface = Color(0xFF1B0B2F);
  static const Color surfaceLow = Color(0xFF231437);
  static const Color surfaceHigh = Color(0xFF322247);
  static const Color surfaceHighest = Color(0xFF3D2D52);
  static const Color primaryContainer = Color(0xFFD91B23);
  static const Color secondary = Color(0xFFF0C100); // Gold
  static const Color tertiary = Color(0xFFE1730A); // Orange
  static const Color text = Color(0xFFEEDCFF);
  static const Color muted = Color(0xFFB89EC4);

  static const Gradient gradRajyotsava = LinearGradient(
    colors: [Color(0xFFD91B23), Color(0xFFE1730A), Color(0xFFF0C100)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static final Gradient gradMorning = RadialGradient(
    colors: [const Color(0xFFFFFFFF), const Color(0xFFF9F6EE)],
    center: Alignment.topLeft,
    radius: 1.5,
  );
  static final Gradient gradNocturnal = RadialGradient(
    colors: [const Color(0xFF3D2D52).withOpacity(0.5), const Color(0xFF1B0B2F)],
    center: Alignment.topLeft,
    radius: 1.5,
  );
  static const Color bgDeep = Color(0xFF1B0B2F);
  static const Color goldLeak = Color(0xFFF0C100);
  static Color glassBase(BuildContext context) => 
    Theme.of(context).brightness == Brightness.dark 
      ? background.withOpacity(0.15) 
      : Colors.white.withOpacity(0.6);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryContainer,
        secondary: AppColors.secondary,
        tertiary: AppColors.tertiary,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        surfaceContainerLow: AppColors.surfaceLow,
        surfaceContainerHigh: AppColors.surfaceHigh,
      ),
      hintColor: AppColors.muted,
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
          fontSize: 42,
        ),
        displayMedium: GoogleFonts.outfit(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
          fontSize: 32,
        ),
        titleLarge: GoogleFonts.outfit(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          color: AppColors.text,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: AppColors.text.withOpacity(0.7),
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        labelSmall: GoogleFonts.dmMono(
          color: AppColors.secondary,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: const ColorScheme.light(
        primary: AppColors.orange,
        secondary: AppColors.orange,
        tertiary: AppColors.yellow,
        surface: Colors.white,
        onSurface: Color(0xFF1B0B2F),
        surfaceContainerLow: Color(0xFFF9F6EE),
        surfaceContainerHigh: Color(0xFFE5DECC),
      ),
      hintColor: const Color(0xFF1B0B2F).withOpacity(0.5),
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(
          color: const Color(0xFF1B0B2F),
          fontWeight: FontWeight.w900,
          fontSize: 42,
        ),
        displayMedium: GoogleFonts.outfit(
          color: const Color(0xFF1B0B2F),
          fontWeight: FontWeight.w900,
          fontSize: 32,
        ),
        titleLarge: GoogleFonts.outfit(
          color: const Color(0xFF1B0B2F),
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          color: const Color(0xFF1B0B2F),
          fontSize: 14,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          color: const Color(0xFF1B0B2F).withOpacity(0.7),
          fontSize: 12,
        ),
        labelSmall: GoogleFonts.dmMono(
              color: AppColors.orange, // Reverted to original as context is not available here
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: Color(0xFF1B0B2F),
        ),
      ),
    );
  }
}
