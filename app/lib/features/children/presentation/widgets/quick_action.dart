import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/soft_icon_tile.dart';

/// A tappable quick-action card (icon tile + label) used in the child detail
/// 2×2 action grid.
class QuickAction extends StatelessWidget {
  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      shadow: AppShadows.sm,
      child: Row(
        children: [
          SoftIconTile(size: 42, radius: 13, background: background, child: icon),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(label,
                style: AppTypography.bodySm.copyWith(
                    fontWeight: AppTypography.extraBold, fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}
