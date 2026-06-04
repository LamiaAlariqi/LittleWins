import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Original Deep, rich colors for a premium dark feel
  static const Color primaryDark = Color(0xFF0F172A); // Slate 900
  static const Color primaryColor = Color(0xFF1E293B); // Slate 800
  static const Color accentColor = Color(0xFFEAB308); // Gold/Yellow 500
  static const Color surfaceColor = Color(0xFF334155); // Slate 700
  static const Color textColor = Color(0xFFF8FAFC); // Slate 50
  static const Color textSecondary = Color(0xFF94A3B8); // Slate 400

  // Category specific premium colors (muted but distinct)
  static const Color catProjects = Color(0xFF6366F1); // Indigo
  static const Color catUniversity = Color(0xFFD946EF); // Fuchsia
  static const Color catFreelance = Color(0xFF14B8A6); // Teal
  static const Color catAchievements = Color(0xFFF59E0B); // Amber
  static const Color catHobbies = Color(0xFFF43F5E); // Rose
  static const Color catHealth = Color(0xFF22C55E); // Green

  static ThemeData get premiumTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: primaryDark,
      colorScheme: const ColorScheme.dark(
        primary: accentColor,
        secondary: accentColor,
        surface: primaryColor,
        onBackground: textColor,
        onSurface: textColor,
      ),
      textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.cairo(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
            displayMedium: GoogleFonts.cairo(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
            headlineLarge: GoogleFonts.cairo(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
            headlineMedium: GoogleFonts.cairo(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
            titleLarge: GoogleFonts.cairo(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 20.sp, // Increased font size
            ),
            bodyLarge: GoogleFonts.cairo(
              color: textColor,
              fontSize: 16.sp, // Good body size
            ),
            bodyMedium: GoogleFonts.cairo(
              color: textSecondary,
              fontSize: 14.sp,
            ),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.cairo(
          color: textColor,
          fontSize: 22.sp, // Adjusted font size
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: primaryDark,
          elevation: 4,
          shadowColor: accentColor.withValues(alpha: 0.3),
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 32.w),
          minimumSize: Size(100.w, 38.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: 18.sp, // Bigger button font
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: primaryColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16.r),
          borderSide: const BorderSide(color: accentColor, width: 2),
        ),
        labelStyle: GoogleFonts.cairo(color: textSecondary),
        hintStyle: GoogleFonts.cairo(
          color: textSecondary.withValues(alpha: 0.6),
        ),
      ),
      cardTheme: CardThemeData(
        color: primaryColor,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: primaryDark,
        elevation: 6,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: primaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
      ),
    );
  }
}
