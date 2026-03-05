import 'package:flutter/material.dart';

import 'colors.dart';

class AppTextStyles {
  static const _fontFamilyPrimary = 'Inter';
  static const _fontFamilyAccent = 'Montserrat';

  static const TextStyle h1 = TextStyle(
    fontFamily: _fontFamilyAccent,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: PremiumMinimalistColors.zinc,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: _fontFamilyAccent,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: PremiumMinimalistColors.zinc,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: _fontFamilyAccent,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: PremiumMinimalistColors.zinc,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _fontFamilyPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: PremiumMinimalistColors.zinc,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _fontFamilyPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: PremiumMinimalistColors.slateGray,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamilyPrimary,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: PremiumMinimalistColors.slateGray,
  );

  static const TextStyle price = TextStyle(
    fontFamily: _fontFamilyAccent,
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: PremiumMinimalistColors.forestGreen,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _fontFamilyPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}

