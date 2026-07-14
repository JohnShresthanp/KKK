import 'package:flutter/material.dart';

class ProfileTheme {
  ProfileTheme._();

  static const Color _darkBackground = Color(0xFF0F1115);
  static const Color _darkSecondarySurface = Color(0xFF1C1F26);
  static const Color _darkPrimaryText = Color(0xFFF3F4F6);
  static const Color _darkSecondaryText = Color(0xFF9CA3AF);
  static const Color _darkGreyText = Color(0xFF6B7280);
  static const Color _darkDivider = Color(0xFF2A2D35);

  static const Color _lightBackground = Color(0xFFF9F6F0);
  static const Color _lightSecondarySurface = Color(0xFFFFFFFF);
  static const Color _lightPrimaryText = Color(0xFF1F2024);
  static const Color _lightSecondaryText = Color(0xFF706E6B);
  static const Color _lightGreyText = Color(0xFFA8A5A2);
  static const Color _lightDivider = Color(0xFFE8E5E0);

  static bool _isLight(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light;

  static Color background(BuildContext context) =>
      _isLight(context) ? _lightBackground : _darkBackground;

  static Color secondarySurface(BuildContext context) =>
      _isLight(context) ? _lightSecondarySurface : _darkSecondarySurface;

  static const Color accentGold = Color(0xFFE2B93C);

  static Color primaryText(BuildContext context) =>
      _isLight(context) ? _lightPrimaryText : _darkPrimaryText;

  static Color secondaryText(BuildContext context) =>
      _isLight(context) ? _lightSecondaryText : _darkSecondaryText;

  static Color greyText(BuildContext context) =>
      _isLight(context) ? _lightGreyText : _darkGreyText;

  static Color divider(BuildContext context) =>
      _isLight(context) ? _lightDivider : _darkDivider;

  static const double pagePadding = 16.0;
  static const double borderRadius = 12.0;
  static const double cardBorderRadius = 16.0;

  static TextStyle headingLarge(BuildContext context) => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: primaryText(context),
    letterSpacing: 1.2,
  );

  static TextStyle statNumber(BuildContext context) => TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: primaryText(context),
  );

  static TextStyle statLabel(BuildContext context) => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: greyText(context),
    letterSpacing: 2,
  );

  static TextStyle sectionTitle(BuildContext context) => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: primaryText(context),
    letterSpacing: 1.5,
  );

  static TextStyle bodyMedium(BuildContext context) => TextStyle(
    fontSize: 14,
    color: secondaryText(context),
  );

  static TextStyle bodySmall(BuildContext context) => TextStyle(
    fontSize: 12,
    color: secondaryText(context),
  );

  static const TextStyle goldText = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: accentGold,
    letterSpacing: 1.5,
  );
}
