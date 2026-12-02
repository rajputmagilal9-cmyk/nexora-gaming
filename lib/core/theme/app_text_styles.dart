import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralised text styles. Display/headings use the futuristic `Orbitron`
/// face; body and UI copy use the condensed `Rajdhani` face — both loaded at
/// runtime via the `google_fonts` package (cached after first load).
abstract class AppTextStyles {
  AppTextStyles._();

  static TextStyle get display => GoogleFonts.orbitron(
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      );

  static TextStyle get heading => GoogleFonts.orbitron(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      );

  static TextStyle get subheading => GoogleFonts.orbitron(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      );

  static TextStyle get body => GoogleFonts.rajdhani(
        fontWeight: FontWeight.w500,
        height: 1.4,
      );

  static TextStyle get bodyBold => GoogleFonts.rajdhani(
        fontWeight: FontWeight.w700,
        height: 1.4,
      );

  static TextStyle get label => GoogleFonts.rajdhani(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      );

  static TextStyle get caption => GoogleFonts.rajdhani(
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      );

  static TextStyle get button => GoogleFonts.rajdhani(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      );

  static TextStyle get mono => GoogleFonts.rajdhani(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      );
}
