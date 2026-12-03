import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/quiz_question.dart';

class QuizQuestionModel extends QuizQuestion {
  const QuizQuestionModel({
    required super.id,
    required super.text,
    required super.ageGroup,
    required super.enabled,
    required super.rewardCents,
    super.category,
    super.explanation,
  });

  factory QuizQuestionModel.fromJson(DataMap json, {int defaultRewardCents = 0}) {
    return QuizQuestionModel(
      id: JsonParse.str(json, ['id', '_id']),
      text: JsonParse.str(json, ['enunciado', 'text', 'pergunta', 'question']),
      // Sem taxonomia no backend: nulo em vez de um rótulo inventado.
      category: JsonParse.strOrNull(json, ['categoria', 'category', 'tema']),
      explanation: JsonParse.strOrNull(json, ['explicacao', 'explanation']),
      ageGroup: _ageGroup(json),
      enabled: JsonParse.boolean(json, ['habilitada', 'enabled', 'ativa']),
      rewardCents: JsonParse.cents(
          json, ['recompensaCentavos', 'rewardCents', 'recompensa'],
          fallback: defaultRewardCents),
    );
  }

  /// Builds an age-band label from `faixaEtariaMin`/`faixaEtariaMax`
  /// (e.g. "6–7 anos"), falling back to a single `faixaEtaria`/"Todas".
  static String _ageGroup(DataMap json) {
    final min = JsonParse.intOrNull(json, ['faixaEtariaMin']);
    final max = JsonParse.intOrNull(json, ['faixaEtariaMax']);
    if (min != null && max != null) {
      return min == max ? '$min anos' : '$min–$max anos';
    }
    if (min != null) return '$min+ anos';
    return JsonParse.str(json, ['faixaEtaria', 'ageGroup', 'idade'],
        fallback: 'Todas');
  }
}

class QuizBoardModel extends QuizBoard {
  const QuizBoardModel({
    required super.enabled,
    required super.defaultRewardCents,
    required super.questions,
    super.dailyLimit,
    super.answeredToday,
    super.teaProfile,
  });

  factory QuizBoardModel.fromJson(dynamic data) {
    // Accept either a bare list of questions, or an object carrying the
    // default reward + questions.
    if (data is List) {
      return QuizBoardModel(
        enabled: true,
        defaultRewardCents: 0,
        questions: data
            .whereType<DataMap>()
            .map((q) => QuizQuestionModel.fromJson(q))
            .toList(),
      );
    }
    final map = data is DataMap ? data : <String, dynamic>{};
    final defaultReward = JsonParse.cents(
        map, ['defaultRewardCents', 'recompensaPadraoCentavos', 'recompensaPadrao']);
    final questions = JsonParse.list(
            JsonParse.pick(map, ['questions', 'perguntas', 'data', 'items']) ?? map)
        .map((q) =>
            QuizQuestionModel.fromJson(q, defaultRewardCents: defaultReward))
        .toList();
    return QuizBoardModel(
      // Ausente (resposta em formato antigo) = ligado, que é o default do banco.
      enabled: JsonParse.boolean(map, ['quizHabilitado', 'habilitado', 'enabled'],
          fallback: true),
      defaultRewardCents: defaultReward,
      questions: questions,
      dailyLimit: JsonParse.intOrNull(map, ['limiteQuizDiario', 'dailyLimit']),
      answeredToday:
          JsonParse.intOrNull(map, ['respondidasHoje', 'answeredToday']) ?? 0,
      // Ausente (API anterior a este recurso) = desligado, que é o default
      // da coluna no banco.
      teaProfile: JsonParse.boolean(map, ['perfilTea', 'teaProfile'],
          fallback: false),
    );
  }
}
