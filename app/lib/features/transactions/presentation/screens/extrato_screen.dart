import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../children/presentation/providers/selected_child_provider.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../providers/transactions_providers.dart';
import '../widgets/transaction_row.dart';

class ExtratoScreen extends ConsumerWidget {
  const ExtratoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: childrenAsync.when(
        loading: () => const SafeArea(child: LoadingView()),
        error: (e, _) => SafeArea(
          child: ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(childrenListProvider.notifier).refresh(),
          ),
        ),
        data: (children) {
          if (children.isEmpty) {
            return const SafeArea(
              child: EmptyState(
                icon: AppIcon(AppIcons.wallet, size: 34, color: AppColors.blue),
                title: 'Sem extrato ainda',
                message:
                    'Cadastre uma criança para acompanhar depósitos, gastos e recompensas.',
              ),
            );
          }
          final selectedId =
              ref.watch(selectedChildIdProvider) ?? children.first.id;
          final child = children.firstWhere((c) => c.id == selectedId,
              orElse: () => children.first);
          return _ExtratoBody(child: child, children: children);
        },
      ),
    );
  }
}

class _ExtratoBody extends ConsumerWidget {
  const _ExtratoBody({required this.child, required this.children});

  final Child child;
  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(transactionsPeriodProvider);
    final query = (childId: child.id, period: period);
    final txAsync = ref.watch(transactionsProvider(query));

    return Column(
      children: [
        _GradientHeader(
          child: child,
          children: children,
          period: period,
          onSelectChild: (id) =>
              ref.read(selectedChildIdProvider.notifier).state = id,
          onSelectPeriod: (p) =>
              ref.read(transactionsPeriodProvider.notifier).state = p,
        ),
        Expanded(
          child: txAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: e.toString(),
              onRetry: () =>
                  ref.read(transactionsProvider(query).notifier).refresh(),
            ),
            data: (txs) => RefreshIndicator(
              color: AppColors.blue,
              onRefresh: () =>
                  ref.read(transactionsProvider(query).notifier).refresh(),
              child: txs.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 40),
                      EmptyState(
                        icon: AppIcon(AppIcons.wallet,
                            size: 34, color: AppColors.blue),
                        title: 'Nenhuma movimentação',
                        message:
                            'Ainda não há transações neste período. Deposite a mesada ou aprove uma tarefa para começar.',
                      ),
                    ])
                  : _GroupedList(txs: txs),
            ),
          ),
        ),
      ],
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.txs});

  final List<TransactionEntry> txs;

  @override
  Widget build(BuildContext context) {
    // Group by day label, preserving the incoming (assumed desc) order.
    final groups = <String, List<TransactionEntry>>{};
    for (final t in txs) {
      final key = t.createdAt == null ? 'Sem data' : Dates.groupLabel(t.createdAt!);
      groups.putIfAbsent(key, () => []).add(t);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
      children: [
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 6),
            child: Text(entry.key.toUpperCase(),
                style: AppTypography.caption
                    .copyWith(color: AppColors.ink400, letterSpacing: 1)),
          ),
          for (final t in entry.value) TransactionRow(entry: t),
        ],
      ],
    );
  }
}

class _GradientHeader extends StatelessWidget {
  const _GradientHeader({
    required this.child,
    required this.children,
    required this.period,
    required this.onSelectChild,
    required this.onSelectPeriod,
  });

  final Child child;
  final List<Child> children;
  final TransactionPeriod period;
  final ValueChanged<String> onSelectChild;
  final ValueChanged<TransactionPeriod> onSelectPeriod;

  @override
  Widget build(BuildContext context) {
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
          24, MediaQuery.of(context).padding.top + 12, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Extrato',
                    style: AppTypography.h1
                        .copyWith(color: Colors.white, fontSize: 22)),
              ),
              _ChildPill(
                child: child,
                children: children,
                onSelected: onSelectChild,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Saldo atual',
              style: AppTypography.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.82), fontSize: 13)),
          const SizedBox(height: 2),
          Text(Money.format(child.balanceCents),
              style: AppTypography.balance
                  .copyWith(color: Colors.white, fontSize: 34)),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              for (final p in TransactionPeriod.values) ...[
                _PeriodChip(
                  label: p.label,
                  selected: p == period,
                  onTap: () => onSelectPeriod(p),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ChildPill extends StatelessWidget {
  const _ChildPill({
    required this.child,
    required this.children,
    required this.onSelected,
  });

  final Child child;
  final List<Child> children;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final c in children)
          PopupMenuItem(value: c.id, child: Text(c.name)),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(child.name,
                style: AppTypography.bodySm.copyWith(
                    color: Colors.white, fontWeight: AppTypography.extraBold)),
            const SizedBox(width: 4),
            const AppIcon(AppIcons.chevronDown, size: 16, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label,
            style: AppTypography.bodySm.copyWith(
              color: selected ? AppColors.blueDark : Colors.white,
              fontWeight: AppTypography.extraBold,
              fontSize: 13,
            )),
      ),
    );
  }
}
