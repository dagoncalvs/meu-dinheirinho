import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../providers/onboarding_controller.dart';

/// Moldura comum dos passos: contador, voltar, pular, título e rodapé fixo.
///
/// O rodapé fica fora da rolagem de propósito — o botão de continuar é a única
/// saída do passo, e um botão que some quando o teclado abre é a forma mais
/// fácil de deixar alguém preso numa tela.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    required this.step,
    required this.titulo,
    required this.subtitulo,
    required this.child,
    required this.rodape,
    this.onVoltar,
    this.onPular,
  });

  final OnboardingStep step;
  final String titulo;
  final String subtitulo;
  final Widget child;

  /// Botões do rodapé, já na ordem em que aparecem.
  final List<Widget> rodape;

  final VoidCallback? onVoltar;
  final VoidCallback? onPular;

  @override
  Widget build(BuildContext context) {
    final numero = step.numero;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Topo(numero: numero, onVoltar: onVoltar, onPular: onPular),
            Expanded(
              child: SingleChildScrollView(
                // 22 no topo e não 8: a barra de progresso fica logo acima e
                // o título colava nela.
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(titulo,
                        style: AppTypography.h1.copyWith(fontSize: 26)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(subtitulo,
                        style: AppTypography.bodySm
                            .copyWith(color: AppColors.ink500)),
                    const SizedBox(height: AppSpacing.xl),
                    child,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rodape.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm),
                    rodape[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Topo extends StatelessWidget {
  const _Topo({required this.numero, this.onVoltar, this.onPular});

  final int? numero;
  final VoidCallback? onVoltar;
  final VoidCallback? onPular;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Row(
              children: [
                // O espaço do botão de voltar é reservado mesmo quando ele não
                // existe, senão o contador pula de lugar entre um passo e outro.
                SizedBox(
                  width: 44,
                  child: onVoltar == null
                      ? null
                      : IconButton(
                          icon: const AppIcon(AppIcons.chevronLeft),
                          onPressed: onVoltar,
                        ),
                ),
                Expanded(
                  child: Center(
                    child: numero == null
                        ? const SizedBox.shrink()
                        : Text(
                            'Passo $numero de $totalDePassos',
                            style: AppTypography.caption
                                .copyWith(color: AppColors.ink500),
                          ),
                  ),
                ),
                SizedBox(
                  width: 72,
                  child: onPular == null
                      ? null
                      : Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: onPular,
                            child: Text('Pular',
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.ink500,
                                  fontWeight: AppTypography.extraBold,
                                )),
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (numero != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _Progresso(atual: numero!),
          ],
        ],
      ),
    );
  }
}

/// Quatro segmentos em vez de uma barra contínua: o fluxo tem passos discretos
/// e cada um deles ou está feito, ou não está.
class _Progresso extends StatelessWidget {
  const _Progresso({required this.atual});

  final int atual;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= totalDePassos; i++) ...[
          if (i > 1) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 5,
              decoration: BoxDecoration(
                color: i <= atual ? AppColors.blue : AppColors.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
