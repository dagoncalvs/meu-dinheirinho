import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../providers/onboarding_controller.dart';
import '../steps/child_step.dart';
import '../steps/device_step.dart';
import '../steps/goal_step.dart';
import '../steps/pix_step.dart';

/// Onboarding do responsável: criança → meta → chave PIX → cofrinho.
///
/// Entra em cena logo depois de criar a conta, e pode ser reaberto pelo
/// estado vazio do início. NÃO é uma trava de rota: um `redirect` que
/// dependesse de "tem alguma criança?" precisaria de uma busca assíncrona
/// dentro de um guard síncrono, e prenderia no fluxo quem apagasse a última
/// criança no meio da sessão.
///
/// Cada passo grava na hora, pelos repositórios que já existem. Sair no meio
/// nunca desfaz o que já foi feito.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  @override
  void initState() {
    super.initState();
    // O controller vive enquanto o app vive; reabrir o onboarding tem que
    // começar do começo, não no meio de uma execução anterior.
    Future.microtask(
        () => ref.read(onboardingControllerProvider.notifier).reiniciar());
  }

  void _sair() {
    // Antes do go(): com a bandeira de pé o redirect devolveria para cá.
    ref.read(precisaOnboardingProvider.notifier).state = false;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    // Sem o id da criança não há como criar meta nem parear. Se o passo pedir
    // isso e o id faltar (só aconteceria por um caminho que ainda não existe),
    // volta para o passo que o produz em vez de estourar num `!`.
    final childId = estado.childId;
    final childName = estado.childName ?? 'a criança';

    return PopScope(
      // O gesto de voltar do sistema fecharia o fluxo de uma vez; aqui ele
      // anda um passo para trás, como o chevron.
      canPop: estado.step == OnboardingStep.boasVindas,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.voltar();
      },
      child: switch (estado.step) {
        OnboardingStep.boasVindas => _BoasVindas(
            nome: ref.watch(authControllerProvider).user?.name,
            onComecar: controller.avancar,
            onDepois: _sair,
          ),
        OnboardingStep.crianca => OnboardingChildStep(onVoltar: controller.voltar),
        OnboardingStep.meta => childId == null
            ? _SemCrianca(onVoltar: controller.voltar)
            : OnboardingGoalStep(
                childId: childId,
                childName: childName,
                onVoltar: controller.voltar,
                onPular: controller.avancar,
              ),
        OnboardingStep.pix => OnboardingPixStep(
            onVoltar: controller.voltar,
            onPular: controller.avancar,
          ),
        OnboardingStep.dispositivo => childId == null
            ? _SemCrianca(onVoltar: controller.voltar)
            : OnboardingDeviceStep(
                childId: childId,
                childName: childName,
                onVoltar: controller.voltar,
                onPular: controller.avancar,
              ),
        OnboardingStep.pronto => _Pronto(estado: estado, onConcluir: _sair),
      },
    );
  }
}

class _BoasVindas extends StatelessWidget {
  const _BoasVindas({
    required this.nome,
    required this.onComecar,
    required this.onDepois,
  });

  final String? nome;
  final VoidCallback onComecar;
  final VoidCallback onDepois;

