import 'package:flutter/material.dart';

/// Design system color tokens for "Meu Dinheirinho".
///
/// Mirrors the palette defined in the high-fidelity reference (telas.html).
/// Values are const so they can be used in const widget constructors.
abstract final class AppColors {
  // Brand / primary
  static const Color blue = Color(0xFF2563EB); // primária
  static const Color blueDark = Color(0xFF1D4ED8); // primária escura
  static const Color blueTint = Color(0xFFEAF1FF);

  // Secondary
  static const Color teal = Color(0xFF0FA3A6); // secundária
  static const Color tealDark = Color(0xFF0B8385);
  static const Color tealTint = Color(0xFFE3F6F5);

  // Accent
  static const Color amber = Color(0xFFFF9F1C); // acento
  static const Color amberDark = Color(0xFFEF8A00);
  static const Color amberTint = Color(0xFFFFF3DE);

  static const Color coral = Color(0xFFFF6B57);

  // Semantic
  static const Color green = Color(0xFF12A150); // sucesso / crédito
  static const Color greenTint = Color(0xFFE5F6EC);
  static const Color red = Color(0xFFE5484D); // erro / gasto
  static const Color redTint = Color(0xFFFCE9EA);

  // Ink (text) scale
  static const Color ink900 = Color(0xFF15223B);
  static const Color ink700 = Color(0xFF3B4A63);
  static const Color ink500 = Color(0xFF6B7A90); // muted
  static const Color ink400 = Color(0xFF9AA7B8); // faint

  // Surfaces / lines
  static const Color line = Color(0xFFE7EBF1);
  static const Color background = Color(0xFFF4F6FB);
  static const Color surface = Color(0xFFFFFFFF);

  /// Fixed avatar palette used to color per-child avatars deterministically.
  static const List<Color> avatarPalette = [
    blue,
    amber,
    teal,
    Color(0xFF7C5CFF),
    coral,
    green,
  ];

  /// Picks a stable avatar background color from a seed string (e.g. child id/name).
  static Color avatarColor(String seed) {
    if (seed.isEmpty) return blue;
    final hash = seed.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return avatarPalette[hash % avatarPalette.length];
  }
}
