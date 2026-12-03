import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';
import 'soft_icon_tile.dart';

/// Centered empty-state: tinted icon tile, title, supporting text and an
/// optional call-to-action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.iconBackground = AppColors.blueTint,
    this.actionLabel,
    this.onAction,
    this.actionVariant = AppButtonVariant.primary,
  });

  final Widget icon;
  final String title;
  final String message;
  final Color iconBackground;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppButtonVariant actionVariant;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SoftIconTile(
              size: 88,
              radius: 26,
              background: iconBackground,
              child: icon,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title, style: AppTypography.h3, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                variant: actionVariant,
                expand: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
