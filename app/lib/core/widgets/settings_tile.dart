import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';
import 'soft_icon_tile.dart';

/// A settings row: leading tinted icon, title/subtitle, and a trailing chevron
/// or custom widget.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor = AppColors.blue,
    this.iconBackground = AppColors.blueTint,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  final String icon;
  final String title;
  final String? subtitle;
  final Color iconColor;
  final Color iconBackground;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.md),
        child: Row(
          children: [
            SoftIconTile(
              size: 40,
              radius: 12,
              background: iconBackground,
              child: AppIcon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTypography.bodySm.copyWith(
                          fontWeight: AppTypography.bold,
                          color: titleColor ?? AppColors.ink900)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: AppTypography.bodySm.copyWith(
                            color: AppColors.ink500, fontSize: 12)),
                ],
              ),
            ),
            trailing ??
                const AppIcon(AppIcons.chevronRight,
                    size: 20, color: AppColors.ink400),
          ],
        ),
      ),
    );
  }
}
