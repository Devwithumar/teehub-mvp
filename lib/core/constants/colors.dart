import 'package:flutter/material.dart';

/// Midnight Drive palette – used for app chrome (nav bars, backgrounds).
class MidnightDriveColors {
  static const Color primaryBlue = Color(0xFF0047FF);
  static const Color burntOrange = Color(0xFFFF6B35);
  static const Color mintGreen = Color(0xFF00D9B5);
  static const Color midnightBlue = Color(0xFF0A1828);
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color deepNavy = Color(0xFF1B2838);
  static const Color textDark = Color(0xFF2D2D2D);
  static const Color textLight = Color(0xFFF8F8F8);
}

/// Premium Minimalist palette – used for car catalogues and content cards.
class PremiumMinimalistColors {
  static const Color forestGreen = Color(0xFF059669);
  static const Color slateGray = Color(0xFF475569);
  static const Color amber = Color(0xFFF59E0B);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFF1F5F9);
  static const Color cream = Color(0xFFFFF8F0);
  static const Color zinc = Color(0xFF27272A);
  static const Color charcoal = Color(0xFF18181B);
}

class AppColors {
  // Expose a merged view for convenience.
  static const primary = MidnightDriveColors.primaryBlue;
  static const accent = MidnightDriveColors.burntOrange;
  static const success = MidnightDriveColors.mintGreen;

  static const backgroundDark = MidnightDriveColors.midnightBlue;
  static const backgroundLight = MidnightDriveColors.backgroundLight;

  static const cardDark = MidnightDriveColors.deepNavy;
  static const cardLight = PremiumMinimalistColors.pureWhite;

  static const textDark = MidnightDriveColors.textDark;
  static const textLight = MidnightDriveColors.textLight;

  static const price = PremiumMinimalistColors.forestGreen;
  static const badgeHot = PremiumMinimalistColors.amber;
  static const muted = PremiumMinimalistColors.slateGray;
}

