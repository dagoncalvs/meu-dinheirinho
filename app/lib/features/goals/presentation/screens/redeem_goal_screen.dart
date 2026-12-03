import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/soft_icon_tile.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../domain/entities/goal.dart';
import '../providers/goals_providers.dart';

class RedeemGoalScreen extends ConsumerStatefulWidget {
  const RedeemGoalScreen({super.key, required this.goal});

  final Goal goal;

  @override
  ConsumerState<RedeemGoalScreen> createState() => _RedeemGoalScreenState();
}

class _RedeemGoalScreenState extends ConsumerState<RedeemGoalScreen> {
  bool _redeeming = false;

  Future<void> _confirm() async {
    setState(() => _redeeming = true);
    final result =
        await ref.read(goalsRepositoryProvider).redeemGoal(widget.goal.id);
    if (!mounted) return;
    setState(() => _redeeming = false);
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.invalidate(goalsProvider(widget.goal.childId));
        ref.read(childrenListProvider.notifier).refresh();
        ref.invalidate(childDetailProvider(widget.goal.childId));
        AppFeedback.showSuccess(context, 'Meta resgatada 🎉');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goal;
    final children = ref.watch(childrenListProvider).valueOrNull ?? const [];
    final child = children.where((c) => c.id == goal.childId).firstOrNull;
    final childName = child?.name ?? 'a criança';
    final balanceAfter =
        child == null ? null : child.balanceCents - goal.targetCents;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _CelebrationHeader(goal: goal, childName: childName),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                children: [
                  AppCard(
                    child: Column(
                      children: [
                        _SummaryRow(label: 'Criança', value: childName),
                        const Divider(height: 24),
                        _SummaryRow(
                            label: 'Valor da meta',
                            value: Money.format(goal.targetCents)),
                        if (balanceAfter != null) ...[
                          const Divider(height: 24),
                          _SummaryRow(
                            label: 'Saldo após resgate',
                            value: Money.format(balanceAfter),
                            valueColor: AppColors.red,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.amberTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppIcon(AppIcons.info,
                            size: 20, color: AppColors.amberDark),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Resgatar registra uma saída do valor da meta no saldo de $childName. O cofrinho toca a animação de comemoração. 🎉',
                            style: AppTypography.bodySm
                                .copyWith(color: AppColors.amberDark, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _GreenButton(
                    label: 'Confirmar resgate',
                    loading: _redeeming,
                    onPressed: _confirm,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(
                    label: 'Agora não',
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CelebrationHeader extends StatelessWidget {
  const _CelebrationHeader({required this.goal, required this.childName});

  final Goal goal;
  final String childName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.green, Color(0xFF0FA36E)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
          12, MediaQuery.of(context).padding.top + 8, 12, 28),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => context.pop(),
              icon: const AppIcon(AppIcons.close, size: 24, color: Colors.white),
            ),
          ),
          SoftIconTile(
            size: 88,
            radius: 26,
            background: Colors.white.withValues(alpha: 0.2),
            child: Text(goal.emoji, style: const TextStyle(fontSize: 44)),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Meta atingida! 🎉',
              style: AppTypography.h2.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text('$childName juntou tudo para a',
              style: AppTypography.bodySm
                  .copyWith(color: Colors.white.withValues(alpha: 0.9))),
          Text(goal.title,
              style: AppTypography.h1.copyWith(color: Colors.white, fontSize: 26)),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTypography.bodySm.copyWith(color: AppColors.ink500)),
        Text(value,
            style: AppTypography.h3.copyWith(
                fontSize: 16, color: valueColor ?? AppColors.ink900)),
      ],
    );
  }
}

class _GreenButton extends StatelessWidget {
  const _GreenButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.green,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 17),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.white),
                )
              : Text(label,
                  style: AppTypography.button.copyWith(color: Colors.white)),
        ),
      ),
    );
  }
}
