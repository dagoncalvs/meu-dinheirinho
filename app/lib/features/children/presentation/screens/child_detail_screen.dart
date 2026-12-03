import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/color_hex.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../tasks/presentation/providers/tasks_providers.dart';
import '../../../tasks/presentation/widgets/task_row.dart';
import '../../../transactions/domain/repositories/transactions_repository.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';
import '../../../transactions/presentation/widgets/transaction_row.dart';
import '../../domain/entities/child.dart';
import '../providers/children_providers.dart';
import '../widgets/quick_action.dart';

class ChildDetailScreen extends ConsumerWidget {
  const ChildDetailScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(childDetailProvider(childId));
    return Scaffold(
      backgroundColor: AppColors.background,
      body: async.when(
        loading: () => const SafeArea(child: LoadingView()),
        error: (e, _) => SafeArea(
          child: ErrorView(
            message: e.toString(),
            onRetry: () =>
                ref.read(childDetailProvider(childId).notifier).refresh(),
          ),
        ),
        data: (child) => RefreshIndicator(
          color: AppColors.blue,
          onRefresh: () =>
              ref.read(childDetailProvider(childId).notifier).refresh(),
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _GradientHeader(
                child: child,
                onBack: () => context.pop(),
                onEdit: () => context.pushNamed(
                  AppRoutes.nChildForm,
                  extra: child,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _QuickActionsGrid(child: child),
                    if (child.activeGoal != null) ...[
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(title: 'Meta em destaque'),
                      const SizedBox(height: AppSpacing.md),
                      _GoalHighlight(goal: child.activeGoal!),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    _PendingTasksSection(childId: child.id),
                    const SizedBox(height: AppSpacing.xl),
                    _RecentActivitySection(childId: child.id),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientHeader extends StatelessWidget {
  const _GradientHeader({
    required this.child,
    required this.onBack,
    required this.onEdit,
  });

  final Child child;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final age = child.ageYears;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E6BF3), AppColors.blueDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
          12, MediaQuery.of(context).padding.top + 8, 12, 26),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const AppIcon(AppIcons.chevronLeft,
                    size: 24, color: Colors.white),
              ),
              const Spacer(),
              IconButton(
                onPressed: onEdit,
                icon: const AppIcon(AppIcons.edit, size: 22, color: Colors.white),
                tooltip: 'Editar',
              ),
            ],
          ),
          AppAvatar(
            name: child.name,
            size: 66,
            radius: 20,
            color: hexToColor(child.avatarColorHex,
                    fallback: Colors.white.withValues(alpha: 0.22)) ??
                Colors.white24,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            age != null ? '${child.name}, $age anos' : child.name,
            style: AppTypography.h2.copyWith(color: Colors.white, fontSize: 20),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Saldo disponível',
              style: AppTypography.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.82), fontSize: 13)),
          const SizedBox(height: 2),
          Text(Money.format(child.balanceCents),
              style: AppTypography.balance.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({required this.child});

  final Child child;

  @override
  Widget build(BuildContext context) {
    final id = child.id;
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 2.6,
      children: [
        QuickAction(
          label: 'Depositar',
          color: AppColors.green,
          background: AppColors.greenTint,
          icon: const AppIcon(AppIcons.arrowDown, size: 20, color: AppColors.green),
          onTap: () => context.pushNamed(AppRoutes.nDeposit,
              pathParameters: {'id': id}, extra: child),
        ),
        QuickAction(
          label: 'Registrar gasto',
          color: AppColors.red,
          background: AppColors.redTint,
          icon: const AppIcon(AppIcons.arrowUp, size: 20, color: AppColors.red),
          onTap: () => context.pushNamed(AppRoutes.nExpense,
              pathParameters: {'id': id}, extra: child),
        ),
        QuickAction(
          label: 'Nova tarefa',
          color: AppColors.blue,
          background: AppColors.blueTint,
          icon: const AppIcon(AppIcons.check, size: 20, color: AppColors.blue),
          onTap: () => context.pushNamed(AppRoutes.nTaskForm,
              queryParameters: {'childId': id}),
        ),
        QuickAction(
          label: 'Nova meta',
          color: AppColors.amber,
          background: AppColors.amberTint,
          icon: const AppIcon(AppIcons.award, size: 20, color: AppColors.amberDark),
          onTap: () => context.pushNamed(AppRoutes.nGoalForm,
              queryParameters: {'childId': id}),
        ),
      ],
    );
  }
}

class _GoalHighlight extends StatelessWidget {
  const _GoalHighlight({required this.goal});

  final ChildGoalSummary goal;

  @override
  Widget build(BuildContext context) {
    final remaining = (goal.targetCents - goal.currentCents).clamp(0, 1 << 62);
    return AppCard(
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('${goal.emoji} ${goal.title}',
                    style: AppTypography.h3.copyWith(fontSize: 16)),
              ),
              Text('${(goal.progress * 100).round()}%',
                  style: AppTypography.h3.copyWith(
                      fontSize: 16,
                      color: goal.progress >= 1
                          ? AppColors.green
                          : AppColors.blue)),
            ],
          ),
          const SizedBox(height: 6),
          Text('Faltam ${Money.format(remaining)}',
              style: AppTypography.bodySm.copyWith(color: AppColors.ink500)),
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

/// Pending tasks awaiting the child, shown compactly on the detail screen.
class _PendingTasksSection extends ConsumerWidget {
  const _PendingTasksSection({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tasksProvider(childId));
    return async.maybeWhen(
      orElse: () => const SizedBox.shrink(),
      data: (tasks) {
        final pending = tasks.where((t) => !t.isRewarded).toList();
        if (pending.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Tarefas pendentes',
                    style: AppTypography.h3
                        .copyWith(fontWeight: AppTypography.black, fontSize: 17)),
                const SizedBox(width: AppSpacing.sm),
                StatusChip.pending(text: '${pending.length}'),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            for (final t in pending.take(3)) ...[
              TaskRow(task: t),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        );
      },
    );
  }
}

/// The most recent ledger entries for the child.
class _RecentActivitySection extends ConsumerWidget {
  const _RecentActivitySection({required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query =
        (childId: childId, period: TransactionPeriod.thisMonth);
    final async = ref.watch(transactionsProvider(query));
    return async.maybeWhen(
      orElse: () => const SizedBox.shrink(),
      data: (txs) {
        if (txs.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(title: 'Atividade recente'),
            const SizedBox(height: AppSpacing.xs),
            for (final t in txs.take(4)) TransactionRow(entry: t),
          ],
        );
      },
    );
  }
}
