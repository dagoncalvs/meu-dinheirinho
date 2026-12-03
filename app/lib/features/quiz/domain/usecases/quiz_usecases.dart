import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/quiz_question.dart';
import '../repositories/quiz_repository.dart';

class GetQuiz implements UseCase<QuizBoard, String> {
  const GetQuiz(this._repo);
  final QuizRepository _repo;

  @override
  ResultFuture<QuizBoard> call(String childId) => _repo.getQuiz(childId);
}

class SetQuestionEnabledParams {
  const SetQuestionEnabledParams({
    required this.childId,
    required this.questionId,
    required this.enabled,
  });
  final String childId;
  final String questionId;
  final bool enabled;
}

class SetQuestionEnabled
    implements UseCase<QuizQuestion, SetQuestionEnabledParams> {
  const SetQuestionEnabled(this._repo);
  final QuizRepository _repo;

  @override
  ResultFuture<QuizQuestion> call(SetQuestionEnabledParams params) =>
      _repo.setEnabled(
        childId: params.childId,
        questionId: params.questionId,
        enabled: params.enabled,
      );
}

class SetDefaultRewardParams {
  const SetDefaultRewardParams({
    required this.childId,
    required this.rewardCents,
  });
  final String childId;
  final int rewardCents;
}

class SetDefaultReward implements UseCase<void, SetDefaultRewardParams> {
  const SetDefaultReward(this._repo);
  final QuizRepository _repo;

  @override
  ResultVoid call(SetDefaultRewardParams params) => _repo.setDefaultReward(
        childId: params.childId,
        rewardCents: params.rewardCents,
      );
}

class SetQuizEnabledParams {
  const SetQuizEnabledParams({required this.childId, required this.enabled});
  final String childId;
  final bool enabled;
}

/// Liga/desliga o quiz inteiro para uma criança. É o que o cofrinho lê como
/// 403 em `/device/quiz/*` — sem isso, o dispositivo tem um comportamento que
/// ninguém consegue acionar.
class SetQuizEnabled implements UseCase<void, SetQuizEnabledParams> {
  const SetQuizEnabled(this._repo);
  final QuizRepository _repo;

  @override
  ResultVoid call(SetQuizEnabledParams params) =>
      _repo.setQuizEnabled(childId: params.childId, enabled: params.enabled);
}

class SetDailyLimitParams {
  const SetDailyLimitParams({required this.childId, required this.limit});
  final String childId;

  /// `null` remove o limite.
  final int? limit;
}

/// Define quantas perguntas a criança pode responder por dia. Esgotada a cota,
/// o cofrinho recebe 429 e exibe "volte amanhã" — distinto de quiz desligado.
class SetDailyLimit implements UseCase<void, SetDailyLimitParams> {
  const SetDailyLimit(this._repo);
  final QuizRepository _repo;

  @override
  ResultVoid call(SetDailyLimitParams params) =>
      _repo.setDailyLimit(childId: params.childId, limit: params.limit);
}

class SetTeaProfileParams {
  const SetTeaProfileParams({required this.childId, required this.enabled});
  final String childId;
  final bool enabled;
}

/// Liga a redação literal das perguntas para a criança.
///
/// NÃO é um catálogo separado nem um filtro: as perguntas, a faixa etária, a
/// habilidade do BCB e a alternativa correta são as mesmas. O que muda é a
/// escrita do enunciado — sem expressão idiomática, sem metáfora e com uma
/// ideia por frase. Reversível: desligar devolve o texto padrão sem perder
/// progresso, porque nos dois perfis a pergunta é a mesma linha do banco.
class SetTeaProfile implements UseCase<void, SetTeaProfileParams> {
  const SetTeaProfile(this._repo);
  final QuizRepository _repo;

  @override
  ResultVoid call(SetTeaProfileParams params) =>
      _repo.setTeaProfile(childId: params.childId, enabled: params.enabled);
}
