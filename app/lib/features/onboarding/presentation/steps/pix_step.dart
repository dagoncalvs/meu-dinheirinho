import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../pix/domain/entities/pix_key.dart';
import '../../../pix/presentation/providers/pix_providers.dart';
import '../providers/onboarding_controller.dart';
import '../widgets/onboarding_scaffold.dart';

/// Passo 3 — a chave PIX do responsável.
///
/// É a mais fácil de pular e a que mais merece a opção: a chave é um dado
/// pessoal do adulto, e quem acabou de criar a conta tem todo o direito de não
/// querer entregá-la ainda. Quem pular acha o mesmo formulário em Mais → Conta.
class OnboardingPixStep extends ConsumerStatefulWidget {
  const OnboardingPixStep({
    super.key,
    required this.onVoltar,
    required this.onPular,
  });

  final VoidCallback onVoltar;
  final VoidCallback onPular;

  @override
  ConsumerState<OnboardingPixStep> createState() => _OnboardingPixStepState();
}

class _OnboardingPixStepState extends ConsumerState<OnboardingPixStep> {
  final _chave = TextEditingController();
  final _cidade = TextEditingController();
  PixKeyType _tipo = PixKeyType.cpf;
  bool _salvando = false;
  String? _erroChave;
  String? _erroCidade;

  @override
  void dispose() {
    _chave.dispose();
    _cidade.dispose();
    super.dispose();
  }

  /// Só confere preenchimento. O formato é validado e normalizado no
  /// back-end — duplicar a regra aqui criaria duas verdades sobre o que é uma
  /// chave válida.
  bool _validar() {
    setState(() {
      _erroChave = _chave.text.trim().isEmpty ? 'Informe a chave' : null;
      _erroCidade = _cidade.text.trim().isEmpty ? 'Informe a cidade' : null;
    });
    return _erroChave == null && _erroCidade == null;
  }

  Future<void> _continuar() async {
    if (!_validar()) return;
    setState(() => _salvando = true);
    final erro = await ref.read(pixKeyProvider.notifier).save(
          type: _tipo,
          key: _chave.text.trim(),
          city: _cidade.text.trim(),
        );
    if (!mounted) return;
    setState(() => _salvando = false);
    if (erro != null) {
      AppFeedback.showError(context, erro);
      return;
    }
    ref.read(onboardingControllerProvider.notifier).pixSalvo();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingScaffold(
      step: OnboardingStep.pix,
      titulo: 'Receber presentes',
      subtitulo:
          'Com uma chave PIX, o cofrinho mostra um QR para avós e padrinhos '
          'depositarem direto na sua conta.',
      onVoltar: widget.onVoltar,
      onPular: widget.onPular,
      rodape: [
        AppButton(
          label: 'Continuar',
          loading: _salvando,
          onPressed: _continuar,
        ),
        AppButton.text(
          label: 'Cadastrar depois',
          onPressed: widget.onPular,
          expand: true,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _AvisoDinheiro(),
          const SizedBox(height: AppSpacing.lg),
          Text('Tipo da chave', style: AppTypography.fieldLabel),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in PixKeyType.values)
                ChoiceChip(
                  label: Text(t.label),
                  selected: _tipo == t,
                  onSelected: (_) => setState(() {
                    _tipo = t;
                    _erroChave = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Chave',
            controller: _chave,
            hint: _tipo.hint,
            errorText: _erroChave,
            keyboardType: switch (_tipo) {
              PixKeyType.email => TextInputType.emailAddress,
              PixKeyType.phone => TextInputType.phone,
              PixKeyType.cpf || PixKeyType.cnpj => TextInputType.number,
              PixKeyType.random => TextInputType.text,
            },
            onChanged: (_) => setState(() => _erroChave = null),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Cidade',
            controller: _cidade,
            hint: 'Belo Horizonte',
            errorText: _erroCidade,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() => _erroCidade = null),
          ),
        ],
      ),
    );
  }
}

/// O ponto mais importante desta tela, e o que justifica pedir a chave: o
/// dinheiro nunca passa pelo app. Dito antes de o campo aparecer.
class _AvisoDinheiro extends StatelessWidget {
  const _AvisoDinheiro();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.blueTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIcon(AppIcons.info, size: 20, color: AppColors.blue),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'O dinheiro vai direto para a sua conta, de banco a banco. '
              'O Meu Dinheirinho nunca guarda nem movimenta valor.',
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.blueDark, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
