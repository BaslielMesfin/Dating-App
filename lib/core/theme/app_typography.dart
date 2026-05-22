import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography system from the Figma design system.
/// Headings: Bricolage Grotesque
/// Body/Labels: Hanken Grotesk
class AppTypography {
  AppTypography._();

  // ── Display ──
  static TextStyle get displayLg => GoogleFonts.bricolageGrotesque(
        fontSize: 40,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.03 * 40,
      );

  // ── Headlines ──
  static TextStyle get headlineXl => GoogleFonts.bricolageGrotesque(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.1,
        letterSpacing: -0.02 * 40,
      );

  static TextStyle get headlineLg => GoogleFonts.bricolageGrotesque(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.02 * 28,
      );

  static TextStyle get headlineLgMobile => GoogleFonts.bricolageGrotesque(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  // ── Body ──
  static TextStyle get bodyLg => GoogleFonts.hankenGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.6,
      );

  static TextStyle get bodyMd => GoogleFonts.hankenGrotesk(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.6,
      );

  static TextStyle get bodySm => GoogleFonts.hankenGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      );

  // ── Labels ──
  static TextStyle get labelMd => GoogleFonts.hankenGrotesk(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.01 * 14,
      );

  static TextStyle get labelSm => GoogleFonts.hankenGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.2,
      );

  static TextStyle get labelBold => GoogleFonts.hankenGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        height: 1.0,
        letterSpacing: 0.05 * 12,
      );
}
