import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A rounded, tinted square holding an icon. Used for quick actions, empty
/// states, list-item leading icons and banners.
class SoftIconTile extends StatelessWidget {
  const SoftIconTile({
    super.key,
    required this.child,
    this.background = AppColors.blueTint,
    this.size = 48,
    this.radius = 14,
  });

  final Widget child;
  final Color background;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
