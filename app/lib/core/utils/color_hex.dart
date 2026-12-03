import 'package:flutter/material.dart';

/// Parses a hex color string ("#2563EB" / "2563EB" / "#FF2563EB") into a
/// [Color]. Returns [fallback] when the input is null or malformed.
Color? hexToColor(String? hex, {Color? fallback}) {
  if (hex == null) return fallback;
  var value = hex.trim().replaceAll('#', '');
  if (value.length == 6) value = 'FF$value';
  if (value.length != 8) return fallback;
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? fallback : Color(parsed);
}
