import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Case Study & Rubric Color Palette
  static const Color darkOnyx = Color(0xFF121418);    // Main Background
  static const Color slateGray = Color(0xFF1C1F26);    // Containers / Cards
  static const Color apertureBlue = Color(0xFF5A67C2); // Action Buttons
  static const Color polarWhite = Color(0xFFFFFFFF);  // Primary Headings
  static const Color softAsh = Color(0xFFA0A0A0);     // Secondary Text / EXIF
  static const Color alertRed = Color(0xFFFF3B30);    // Errors / Warnings
  static const Color focusGold = Color(0xFFFFD700);   // D-Pad Focus Glow Border
  static const Color focusCyan = Color(0xFF00E5FF);   // Secondary Focus Glow

  // Safe Zone Padding for 1920x1080 (5% = 54px vertical, 96px horizontal)
  static const EdgeInsets safeZonePadding = EdgeInsets.symmetric(
    vertical: 54.0,
    horizontal: 96.0,
  );

  static ThemeData get tvTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: darkOnyx,
      colorScheme: const ColorScheme.dark(
        primary: apertureBlue,
        surface: slateGray,
        onSurface: polarWhite,
        error: alertRed,
      ),
      textTheme: TextTheme(
        // Primary Title >= 80px (5rem) for 10-foot UI
        displayLarge: GoogleFonts.inter(
          fontSize: 80.0,
          fontWeight: FontWeight.bold,
          color: polarWhite,
          letterSpacing: -1.5,
        ),
        // Secondary Label >= 32px (2rem)
        titleLarge: GoogleFonts.inter(
          fontSize: 32.0,
          fontWeight: FontWeight.w600,
          color: polarWhite,
        ),
        // Body / Detail >= 24px (1.5rem)
        bodyLarge: GoogleFonts.inter(
          fontSize: 24.0,
          fontWeight: FontWeight.normal,
          color: softAsh,
        ),
        // Small detail / EXIF metadata
        bodyMedium: GoogleFonts.inter(
          fontSize: 20.0,
          fontWeight: FontWeight.w500,
          color: softAsh,
        ),
      ),
    );
  }
}
