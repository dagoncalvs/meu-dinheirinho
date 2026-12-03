import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Nunito type scale from the design system.
///
/// Scale: saldo 40/800 · H1 28/800 · H2 22/700 · H3 18/700 ·
/// corpo 16/500 · corpo sm 14/500 · caption 12/800.
abstract final class AppTypography {
  static const String fontFamily = 'Nunito';

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;
  static const FontWeight extraBold = FontWeight.w800;
  static const FontWeight black = FontWeight.w900;

  /// Big balance display (40 / 800).
  static const TextStyle balance = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: extraBold,
    letterSpacing: -0.8,
    color: AppColors.ink900,
    height: 1.05,
  );

  /// Screen title (28 / 800).
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: extraBold,
    letterSpacing: -0.3,
    color: AppColors.ink900,
  );

  /// Section subtitle (22 / 700).
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: bold,
    color: AppColors.ink900,
  );

  /// Card title (18 / 700).
  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: bold,
    color: AppColors.ink900,
  );

  /// Body (16 / 500).
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: medium,
    color: AppColors.ink900,
  );

  /// Small body / supporting text (14 / 500).
  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: medium,
    color: AppColors.ink700,
  );

  /// Uppercase caption / label (12 / 800).
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: extraBold,
    letterSpacing: 1.0,
    color: AppColors.ink500,
  );

  /// Label used above form fields (13 / 800).
  static const TextStyle fieldLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: extraBold,
    color: AppColors.ink700,
  );

  /// Button label (16 / 800).
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: extraBold,
  );
}
