/// A financial-education quiz question that can be enabled for a child's
/// piggy-bank, with a per-question reward in centavos.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.text,
    required this.ageGroup,
    required this.enabled,
    required this.rewardCents,
    this.category,
    this.explanation,
  });

  final String id;
  final String text;

  /// Topic tag, e.g. "Poupança".
  /// O catálogo do backend NÃO tem taxonomia de categoria — o schema não tem
  /// o campo. Fica nulo até alguém definir a taxonomia; inventar um rótulo
  /// aqui era informação falsa na tela.
  final String? category;

  /// Age band label, e.g. "8–10 anos".
  final String ageGroup;

  final bool enabled;
  final int rewardCents;

  /// Texto pedagógico que o COFRINHO mostra à criança depois de responder —
  /// no acerto e no erro. O responsável precisa ver o que o filho lê.
  final String? explanation;

  QuizQuestion copyWith({bool? enabled, int? rewardCents}) => QuizQuestion(
        id: id,
        text: text,
        category: category,
        ageGroup: ageGroup,
        enabled: enabled ?? this.enabled,
        rewardCents: rewardCents ?? this.rewardCents,
      );
}

/// The quiz board for a child: the default per-correct reward + the questions.
class QuizBoard {
  const QuizBoard({
    required this.enabled,
    required this.defaultRewardCents,
    required this.questions,
    this.dailyLimit,
    this.answeredToday = 0,
    this.teaProfile = false,
  });

  /// Master switch for the child (`quizHabilitado`). When off, the piggy bank
  /// gets 403 on `/device/quiz/*` and hides the feature — per-question flags
  /// stay as they are, but none of them reaches the child.
  final bool enabled;

  final int defaultRewardCents;
  final List<QuizQuestion> questions;

  /// Teto de perguntas respondidas por dia. `null` = sem limite.
  /// Conta tentativas, certas e erradas: a cota é de uso, não de ganho.
  final int? dailyLimit;

  /// Quantas a criança já respondeu hoje — serve para o responsável ver o
  /// consumo antes de decidir o teto.
  final int answeredToday;

  /// Redação literal das perguntas (perfil TEA). Ligado, o enunciado que o
  /// cofrinho mostra — e o que aparece nesta lista — vem sem linguagem
  /// figurada. O conjunto de perguntas e a resposta certa não mudam.
  final bool teaProfile;
}
