import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../children/presentation/providers/selected_child_provider.dart';
import '../../../children/presentation/widgets/child_selector.dart';
import '../../domain/entities/goal.dart';
import '../providers/goals_providers.dart';
import '../widgets/goal_card.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: childrenAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(childrenListProvider.notifier).refresh(),
          ),
          data: (children) {
            if (children.isEmpty) {
              return const _NoChildrenGoals();
            }
            final selectedId =
                ref.watch(selectedChildIdProvider) ?? children.first.id;
            final resolvedId = children.any((c) => c.id == selectedId)
                ? selectedId
                : children.first.id;
            return _GoalsBody(childId: resolvedId, children: children);
          },
        ),
      ),
    );
  }
}

class _GoalsBody extends ConsumerWidget {
  const _GoalsBody({required this.childId, required this.children});

  final String childId;
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider(childId));
    return Column(
      children: [
        _Header(
          childrenList: children,
          selectedId: childId,
          onSelect: (id) =>
              ref.read(selectedChildIdProvider.notifier).state = id,
          onAdd: () => context.pushNamed(AppRoutes.nGoalForm,
              queryParameters: {'childId': childId}),
        ),
        Expanded(
          child: goalsAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: e.toString(),
              onRetry: () => ref.read(goalsProvider(childId).notifier).refresh(),
            ),
            data: (goals) => _GoalList(
              goals: goals,
              onRefresh: () => ref.read(goalsProvider(childId).notifier).refresh(),
              onEdit: (g) => context.pushNamed(AppRoutes.nGoalForm,
                  queryParameters: {'childId': childId}, extra: g),
              onRedeem: (g) => context.pushNamed(AppRoutes.nRedeemGoal,
                  pathParameters: {'id': g.id}, extra: g),
            ),
          ),
        ),
      ],
    );
  }
}

class _GoalList extends StatelessWidget {
  const _GoalList({
    required this.goals,
    required this.onRefresh,
    required this.onEdit,
    required this.onRedeem,
  });

  final List<Goal> goals;
  final Future<void> Function() onRefresh;
  final void Function(Goal) onEdit;
  final void Function(Goal) onRedeem;

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) {
      return RefreshIndicator(
        color: AppColors.blue,
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 40),
            EmptyState(
              iconBackground: AppColors.amberTint,
              icon: const AppIcon(AppIcons.award, size: 34, color: AppColors.amberDark),
              title: 'Nenhuma meta ainda',
              message:
                  'Defina um sonho de consumo com valor-alvo. A criança acompanha a barra de progresso encher no cofrinho.',
            ),
          ],
        ),
      );
    }
    // Completed-but-not-redeemed goals float to the top.
    final sorted = [...goals]..sort((a, b) {
        final aTop = a.isComplete && !a.isRedeemed ? 0 : 1;
        final bTop = b.isComplete && !b.isRedeemed ? 0 : 1;
        return aTop.compareTo(bTop);
      });
    return RefreshIndicator(
      color: AppColors.blue,
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          final g = sorted[i];
          return GoalCard(
            goal: g,
            onTap: () => onEdit(g),
            onRedeem: () => onRedeem(g),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.childrenList,
    required this.selectedId,
    required this.onSelect,
    required this.onAdd,
  });

  final List<Child> childrenList;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child:
                    Text('Metas', style: AppTypography.h1.copyWith(fontSize: 24)),
              ),
              Material(
                color: AppColors.blue,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(12),
                  child: const SizedBox(
                    width: 38,
                    height: 38,
                    child: AppIcon(AppIcons.plus, size: 22, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ChildSelector(
            children: childrenList,
            selectedId: selectedId,
            onSelected: onSelect,
          ),
        ],
      ),
    );
  }
}

class _NoChildrenGoals extends StatelessWidget {
  const _NoChildrenGoals();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Metas', style: AppTypography.h1.copyWith(fontSize: 24)),
          ),
        ),
        const Expanded(
          child: EmptyState(
            iconBackground: AppColors.amberTint,
            icon: AppIcon(AppIcons.award, size: 34, color: AppColors.amberDark),
            title: 'Cadastre uma criança primeiro',
            message:
                'As metas são vinculadas a uma criança. Adicione uma criança no início para começar.',
          ),
        ),
      ],
    );
  }
}
