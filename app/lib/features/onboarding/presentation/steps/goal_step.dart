import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/money_field.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../goals/domain/repositories/goals_repository.dart';
import '../../../goals/presentation/providers/goals_providers.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_scaffold.dart';

/// Passo 2 — a primeira meta.
///
/// Pulável, mas é o passo que faz o resto valer a pena: sem meta o cofrinho
/// mostra um saldo e nada mais. Foi o que a sessão com as crianças mostrou —
/// metas atraem toque, saldo sozinho não.
class OnboardingGoalStep extends ConsumerStatefulWidget {
  const OnboardingGoalStep({
    super.key,
    required this.childId,
    required this.childName,
    required this.onVoltar,
    required this.onPular,
  });

  final String childId;
  final String childName;
  final VoidCallback onVoltar;
  final VoidCallback onPular;

  @override
  ConsumerState<OnboardingGoalStep> createState() => _OnboardingGoalStepState();
}

class _OnboardingGoalStepState extends ConsumerState<OnboardingGoalStep> {
  static const _emojis = ['🎮', '🚲', '📱', '⚽', '🎨', '🎁', '📚', '🛴'];

  final _titulo = TextEditingController();
  final _alvo = TextEditingController();
  String _emoji = _emojis.first;
  bool _salvando = false;
  String? _erroTitulo;
  String? _erroAlvo;

  @override
  void dispose() {
    _titulo.dispose();
    _alvo.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    final alvoCentavos = centsFromText(_alvo.text);
    setState(() {
      _erroTitulo = Validators.required(_titulo.text, field: 'A descrição');
      _erroAlvo =
          alvoCentavos <= 0 ? 'Informe um valor-alvo maior que zero.' : null;
    });
    if (_erroTitulo != null || _erroAlvo != null) return;

    setState(() => _salvando = true);
    final resultado = await ref.read(goalsRepositoryProvider).createGoal(
          GoalDraft(
            childId: widget.childId,
            title: _titulo.text.trim(),
            emoji: _emoji,
            targetCents: alvoCentavos,
          ),
        );
    if (!mounted) return;
    setState(() => _salvando = false);

    resultado.fold(
      (falha) => AppFeedback.showError(context, falha.message),
      (_) {
        ref.invalidate(goalsProvider(widget.childId));
        ref.read(childrenListProvider.notifier).refresh();
        ref.read(onboardingControllerProvider.notifier).metaCriada();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: OnboardingStep.meta,
      titulo: 'O que ${widget.childName} quer?',
      subtitulo:
          'Uma meta dá sentido ao cofrinho: a criança vê o quanto falta a cada '
          'tarefa concluída.',
      onVoltar: widget.onVoltar,
      onPular: widget.onPular,
      rodape: [
        AppButton(
          label: 'Continuar',
          loading: _salvando,
          onPressed: _continuar,
        ),
        AppButton.text(
          label: 'Criar meta depois',
          onPressed: widget.onPular,
          expand: true,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Descrição da meta',
            controller: _titulo,
            hint: 'Ex.: Bicicleta nova',
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            errorText: _erroTitulo,
            onChanged: (_) => setState(() => _erroTitulo = null),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Valor-alvo',
            controller: _alvo,
            hint: '0,00',
            leading: Text('R\$',
                style: AppTypography.body.copyWith(color: AppColors.ink500)),
            keyboardType: const TextInputType.numberWithOptions(decimal: false),
            inputFormatters: [CentavosInputFormatter()],
            errorText: _erroAlvo,
            onChanged: (_) => setState(() => _erroAlvo = null),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Ícone', style: AppTypography.fieldLabel),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final e in _emojis)
                GestureDetector(
                  onTap: () => setState(() => _emoji = e),
                  child: Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _emoji == e ? AppColors.blueTint : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _emoji == e ? AppColors.blue : AppColors.line,
                        width: _emoji == e ? 2 : 1.5,
                      ),
                    ),
                    child: Text(e, style: const TextStyle(fontSize: 24)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
