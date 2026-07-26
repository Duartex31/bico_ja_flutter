import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Tipografia do Bico Já — fonte **Plus Jakarta Sans** (definida em
/// `theme.css`: `font-family: 'Plus Jakarta Sans', system-ui, sans-serif`).
///
/// Escala baseada nos elementos base do design original:
/// h1 (2xl/medium), h2 (xl/medium), h3 (lg/medium), h4/label/button (base/medium),
/// input (base/normal), body (base/normal).
abstract class AppTextStyles {
  static TextStyle _base({
    required double fontSize,
    required FontWeight fontWeight,
    Color color = AppColors.foreground,
    double? letterSpacing,
    double height = 1.5,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  // font-weight-medium: 600 / font-weight-normal: 400 (definidos em :root)
  static const _medium = FontWeight.w600;
  static const _normal = FontWeight.w400;
  static const _semibold = FontWeight.w700;

  // ── Headings ────────────────────────────────────────────────
  static TextStyle h1 = _base(fontSize: 24, fontWeight: _medium); // text-2xl
  static TextStyle h2 = _base(fontSize: 20, fontWeight: _medium); // text-xl
  static TextStyle h3 = _base(fontSize: 18, fontWeight: _medium); // text-lg
  static TextStyle h4 = _base(fontSize: 16, fontWeight: _medium); // text-base

  // ── Corpo de texto ──────────────────────────────────────────
  static TextStyle bodyLarge = _base(fontSize: 16, fontWeight: _normal);
  static TextStyle bodyMedium = _base(fontSize: 14, fontWeight: _normal);
  static TextStyle bodySmall = _base(fontSize: 12, fontWeight: _normal);

  static TextStyle bodyLargeMedium = _base(fontSize: 16, fontWeight: _medium);
  static TextStyle bodyMediumMedium = _base(fontSize: 14, fontWeight: _medium);
  static TextStyle bodySmallMedium = _base(fontSize: 12, fontWeight: _medium);

  // ── Interativos ─────────────────────────────────────────────
  static TextStyle label = _base(fontSize: 16, fontWeight: _medium);
  static TextStyle button = _base(fontSize: 16, fontWeight: _medium);
  static TextStyle input = _base(fontSize: 16, fontWeight: _normal);

  // ── Utilitários ─────────────────────────────────────────────
  static TextStyle caption = _base(
    fontSize: 12,
    fontWeight: _normal,
    color: AppColors.mutedForeground,
  );

  static TextStyle overline = _base(
    fontSize: 11,
    fontWeight: _semibold,
    color: AppColors.mutedForeground,
    letterSpacing: 0.6,
  );

  static TextStyle priceTag = _base(
    fontSize: 16,
    fontWeight: _semibold,
    color: AppColors.primary,
  );
}
