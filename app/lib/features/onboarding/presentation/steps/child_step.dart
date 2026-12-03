import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../children/domain/repositories/children_repository.dart';
import '../../../children/presentation/providers/children_providers.dart';
import '../../../children/presentation/widgets/child_form_fields.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_scaffold.dart';

/// Passo 1 — a primeira criança. Único obrigatório: é o id dela que a meta e
/// o pareamento usam, e sem criança o app não tem o que mostrar.
class OnboardingChildStep extends ConsumerStatefulWidget {
  const OnboardingChildStep({super.key, required this.onVoltar});

  final VoidCallback onVoltar;

  @override
  ConsumerState<OnboardingChildStep> createState() =>
      _OnboardingChildStepState();
}

class _OnboardingChildStepState extends ConsumerState<OnboardingChildStep> {
  final _nome = TextEditingController();
  DateTime? _nascimento;
  Color _cor = AvatarColorPicker.swatches.first;
  bool _salvando = false;
  String? _erroNome;
  String? _erroData;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final escolhida = await BirthDateField.escolher(context, _nascimento);
    if (escolhida != null) {
      setState(() {
        _nascimento = escolhida;
        _erroData = null;
      });
    }
  }

  Future<void> _continuar() async {
    setState(() {
      _erroNome = Validators.required(_nome.text, field: 'O nome da criança');
      // Obrigatória no back-end, e o app usa a idade em vários lugares.
      _erroData = _nascimento == null ? 'Informe a data de nascimento.' : null;
    });
    if (_erroNome != null || _erroData != null) return;

    setState(() => _salvando = true);
    final resultado = await ref.read(childrenRepositoryProvider).createChild(
          ChildDraft(
            name: _nome.text.trim(),
            birthDate: _nascimento,
            avatarColorHex: colorToHex(_cor),
          ),
        );
    if (!mounted) return;
    setState(() => _salvando = false);

    resultado.fold(
      (falha) => AppFeedback.showError(context, falha.message),
      (crianca) {
        // A lista é atualizada já: quem sair do onboarding daqui para a frente
        // encontra a criança no início, não uma tela vazia.
        ref.read(childrenListProvider.notifier).refresh();
        ref
            .read(onboardingControllerProvider.notifier)
            .criancaCriada(crianca.id, crianca.name);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final previa = _nome.text.trim().isEmpty ? '?' : _nome.text.trim();
    return OnboardingScaffold(
      step: OnboardingStep.crianca,
      titulo: 'Quem vai poupar?',
      subtitulo: 'Comece por uma criança. Dá para adicionar outras depois.',
      onVoltar: widget.onVoltar,
      rodape: [
        AppButton(
          label: 'Continuar',
          loading: _salvando,
          onPressed: _continuar,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Column(
              children: [
                AppAvatar(name: previa, size: 88, color: _cor, radius: 26),
                const SizedBox(height: AppSpacing.sm),
                Text('Prévia do avatar',
                    style: AppTypography.bodySm
                        .copyWith(color: AppColors.ink500, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: 'Nome da criança',
            controller: _nome,
            hint: 'Ex.: Helena',
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            errorText: _erroNome,
            onChanged: (_) => setState(() => _erroNome = null),
          ),
          const SizedBox(height: AppSpacing.lg),
          BirthDateField(
            date: _nascimento,
            onTap: _escolherData,
            errorText: _erroData,
          ),
          const SizedBox(height: AppSpacing.lg),
          AvatarColorPicker(
            selected: _cor,
            onSelect: (c) => setState(() => _cor = c),
            // A cor não é enfeite: é a mesma que vira o fundo do cofrinho.
            label: 'Cor do avatar e do cofrinho',
          ),
        ],
      ),
    );
  }
}
