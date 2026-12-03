import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/soft_icon_tile.dart';
import '../../domain/entities/task.dart';

/// A task list row. Rewarded tasks are dimmed with a struck-through title.
class TaskRow extends StatelessWidget {
  const TaskRow({super.key, required this.task, this.onTap});

  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final rewarded = task.isRewarded;
    final (tileBg, iconColor, icon) = switch (task.status) {
      TaskStatus.pending => (AppColors.amberTint, AppColors.amberDark, AppIcons.clock),
      TaskStatus.completed => (AppColors.blueTint, AppColors.blue, AppIcons.check),
      TaskStatus.rewarded => (AppColors.greenTint, AppColors.green, AppIcons.check),
    };

    return Opacity(
      opacity: rewarded ? 0.72 : 1,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        shadow: AppShadows.sm,
        child: Row(
          children: [
            SoftIconTile(
              size: 40,
              radius: 12,
              background: tileBg,
              child: AppIcon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.description,
                    style: AppTypography.bodySm.copyWith(
                      fontWeight: AppTypography.bold,
                      decoration:
                          rewarded ? TextDecoration.lineThrough : null,
                      color: rewarded ? AppColors.ink500 : AppColors.ink900,
                    ),
                  ),
                  if ((task.scheduleLabel ?? task.repetition.label).isNotEmpty)
                    Text(
                      task.scheduleLabel ?? task.repetition.label,
                      style: AppTypography.bodySm.copyWith(
                          color: AppColors.ink500, fontSize: 12),
                    ),
                ],
              ),
            ),
            Text(
              Money.formatSigned(task.rewardCents),
              style: AppTypography.h3.copyWith(
                fontSize: 15,
                color: AppColors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
