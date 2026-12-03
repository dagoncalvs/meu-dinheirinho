import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'app_icon.dart';

/// The rounded gradient app logo tile with the piggy-bank glyph.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 72, this.radius = 22});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: kBrandGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x472563EB),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: AppIcon(AppIcons.piggy, size: size * 0.55, color: Colors.white),
    );
  }
}