  /// Só o primeiro nome: "Olá, Dã Petronilho Gonçalves" não cabe e não soa
  /// como alguém falando com você.
  String get _saudacao {
    final n = nome?.trim();
    if (n == null || n.isEmpty) return 'Conta criada!';
    return 'Conta criada, ${n.split(' ').first}!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: const BoxDecoration(
                    color: AppColors.tealTint,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon(AppIcons.piggy,
                      size: 46, color: AppColors.teal),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(_saudacao,
                  textAlign: TextAlign.center,
                  style: AppTypography.h1.copyWith(fontSize: 27)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Faltam quatro passos rápidos para a criança começar a poupar.',
                textAlign: TextAlign.center,
                style:
                    AppTypography.bodySm.copyWith(color: AppColors.ink500),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const _Item(
                icone: AppIcons.userPlus,
                titulo: 'A primeira criança',
                apoio: 'Nome, idade e a cor que ela vai ver no cofrinho.',
              ),
              const _Item(
                icone: AppIcons.navMetas,
                titulo: 'A primeira meta',
                apoio: 'O que ela quer conquistar. É o que dá sentido ao saldo.',
              ),
              const _Item(
                icone: AppIcons.qrCode,
                titulo: 'Sua chave PIX',
                apoio: 'Para avós e padrinhos presentearem pelo cofrinho.',
              ),
              const _Item(
                icone: AppIcons.piggy,
                titulo: 'O cofrinho',
                apoio: 'Conectado pelo código que aparece na telinha.',
              ),
              const Spacer(),
              AppButton(label: 'Começar', onPressed: onComecar),
              const SizedBox(height: AppSpacing.sm),
              AppButton.text(
                label: 'Fazer isso depois',
                onPressed: onDepois,
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.icone, required this.titulo, required this.apoio});

  final String icone;
  final String titulo;
  final String apoio;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blueTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: AppIcon(icone, size: 20, color: AppColors.blue),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo,
                    style: AppTypography.h3.copyWith(fontSize: 15)),
                const SizedBox(height: 2),
                Text(apoio,
                    style: AppTypography.bodySm.copyWith(
                        color: AppColors.ink500, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pronto extends StatelessWidget {
  const _Pronto({required this.estado, required this.onConcluir});

  final OnboardingState estado;
  final VoidCallback onConcluir;

  @override
  Widget build(BuildContext context) {
    final nome = estado.childName ?? 'a criança';
    // O que ficou de fora é dito com a mesma clareza do que foi feito: assim
    // ninguém sai daqui achando que configurou algo que não configurou.
    final pendencias = [
      if (!estado.goalCreated) 'criar a primeira meta',
      if (!estado.pixSaved) 'cadastrar a chave PIX',
      if (!estado.deviceLinked) 'conectar o cofrinho',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: AppColors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      size: 50, color: Colors.white),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Tudo pronto para $nome',
                  textAlign: TextAlign.center,
                  style: AppTypography.h1.copyWith(fontSize: 26)),
              const SizedBox(height: AppSpacing.lg),
              _Feito(texto: '$nome foi adicionada', feito: true),
              _Feito(texto: 'Primeira meta criada', feito: estado.goalCreated),
              _Feito(texto: 'Chave PIX cadastrada', feito: estado.pixSaved),
              _Feito(texto: 'Cofrinho conectado', feito: estado.deviceLinked),
              if (pendencias.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Você pode ${_lista(pendencias)} quando quiser, pelo menu.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySm
                      .copyWith(color: AppColors.ink500, fontSize: 13),
                ),
              ],
              const Spacer(),
              AppButton(label: 'Ir para o início', onPressed: onConcluir),
            ],
          ),
        ),
      ),
    );
  }

  static String _lista(List<String> itens) {
    if (itens.length == 1) return itens.first;
    return '${itens.sublist(0, itens.length - 1).join(', ')} e ${itens.last}';
  }
}

class _Feito extends StatelessWidget {
  const _Feito({required this.texto, required this.feito});

  final String texto;
  final bool feito;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          AppIcon(
            feito ? AppIcons.check : AppIcons.clock,
            size: 18,
            color: feito ? AppColors.green : AppColors.ink400,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              texto,
              style: AppTypography.bodySm.copyWith(
                color: feito ? AppColors.ink900 : AppColors.ink400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rede de segurança: um passo que depende da criança sem ter o id dela.
class _SemCrianca extends StatelessWidget {
  const _SemCrianca({required this.onVoltar});

  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Cadastre a criança primeiro',
                    textAlign: TextAlign.center,
                    style: AppTypography.h3),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: 'Voltar', onPressed: onVoltar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
