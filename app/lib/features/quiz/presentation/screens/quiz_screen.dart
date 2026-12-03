import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../children/presentation/providers/selected_child_provider.dart';
import '../../../children/presentation/widgets/child_selector.dart';
import '../../domain/entities/quiz_question.dart';
import '../providers/quiz_providers.dart';
import '../widgets/edit_reward_sheet.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenAsync = ref.watch(childrenListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const AppIcon(AppIcons.chevronLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Educação financeira'),
      ),
      body: SafeArea(
        top: false,
        child: childrenAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => ErrorView(
            message: e.toString(),
            onRetry: () => ref.read(childrenListProvider.notifier).refresh(),
          ),
          data: (children) {
            if (children.isEmpty) {
              return const EmptyState(
                iconBackground: AppColors.amberTint,
                icon: AppIcon(AppIcons.award, size: 34, color: AppColors.amberDark),
                title: 'Cadastre uma criança primeiro',
                message:
                    'O quiz é configurado por criança. Adicione uma criança para autorizar perguntas.',
              );
            }
            final selectedId =
                ref.watch(selectedChildIdProvider) ?? children.first.id;
            final child = children.firstWhere((c) => c.id == selectedId,
                orElse: () => children.first);
            return _QuizBody(child: child, children: children);
          },
        ),
      ),
    );
  }
}

class _QuizBody extends ConsumerWidget {
  const _QuizBody({required this.child, required this.children});

  final Child child;
  final List<Child> children;

  Future<void> _editReward(
      BuildContext context, WidgetRef ref, int current) async {
    final newCents = await showEditRewardSheet(
      context,
      currentCents: current,
      childName: child.name,
    );
    if (newCents == null || !context.mounted) return;
    final error =
        await ref.read(quizProvider(child.id).notifier).updateDefaultReward(newCents);
    if (!context.mounted) return;
    if (error != null) {
      AppFeedback.showError(context, error);
    } else {
      AppFeedback.showSuccess(context, 'Recompensa padrão atualizada');
    }
  }

  Future<void> _toggle(
      BuildContext context, WidgetRef ref, QuizQuestion q, bool v) async {
    final error = await ref.read(quizProvider(child.id).notifier).toggle(q.id, v);
    if (context.mounted && error != null) AppFeedback.showError(context, error);
  }

