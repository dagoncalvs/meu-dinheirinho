import '../../../../core/typedefs.dart';
import '../entities/quiz_question.dart';

abstract interface class QuizRepository {
  /// Loads the quiz board (default reward + questions) for a child.
  ResultFuture<QuizBoard> getQuiz(String childId);

  /// Enables/disables a question for the child's piggy-bank.
  ResultFuture<QuizQuestion> setEnabled({
    required String childId,
    required String questionId,
    required bool enabled,
  });

  /// Updates the default per-correct reward (centavos) for the child.
  ResultVoid setDefaultReward({
    required String childId,
    required int rewardCents,
  });

  /// Master switch: desligado, o cofrinho esconde o quiz (403 em
  /// `/device/quiz/*`) sem alterar as preferências por pergunta.
  ResultVoid setQuizEnabled({required String childId, required bool enabled});

  /// Teto diário de perguntas respondidas. `null` remove o limite.
  ResultVoid setDailyLimit({required String childId, required int? limit});

  /// Redação literal das perguntas (perfil TEA). Não muda quais perguntas a
  /// criança recebe, nem a resposta certa: muda só como elas são escritas.
  ResultVoid setTeaProfile({required String childId, required bool enabled});
}
