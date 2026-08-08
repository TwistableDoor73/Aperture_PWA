import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WearTheme {
  static const Color darkBackground = Color(0xFF232221);
  static const Color cardSurface = Color(0xFF0C0F15);
  static const Color softSurface = Color(0xFF131823);
  static const Color statusBlue = Color(0xFF6482E8);
  static const Color statusGreen = Color(0xFF2CA86F);
  static const Color statusAmber = Color(0xFFFDAD3B);
  static const Color polarWhite = Color(0xFFFFFFFF);
  static const Color softGray = Color(0xFFA0A0A0);
  static const Color heartRed = Color(0xFFFF3B30);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: polarWhite,
        surface: cardSurface,
        onSurface: polarWhite,
      ),
      textTheme: TextTheme(
        titleLarge: GoogleFonts.inter(
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
          color: polarWhite,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
          color: softGray,
        ),
      ),
    );
  }
}