  Future<void> _editarLimite(
      BuildContext context, WidgetRef ref, int? atual) async {
    // Opções fixas em vez de campo livre: o responsável decide uma dosagem,
    // não um número qualquer, e evita digitar no celular por um valor.
    const opcoes = <int?>[3, 5, 10, 15, null];
    final escolha = await showModalBottomSheet<Object?>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text('Perguntas por dia',
                style: AppTypography.h3.copyWith(fontSize: 17)),
            const SizedBox(height: AppSpacing.sm),
            for (final o in opcoes)
              ListTile(
                title: Text(o == null ? 'Sem limite' : '$o por dia'),
                trailing: atual == o
                    ? const AppIcon(AppIcons.check, color: AppColors.green)
                    : null,
                // `null` é opção válida, então o sentinela de "cancelou" é
                // fechar sem escolher — daí o retorno ser Object?.
                onTap: () => Navigator.pop(ctx, o ?? 'sem-limite'),
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
    if (escolha == null || !context.mounted) return;
    final limite = escolha == 'sem-limite' ? null : escolha as int;

    final erro =
        await ref.read(quizProvider(child.id).notifier).setDailyLimit(limite);
    if (!context.mounted) return;
    if (erro != null) {
      AppFeedback.showError(context, erro);
    } else {
      AppFeedback.showSuccess(
          context,
          limite == null
              ? 'Sem limite diário'
              : 'Limite de $limite por dia');
    }
  }

  Future<void> _toggleTea(BuildContext context, WidgetRef ref, bool v) async {
    final error =
        await ref.read(quizProvider(child.id).notifier).setTeaProfile(v);
    if (!context.mounted) return;
    if (error != null) {
      AppFeedback.showError(context, error);
    } else {
      AppFeedback.showSuccess(
          context,
          v
              ? 'Perguntas adaptadas para TEA'
              : 'Perguntas na redação padrão');
    }
  }

  Future<void> _toggleQuiz(BuildContext context, WidgetRef ref, bool v) async {
    final error =
        await ref.read(quizProvider(child.id).notifier).setQuizEnabled(v);
    if (!context.mounted) return;
    if (error != null) {
      AppFeedback.showError(context, error);
    } else {
      AppFeedback.showSuccess(
          context, v ? 'Quiz ligado no cofrinho' : 'Quiz desligado no cofrinho');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(quizProvider(child.id));
    final ageFilter = ref.watch(quizAgeFilterProvider);

    return Column(
      children: [
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Autorize perguntas para o cofrinho de ${child.name}',
                  style: AppTypography.bodySm.copyWith(color: AppColors.ink500)),
              const SizedBox(height: AppSpacing.md),
              ChildSelector(
                children: children,
                selectedId: child.id,
                onSelected: (id) =>
                    ref.read(selectedChildIdProvider.notifier).state = id,
              ),
            ],
          ),
        ),
        Expanded(
          child: board.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: e.toString(),
              onRetry: () => ref.read(quizProvider(child.id).notifier).refresh(),
            ),
            data: (data) {
              final filtered = ageFilter == null
                  ? data.questions
                  : data.questions
                      .where((q) => q.ageGroup == ageFilter)
                      .toList();
              final ageGroups = {
                for (final q in data.questions) q.ageGroup
              }.toList();
              return RefreshIndicator(
                color: AppColors.blue,
                onRefresh: () =>
                    ref.read(quizProvider(child.id).notifier).refresh(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
                  children: [
                    _MasterSwitch(
                      enabled: data.enabled,
                      childName: child.name,
                      onChanged: (v) => _toggleQuiz(context, ref, v),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Desligado, nada abaixo chega ao cofrinho — a lista fica
                    // esmaecida pra deixar isso óbvio, em vez de sugerir que
                    // as autorizações por pergunta ainda valem.
                    Opacity(
                      opacity: data.enabled ? 1 : 0.45,
                      child: IgnorePointer(
                        ignoring: !data.enabled,
                        child: Column(children: [
                    _RewardBanner(
                      cents: data.defaultRewardCents,
                      onEdit: () =>
                          _editReward(context, ref, data.defaultRewardCents),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _LimitTile(
                      limit: data.dailyLimit,
                      answeredToday: data.answeredToday,
                      onEdit: () =>
                          _editarLimite(context, ref, data.dailyLimit),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _TeaTile(
                      enabled: data.teaProfile,
                      childName: child.name,
                      onChanged: (v) => _toggleTea(context, ref, v),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _AgeChips(
                      groups: ageGroups,
                      selected: ageFilter,
                      onSelected: (g) => ref
                          .read(quizAgeFilterProvider.notifier)
                          .state = g,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: EmptyState(
                          iconBackground: AppColors.amberTint,
                          icon: AppIcon(AppIcons.award,
                              size: 34, color: AppColors.amberDark),
                          title: 'Nenhuma pergunta',
                          message:
                              'Não há perguntas para esta faixa etária ainda.',
                        ),
                      )
                    else
                      for (final q in filtered) ...[
                        _QuestionCard(
                          question: q,
                          onToggle: (v) => _toggle(context, ref, q, v),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                        ]),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _RewardBanner extends StatelessWidget {
  const _RewardBanner({required this.cents, required this.onEdit});
  final int cents;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.amberTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const AppIcon(AppIcons.award, size: 22, color: AppColors.amberDark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recompensa padrão por acerto',
                    style: AppTypography.bodySm.copyWith(
                        color: AppColors.amberDark, fontSize: 12)),
                Text(Money.format(cents),
                    style: AppTypography.h3
                        .copyWith(fontSize: 18, color: AppColors.amberDark)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: Text('Editar',
                style: AppTypography.bodySm.copyWith(
                    color: AppColors.amberDark,
                    fontWeight: AppTypography.extraBold)),
          ),
        ],
      ),
    );
  }
}

class _AgeChips extends StatelessWidget {
  const _AgeChips({
    required this.groups,
    required this.selected,
    required this.onSelected,
  });

  final List<String> groups;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip('Todas', selected == null, () => onSelected(null)),
          for (final g in groups) ...[
            const SizedBox(width: 8),
            _chip(g, selected == g, () => onSelected(g)),
          ],
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.blue : const Color(0xFFEEF1F7),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label,
            style: AppTypography.bodySm.copyWith(
              color: active ? Colors.white : AppColors.ink700,
              fontWeight: AppTypography.extraBold,
              fontSize: 13,
            )),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question, required this.onToggle});

  final QuizQuestion question;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: question.enabled ? 1 : 0.65,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(question.text,
                      style: AppTypography.bodySm
                          .copyWith(fontWeight: AppTypography.extraBold)),
                ),
                Switch.adaptive(
                  value: question.enabled,
                  activeTrackColor: AppColors.blue,
                  onChanged: onToggle,
                ),
              ],
            ),
            if ((question.explanation ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                question.explanation!,
                style: AppTypography.bodySm.copyWith(
                    color: AppColors.ink500, fontSize: 12, height: 1.3),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if ((question.category ?? '').isNotEmpty) ...[
                  _tag(question.category!),
                  const SizedBox(width: 6),
                ],
                _tag(question.ageGroup),
                const Spacer(),
                Text(
                  question.enabled
                      ? Money.formatSigned(question.rewardCents)
                      : 'Desabilitada',
                  style: AppTypography.bodySm.copyWith(
                    color: question.enabled ? AppColors.green : AppColors.ink500,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF1F7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label,
          style: AppTypography.bodySm.copyWith(
              color: AppColors.ink500,
              fontSize: 11,
              fontWeight: AppTypography.bold)),
    );
  }
}


/// Interruptor geral do quiz para a criança (`quizHabilitado`).
///
/// Sem ele, o cofrinho tinha um comportamento que ninguém conseguia acionar:
/// o firmware já trata o 403 de `/device/quiz/*` e esconde a feature, mas o
/// responsável não tinha onde desligar.
class _MasterSwitch extends StatelessWidget {
  const _MasterSwitch({
    required this.enabled,
    required this.childName,
    required this.onChanged,
  });

  final bool enabled;
  final String childName;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quiz no cofrinho',
                  style: AppTypography.bodySm
                      .copyWith(fontWeight: AppTypography.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  enabled
                      ? '$childName pode responder e ganhar recompensas.'
                      : 'Desligado — o cofrinho esconde o quiz.',
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.ink500, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: enabled,
            activeThumbColor: AppColors.green,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}


/// Perguntas adaptadas para TEA.
///
/// Nasceu de um teste de campo com uma criança diagnosticada com TEA: ela
/// dominava o conteúdo e errava os enunciados que pediam interpretação,
/// porque respondia ao que estava escrito. A literatura explica o porquê -
/// Kalandadze et al. (2018), metanálise de 41 estudos, acharam desvantagem
/// média de g = -0,57 na compreensão de linguagem figurada no TEA, que some
/// quando os grupos são pareados por habilidade linguística. Ou seja, o
/// enunciado figurado estava medindo linguagem, não educação financeira.
///
/// SOBRE O TEXTO DA TELA: o título nomeia PARA QUEM é, porque é assim que um
/// responsável procura o recurso; a linha de baixo diz O QUE MUDA, porque é
/// onde cabe a honestidade. Não é um catálogo separado, não facilita a
/// pergunta e não altera a recompensa: é a mesma pergunta, a mesma habilidade
/// da Matriz do BCB e a mesma resposta certa, escrita sem sentido figurado.
///
/// SOBRE O ÍCONE: a fita de quebra-cabeça é o símbolo adotado no Brasil pela
/// Lei 13.977/2020 (Lei Romeo Mion), que o usa na CIPTEA. Vale saber que ele
/// é contestado por parte do movimento de autodefesa autista, que prefere o
/// símbolo de infinito; trocar é só substituir o PNG em assets/images/.
class _TeaTile extends StatelessWidget {
  const _TeaTile({
    required this.enabled,
    required this.childName,
    required this.onChanged,
  });

  final bool enabled;
  final String childName;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          // Decorativa: o rótulo ao lado já diz o que o recurso faz, e sem
          // isto o leitor de tela anuncia um "imagem" solto antes do texto.
          const ExcludeSemantics(
            child: Image(
              image: AssetImage('assets/images/autism-ribbon.png'),
              width: 30,
              height: 30,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perguntas adaptadas para TEA',
                  style: AppTypography.bodySm
                      .copyWith(fontWeight: AppTypography.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  enabled
                      ? '$childName recebe as mesmas perguntas em linguagem literal.'
                      : 'Enunciados literais, sem figura de linguagem.',
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.ink500, fontSize: 12),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: enabled,
            activeThumbColor: AppColors.green,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}


/// Teto diário de perguntas. Mostra também o consumo de hoje: sem isso o
/// responsável escolheria um número no escuro.
class _LimitTile extends StatelessWidget {
  const _LimitTile({
    required this.limit,
    required this.answeredToday,
    required this.onEdit,
  });

  final int? limit;
  final int answeredToday;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final esgotou = limit != null && answeredToday >= limit!;
    return AppCard(
      onTap: onEdit,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Perguntas por dia',
                    style: AppTypography.bodySm
                        .copyWith(fontWeight: AppTypography.bold)),
                const SizedBox(height: 2),
                Text(
                  limit == null
                      ? 'Sem limite · $answeredToday hoje'
                      : '$answeredToday de $limit usadas hoje',
                  style: AppTypography.bodySm.copyWith(
                    color: esgotou ? AppColors.amberDark : AppColors.ink500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            limit == null ? '∞' : '$limit',
            style: AppTypography.h3.copyWith(fontSize: 18, color: AppColors.blue),
          ),
          const SizedBox(width: AppSpacing.sm),
          const AppIcon(AppIcons.chevronRight, size: 18, color: AppColors.ink500),
        ],
      ),
    );
  }
}
