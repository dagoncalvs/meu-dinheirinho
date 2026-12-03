import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Rounded-square avatar showing the initial of [name] on a colored fill.
/// When [color] is null the color is derived deterministically from [name].
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.size = 48,
    this.color,
    this.gradient,
    this.radius,
  });

  final String name;
  final double size;
  final Color? color;
  final Gradient? gradient;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final bg = color ?? AppColors.avatarColor(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gradient == null ? bg : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius ?? size * 0.32),
      ),
      child: Text(
        initial,
        style: AppTypography.h3.copyWith(
          color: Colors.white,
          fontWeight: AppTypography.extraBold,
          fontSize: size * 0.4,
        ),
      ),
    );
  }
}
