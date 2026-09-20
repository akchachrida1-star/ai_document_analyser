import 'package:flutter/material.dart';
class AppColors {
  // Brand
  static const primary = Color(0xFF2563EB);
  static const primaryLight = Color(0xFF60A5FA);
  static const primaryDark = Color(0xFF1D4ED8);

  // Accent
  static const secondary = Color(0xFF3B82F6);

  // Backgrounds
  static const background = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF1F5F9);

  // Text
  static const textPrimary = Color(0xFF111827);
  static const textSecondary = Color(0xFF6B7280);
  static const textHint = Color(0xFF9CA3AF);

  // Borders
  static const border = Color(0xFFE5E7EB);

  // Status
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);

  // Others
  static const divider = Color(0xFFE2E8F0);
}


/*
Where each color should be used
Element	Color
App background	background
Cards	surface
Buttons	primary
Selected icons	primary
Links	primary
Titles	textPrimary
Paragraphs	textSecondary
Input borders	border
Success message	success
Errors	error
Design rules

Keep these simple rules throughout the app:

✅ Background: #F8FAFC
✅ White cards with 12–16 px rounded corners
✅ Primary buttons in blue
✅ Plenty of white space
✅ Icons in gray unless active
✅ One accent color (blue) only

This makes the app feel clean instead of cluttered.

 */