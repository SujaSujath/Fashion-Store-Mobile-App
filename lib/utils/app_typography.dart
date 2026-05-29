import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextStyle displayMd = GoogleFonts.manrope(
    fontSize: 44,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.88,
  );

  static TextStyle headlineSm = GoogleFonts.manrope(
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );

  static TextStyle titleMd = GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static TextStyle bodyMd = GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  static TextStyle labelMd = GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );
}
