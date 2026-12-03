import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../domain/entities/goal.dart';

/// A goal card. Completed goals render on a green gradient with a redeem CTA.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    this.onTap,
    this.onRedeem,
  });

  final Goal goal;
  final VoidCallback? onTap;
  final VoidCallback? onRedeem;

  @override
  Widget build(BuildContext context) {
    if (goal.isComplete && !goal.isRedeemed) {
      return _CompletedGoalCard(goal: goal, onRedeem: onRedeem, onTap: onTap);
    }
    return AppCard(
      onTap: onTap,
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${goal.emoji} ${goal.title}',
                    style: AppTypography.h3.copyWith(fontSize: 16),
                    overflow: TextOverflow.ellipsis),
              ),
              Text('${(goal.progress * 100).round()}%',
                  style: AppTypography.h3
                      .copyWith(fontSize: 16, color: AppColors.blue)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            goal.isRedeemed
                ? 'Resgatada'
                : 'Faltam ${Money.format(goal.remainingCents)}',
            style: AppTypography.bodySm.copyWith(color: AppColors.ink500),
          ),
          const SizedBox(height: AppSpacing.md),
          AppProgressBar(value: goal.progress, height: 10),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${Money.format(goal.currentCents)} / ${Money.format(goal.targetCents)}',
            style: AppTypography.bodySm.copyWith(
                color: AppColors.ink700, fontWeight: AppTypography.bold),
          ),
        ],
      ),
    );
  }
}

class _CompletedGoalCard extends StatelessWidget {
  const _CompletedGoalCard({required this.goal, this.onRedeem, this.onTap});

  final Goal goal;
  final VoidCallback? onRedeem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.green, Color(0xFF0FA36E)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
                color: Color(0x3312A150), blurRadius: 24, offset: Offset(0, 12)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${goal.emoji} ${goal.title}',
                          style: AppTypography.h3
                              .copyWith(color: Colors.white, fontSize: 16)),
                      Text('Meta atingida!',
                          style: AppTypography.bodySm.copyWith(
                              color: Colors.white.withValues(alpha: 0.9))),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('100%',
                      style: AppTypography.caption.copyWith(
                          color: Colors.white, letterSpacing: 0, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${Money.format(goal.currentCents)} / ${Money.format(goal.targetCents)}',
              style: AppTypography.bodySm.copyWith(
                  color: Colors.white, fontWeight: AppTypography.bold),
            ),
            const SizedBox(height: AppSpacing.md),
            _WhiteButton(
              label: '🎈 Comemorar e resgatar meta',
              onPressed: onRedeem,
            ),
          ],
        ),
      ),
    );
  }
}

class _WhiteButton extends StatelessWidget {
  const _WhiteButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          child: Text(label,
              style: AppTypography.button.copyWith(color: AppColors.green)),
        ),
      ),
    );
  }
}
