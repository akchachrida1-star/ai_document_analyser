import 'package:flutter/material.dart';

/// Central color tokens for the app.
///
/// Palette: Blue (#2563EB) + White + Slate.
/// Keep every hardcoded color in the app funneled through here so a future
/// re-theme is a one-file change.
class AppColors {
  AppColors._();

  // ---------- brand blue ----------
  static const Color primary = Color(0xFF2563EB); // blue-600
  static const Color primaryDark = Color(0xFF1D4ED8); // blue-700
  static const Color primaryLight = Color(0xFF60A5FA); // blue-400
  static const Color primarySurface = Color(0xFFEFF6FF); // blue-50, tints/badges

  // ---------- neutrals (slate) ----------
  static const Color slate900 = Color(0xFF0F172A); // primary text
  static const Color slate700 = Color(0xFF334155); // secondary headings
  static const Color slate600 = Color(0xFF475569); // body / secondary text
  static const Color slate400 = Color(0xFF94A3B8); // placeholders, icons
  static const Color slate300 = Color(0xFFCBD5E1); // disabled borders
  static const Color slate200 = Color(0xFFE2E8F0); // borders, dividers
  static const Color slate100 = Color(0xFFF1F5F9); // subtle fills
  static const Color slate50 = Color(0xFFF8FAFC); // app background

  // ---------- base ----------
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // ---------- semantic ----------
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSurface = Color(0xFFFEF2F2);

  // ---------- gradients ----------
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary],
  );
}