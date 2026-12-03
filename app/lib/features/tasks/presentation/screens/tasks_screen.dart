import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/soft_icon_tile.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../children/presentation/providers/selected_child_provider.dart';
import '../../../children/presentation/widgets/child_selector.dart';
import '../../domain/entities/task.dart';
import '../providers/tasks_providers.dart';
import '../widgets/task_row.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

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
              return const _NoChildren(title: 'Tarefas');
            }
            final selectedId = ref.watch(selectedChildIdProvider) ??
                children.first.id;
            final resolvedId = children.any((c) => c.id == selectedId)
                ? selectedId
                : children.first.id;
            return _TasksBody(childId: resolvedId, children: children);
          },
        ),
      ),
    );
  }
}

class _TasksBody extends ConsumerWidget {
  const _TasksBody({required this.childId, required this.children});

  final String childId;
  final List<Child> children;

  Future<void> _approve(
      BuildContext context, WidgetRef ref, Task task) async {
    final result =
        await ref.read(tasksRepositoryProvider).approveTask(task.id);
    if (!context.mounted) return;
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.read(tasksProvider(childId).notifier).refresh();
        ref.read(childrenListProvider.notifier).refresh();
        ref.invalidate(childDetailProvider(childId));
        AppFeedback.showSuccess(context,
            'Tarefa aprovada · ${Money.formatSigned(task.rewardCents)} creditados');
      },
    );
  }

  /// "Ainda não fez": desfaz o aviso da criança e devolve a tarefa para a
  /// lista de abertas. Pede confirmação porque, da ponta da criança, a tarefa
  /// simplesmente reaparece - e isso merece ser uma decisão consciente do
  /// adulto, não um toque errado na tela.
  Future<void> _reject(BuildContext context, WidgetRef ref, Task task) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ainda não fez?'),
        content: Text(
          '"${task.description}" volta para a lista de tarefas em aberto. '
          'Nenhum valor é creditado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Voltar para aberta'),
          ),
        ],
      ),
    );
    if (confirmou != true || !context.mounted) return;

    final result = await ref.read(tasksRepositoryProvider).rejectTask(task.id);
    if (!context.mounted) return;
    result.fold(
      (f) => AppFeedback.showError(context, f.message),
      (_) {
        ref.read(tasksProvider(childId).notifier).refresh();
        AppFeedback.showSuccess(context, 'Tarefa de volta em aberto');
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider(childId));
    return Column(
      children: [
        _Header(
          childrenList: children,
          selectedId: childId,
          onSelect: (id) =>
              ref.read(selectedChildIdProvider.notifier).state = id,
          onAdd: () => context.pushNamed<bool>(AppRoutes.nTaskForm,
              queryParameters: {'childId': childId}),
        ),
        Expanded(
          child: tasksAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: e.toString(),
              onRetry: () => ref.read(tasksProvider(childId).notifier).refresh(),
            ),
            data: (tasks) => _TaskList(
              tasks: tasks,
              childId: childId,
              onRefresh: () => ref.read(tasksProvider(childId).notifier).refresh(),
              onApprove: (t) => _approve(context, ref, t),
              onReject: (t) => _reject(context, ref, t),
              onEdit: (t) => context.pushNamed(AppRoutes.nTaskForm,
                  queryParameters: {'childId': childId}, extra: t),
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.tasks,
    required this.childId,
    required this.onRefresh,
    required this.onApprove,
    required this.onReject,
    required this.onEdit,
  });

  final List<Task> tasks;
  final String childId;
  final Future<void> Function() onRefresh;
  final void Function(Task) onApprove;
  final void Function(Task) onReject;
  final void Function(Task) onEdit;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return RefreshIndicator(
        color: AppColors.blue,
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 40),
            EmptyState(
              iconBackground: AppColors.blueTint,
              icon: const AppIcon(AppIcons.check, size: 34, color: AppColors.blue),
              title: 'Nenhuma tarefa ainda',
              message:
                  'Crie tarefas do dia a dia com recompensa. A criança as cumpre no cofrinho e você aprova por aqui.',
            ),
          ],
        ),
      );
    }

    final pending = tasks.where((t) => t.isPending).toList();
    final completed = tasks.where((t) => t.isCompleted).toList();
    final rewarded = tasks.where((t) => t.isRewarded).toList();

    return RefreshIndicator(
      color: AppColors.blue,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 30),
        children: [
          if (pending.isNotEmpty) ...[
            SectionHeader(
                title: 'Pendentes · ${pending.length}',
                leadingDotColor: AppColors.amber),
            const SizedBox(height: AppSpacing.md),
            for (final t in pending) ...[
              TaskRow(task: t, onTap: () => onEdit(t)),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
          if (completed.isNotEmpty) ...[
            const SectionHeader(
                title: 'Concluídas · aguardando você',
                leadingDotColor: AppColors.blue),
            const SizedBox(height: AppSpacing.md),
            for (final t in completed) ...[
              _AwaitingCard(
                task: t,
                onApprove: () => onApprove(t),
                onReject: () => onReject(t),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.md),
          ],
          if (rewarded.isNotEmpty) ...[
            SectionHeader(
                title: 'Recompensadas · ${rewarded.length}',
                leadingDotColor: AppColors.green),
            const SizedBox(height: AppSpacing.md),
            for (final t in rewarded) ...[
              TaskRow(task: t),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ],
      ),
    );
  }
}

/// Highlighted card for a task marked done on the piggy-bank, awaiting approval.
class _AwaitingCard extends StatelessWidget {
  const _AwaitingCard({
    required this.task,
    required this.onApprove,
    required this.onReject,
  });

  final Task task;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: AppColors.amber,
      borderWidth: 1.5,
      shadow: AppShadows.sm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SoftIconTile(
                size: 40,
                radius: 12,
                background: AppColors.amberTint,
                child: AppIcon(AppIcons.check, size: 20, color: AppColors.amberDark),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.description,
                        style: AppTypography.bodySm
                            .copyWith(fontWeight: AppTypography.bold)),
                    Text('Marcada como feita no cofrinho',
                        style: AppTypography.bodySm.copyWith(
                            color: AppColors.ink500, fontSize: 12)),
                  ],
                ),
              ),
              Text(Money.formatSigned(task.rewardCents),
                  style: AppTypography.h3
                      .copyWith(fontSize: 15, color: AppColors.green)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Aprovar e creditar recompensa',
            variant: AppButtonVariant.primary,
            onPressed: onApprove,
            icon: const AppIcon(AppIcons.check, size: 18, color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Deliberadamente discreto ao lado de "Aprovar": o caminho comum é a
          // criança ter feito mesmo. Mas sem esta saída o adulto ficava preso
          // entre creditar algo que não aconteceu e deixar o aviso pendurado.
          AppButton(
            label: 'Ainda não fez',
            variant: AppButtonVariant.text,
            onPressed: onReject,
          ),
        ],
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
                child: Text('Tarefas',
                    style: AppTypography.h1.copyWith(fontSize: 24)),
              ),
              _AddButton(onTap: onAdd),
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

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blue,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: const SizedBox(
          width: 38,
          height: 38,
          child: AppIcon(AppIcons.plus, size: 22, color: Colors.white),
        ),
      ),
    );
  }
}

class _NoChildren extends StatelessWidget {
  const _NoChildren({required this.title});
  final String title;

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
            child: Text(title, style: AppTypography.h1.copyWith(fontSize: 24)),
          ),
        ),
        const Expanded(
          child: EmptyState(
            icon: AppIcon(AppIcons.userPlus, size: 34, color: AppColors.blue),
            title: 'Cadastre uma criança primeiro',
            message:
                'As tarefas são vinculadas a uma criança. Adicione uma criança no início para começar.',
          ),
        ),
      ],
    );
  }
}
