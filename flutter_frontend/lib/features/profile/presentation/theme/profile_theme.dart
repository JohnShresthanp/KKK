import 'package:flutter/material.dart';

class ProfileTheme {
  ProfileTheme._();

  static const Color background = Color(0xFF14181C);
  static const Color secondarySurface = Color(0xFF1D2228);
  static const Color accentGreen = Color(0xFF00C030);
  static const Color primaryText = Colors.white;
  static const Color secondaryText = Colors.white70;
  static const Color greyText = Colors.white38;
  static const Color divider = Color(0xFF2A2F35);

  static const double pagePadding = 16.0;
  static const double borderRadius = 12.0;
  static const double cardBorderRadius = 16.0;

  static const TextStyle headingLarge = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: primaryText,
    letterSpacing: 1.2,
  );

  static const TextStyle statNumber = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
    color: primaryText,
  );

  static const TextStyle statLabel = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: greyText,
    letterSpacing: 2,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: primaryText,
    letterSpacing: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    color: secondaryText,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: secondaryText,
  );

  static const TextStyle greenText = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: accentGreen,
    letterSpacing: 1.5,
  );
}
