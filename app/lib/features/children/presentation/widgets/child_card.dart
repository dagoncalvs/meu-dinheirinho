import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/color_hex.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../domain/entities/child.dart';

/// Dashboard card for a single child: avatar, name, age, balance and the
/// active goal's progress bar.
class ChildCard extends StatelessWidget {
  const ChildCard({super.key, required this.child, this.onTap});

  final Child child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final age = child.ageYears;
    final goal = child.activeGoal;
    return AppCard(
      onTap: onTap,
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppAvatar(
                name: child.name,
                size: 52,
                color: hexToColor(child.avatarColorHex,
                    fallback: AppColors.avatarColor(child.name)),
                radius: 16,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(child.name,
                        style: AppTypography.h3.copyWith(fontSize: 17)),
                    if (age != null)
                      Text('$age anos',
                          style: AppTypography.bodySm
                              .copyWith(color: AppColors.ink500, fontSize: 13)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Saldo',
                      style: AppTypography.bodySm.copyWith(
                          color: AppColors.ink500,
                          fontSize: 12,
                          fontWeight: AppTypography.bold)),
                  Text(Money.format(child.balanceCents),
                      style: AppTypography.h3
                          .copyWith(fontSize: 18, fontWeight: AppTypography.black)),
                ],
              ),
            ],
          ),
          if (goal != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text('${goal.emoji} ${goal.title}',
                      style: AppTypography.bodySm.copyWith(
                          color: AppColors.ink700,
                          fontWeight: AppTypography.bold,
                          fontSize: 12),
                      overflow: TextOverflow.ellipsis),
                ),
                Text(
                  '${Money.format(goal.currentCents)} / ${Money.format(goal.targetCents, withSymbol: false)}',
                  style: AppTypography.bodySm.copyWith(
                      color: AppColors.blue,
                      fontWeight: AppTypography.bold,
                      fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 6),
            AppProgressBar(value: goal.progress),
          ],
        ],
      ),
    );
  }
}
