import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Spacing scale (base 8): 4 / 8 / 12 / 16 / 24 / 32 / 48.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Border radii: 8 / 12 / 16 / 22 / pill.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 22;
  static const double pill = 999;

  static const BorderRadius allSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius allMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius allLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius allXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius allPill = BorderRadius.all(Radius.circular(pill));
}

/// Soft elevation presets mapped from the reference (sm / md / lg).
abstract final class AppShadows {
  static const List<BoxShadow> sm = [
    BoxShadow(
      color: Color(0x1415223B), // rgba(20,33,61,.08)
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static const List<BoxShadow> md = [
    BoxShadow(
      color: Color(0x1A15223B), // rgba(20,33,61,.10)
      blurRadius: 14,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> lg = [
    BoxShadow(
      color: Color(0x2415223B), // rgba(20,33,61,.14)
      blurRadius: 28,
      offset: Offset(0, 12),
    ),
  ];

  /// Colored glow under primary buttons — 0 10px 22px rgba(37,99,235,.30).
  static const List<BoxShadow> primaryButton = [
    BoxShadow(
      color: Color(0x4D2563EB),
      blurRadius: 22,
      offset: Offset(0, 10),
    ),
  ];
}

/// The blue→teal brand gradient used on the logo tile, splash and balance card.
const LinearGradient kBrandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.blue, AppColors.teal],
);

/// Gradient used on the dashboard balance hero card.
const LinearGradient kBalanceGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomRight,
  colors: [Color(0xFF2E6BF3), AppColors.blueDark, AppColors.teal],
  stops: [0.0, 0.6, 1.0],
);
