import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/dashed_add_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/soft_icon_tile.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/child.dart';
import '../providers/children_providers.dart';
import '../widgets/child_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _openChild(BuildContext context, String id) =>
      context.pushNamed(AppRoutes.nChildDetail, pathParameters: {'id': id});

  void _addChild(BuildContext context) =>
      context.pushNamed(AppRoutes.nChildForm);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.blue,
        onRefresh: () => ref.read(childrenListProvider.notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                greetingName: user?.displayName ?? 'responsável',
                totalCents: childrenAsync.valueOrNull
                        ?.fold<int>(0, (s, c) => s + c.balanceCents) ??
                    0,
                childrenCount: childrenAsync.valueOrNull?.length ?? 0,
                goalsCount: childrenAsync.valueOrNull
                        ?.where((c) => c.activeGoal != null)
                        .length ??
                    0,
                showBalance: childrenAsync.hasValue &&
                    (childrenAsync.valueOrNull?.isNotEmpty ?? false),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 30),
              sliver: childrenAsync.when(
                loading: () => const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 80),
                    child: LoadingView(),
                  ),
                ),
                error: (e, _) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 60),
                    child: ErrorView(
                      message: e.toString(),
                      onRetry: () =>
                          ref.read(childrenListProvider.notifier).refresh(),
                    ),
                  ),
                ),
                data: (children) =>
                    _childrenSliver(context, ref, children),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _childrenSliver(
    BuildContext context,
    WidgetRef ref,
    List<Child> children,
  ) {
    if (children.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: EmptyState(
            iconBackground: AppColors.blueTint,
            icon: const AppIcon(AppIcons.userPlus, size: 34, color: AppColors.blue),
            title: 'Vamos configurar sua conta',
            message:
                'Em quatro passos: a primeira criança, a primeira meta, sua chave PIX e o cofrinho. Dá para pular o que quiser.',
            actionLabel: 'Começar configuração',
            // Conta sem nenhuma criança é conta não configurada — e o passo 1
            // do onboarding é exatamente o formulário que ficava aqui. Quem só
            // quer cadastrar a criança pula os outros três.
            onAction: () => context.push(AppRoutes.onboarding),
          ),
        ),
      );
    }

    return SliverList.list(
      children: [
        SectionHeader(
          title: 'Suas crianças',
          actionLabel: children.length > 1 ? 'Ver todas' : null,
          onAction: children.length > 1 ? () {} : null,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final child in children) ...[
          ChildCard(child: child, onTap: () => _openChild(context, child.id)),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.xs),
        DashedAddButton(
          label: 'Adicionar criança',
          onTap: () => _addChild(context),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.greetingName,
    required this.totalCents,
    required this.childrenCount,
    required this.goalsCount,
    required this.showBalance,
  });

  final String greetingName;
  final int totalCents;
  final int childrenCount;
  final int goalsCount;
  final bool showBalance;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
          24, MediaQuery.of(context).padding.top + 12, 24, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Olá,',
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.ink500)),
                    Text('$greetingName 👋',
                        style: AppTypography.h1.copyWith(fontSize: 23),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Stack(
                children: [
                  const SoftIconTile(
                    size: 44,
                    background: AppColors.blueTint,
                    child:
                        AppIcon(AppIcons.bell, size: 22, color: AppColors.blue),
                  ),
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: AppColors.blueTint, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (showBalance) ...[
            const SizedBox(height: 18),
            _BalanceCard(
              totalCents: totalCents,
              childrenCount: childrenCount,
              goalsCount: goalsCount,
            ),
          ],
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.totalCents,
    required this.childrenCount,
    required this.goalsCount,
  });

  final int totalCents;
  final int childrenCount;
  final int goalsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E6BF3), AppColors.blueDark, AppColors.teal],
          stops: [0.0, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              color: Color(0x4D2563EB), blurRadius: 30, offset: Offset(0, 14)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo total das crianças',
              style: AppTypography.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontWeight: AppTypography.bold,
                  fontSize: 13)),
          const SizedBox(height: 2),
          Text(Money.format(totalCents),
              style: AppTypography.balance.copyWith(color: Colors.white, fontSize: 38)),
          const SizedBox(height: 12),
          Row(
            children: [
              _Legend(
                  color: const Color(0xFF7EF0B6),
                  label:
                      '$childrenCount ${childrenCount == 1 ? 'criança' : 'crianças'}'),
              const SizedBox(width: 18),
              _Legend(
                  color: const Color(0xFFFFD37A),
                  label:
                      '$goalsCount ${goalsCount == 1 ? 'meta ativa' : 'metas ativas'}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: AppTypography.bodySm.copyWith(
                color: Colors.white,
                fontWeight: AppTypography.bold,
                fontSize: 13)),
      ],
    );
  }
}
