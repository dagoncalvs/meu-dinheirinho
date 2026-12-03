import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Os momentos do onboarding. `boasVindas` e `pronto` não são passos
/// numerados: o contador mostra só os quatro que pedem alguma coisa.
enum OnboardingStep { boasVindas, crianca, meta, pix, dispositivo, pronto }

extension OnboardingStepX on OnboardingStep {
  /// Posição no contador (1..4), ou null para as telas de abertura e remate.
  int? get numero => switch (this) {
        OnboardingStep.crianca => 1,
        OnboardingStep.meta => 2,
        OnboardingStep.pix => 3,
        OnboardingStep.dispositivo => 4,
        _ => null,
      };

  /// A criança é obrigatória: nada no produto funciona sem ela, e é o id dela
  /// que a meta e o pareamento usam. As outras três são tudo coisa que dá para
  /// fazer depois, por telas que já existem — e exigir uma chave PIX para
  /// terminar o cadastro seria hostil.
  bool get podePular => this != OnboardingStep.crianca;
}

const totalDePassos = 4;

class OnboardingState {
  const OnboardingState({
    this.step = OnboardingStep.boasVindas,
    this.childId,
    this.childName,
    this.goalCreated = false,
    this.pixSaved = false,
    this.deviceLinked = false,
  });

  final OnboardingStep step;

  /// Preenchidos assim que a criança é criada de verdade no back-end — o
  /// passo da meta e o do cofrinho dependem deste id.
  final String? childId;
  final String? childName;

  final bool goalCreated;
  final bool pixSaved;
  final bool deviceLinked;

  OnboardingState copyWith({
    OnboardingStep? step,
    String? childId,
    String? childName,
    bool? goalCreated,
    bool? pixSaved,
    bool? deviceLinked,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      childId: childId ?? this.childId,
      childName: childName ?? this.childName,
      goalCreated: goalCreated ?? this.goalCreated,
      pixSaved: pixSaved ?? this.pixSaved,
      deviceLinked: deviceLinked ?? this.deviceLinked,
    );
  }
}

/// Só a navegação e o que já foi feito. Nenhum passo guarda dado aqui para
/// salvar depois: cada um grava no back-end na hora, pelos repositórios que já
/// existem. Quem desistir no meio perde os passos seguintes, nunca os
/// anteriores.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  static const _ordem = OnboardingStep.values;

  void avancar() {
    final i = _ordem.indexOf(state.step);
    if (i < _ordem.length - 1) state = state.copyWith(step: _ordem[i + 1]);
  }

  void voltar() {
    final i = _ordem.indexOf(state.step);
    if (i > 0) state = state.copyWith(step: _ordem[i - 1]);
  }

  void criancaCriada(String id, String nome) {
    state = state.copyWith(childId: id, childName: nome);
    avancar();
  }

  void metaCriada() {
    state = state.copyWith(goalCreated: true);
    avancar();
  }

  void pixSalvo() {
    state = state.copyWith(pixSaved: true);
    avancar();
  }

  void dispositivoVinculado() {
    state = state.copyWith(deviceLinked: true);
    avancar();
  }

  /// Volta ao início do fluxo. Chamado ao entrar na tela, para que reabrir o
  /// onboarding não caia no meio de uma execução anterior.
  void reiniciar() => state = const OnboardingState();
}

/// Ligado pela tela de criar conta, lido pelo `redirect` do go_router.
///
/// Sem ele haveria uma corrida: `register()` muda o estado de autenticação, o
/// redirect dispara com a rota ainda em `/register` e manda para `/home` —
/// e só então um `context.go('/onboarding')` conseguiria rodar, piscando o
/// dashboard no caminho. Vive só em memória: app fechado, bandeira limpa.
final precisaOnboardingProvider = StateProvider<bool>((ref) => false);

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
        OnboardingController.new);
