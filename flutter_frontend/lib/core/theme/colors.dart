import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFFE2B93C);
  static const Color secondary = Color(0xFF1C1F26);
  static const Color accent = Color(0xFFE2B93C);
  static const Color background = Color(0xFF0F1115);
  static const Color surface = Color(0xFF1C1F26);
  static const Color cardBackground = Color(0xFF1C1F26);
  static const Color textPrimary = Color(0xFFF3F4F6);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textHint = Color(0xFF6B7280);
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color ratingStar = Color(0xFFE2B93C);
  static const Color divider = Color(0xFF2A2D35);
  static const Color inputFill = Color(0xFF1C1F26);
  static const Color border = Color(0xFF2A2D35);
  static const Color shimmerBase = Color(0xFF1C1F26);
  static const Color shimmerHighlight = Color(0xFF2A2D35);

  static bool _isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light;

  static Color textPrimaryFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.textPrimary : textPrimary;

  static Color textSecondaryFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.textSecondary : textSecondary;

  static Color textHintFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.textHint : textHint;

  static Color dividerFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.divider : divider;

  static Color inputFillFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.inputFill : inputFill;

  static Color borderFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.border : border;

  static Color surfaceFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.surface : surface;

  static Color backgroundFor(BuildContext context) =>
      _isLight(context) ? AppColorsLight.background : background;
}

class AppColorsLight {
  static const Color primary = Color(0xFFD29F39);
  static const Color background = Color(0xFFF9F6F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF1F2024);
  static const Color textSecondary = Color(0xFF706E6B);
  static const Color textHint = Color(0xFFA8A5A2);
  static const Color divider = Color(0xFFE8E5E0);
  static const Color inputFill = Color(0xFFF2EFEA);
  static const Color border = Color(0xFFE0DDD8);
  static const Color shimmerBase = Color(0xFFF2EFEA);
  static const Color shimmerHighlight = Color(0xFFE8E5E0);
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFE65100);
  static const Color ratingStar = Color(0xFFD29F39);
}
