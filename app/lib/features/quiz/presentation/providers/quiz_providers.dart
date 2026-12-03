import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/usecases/quiz_usecases.dart';

class QuizNotifier extends FamilyAsyncNotifier<QuizBoard, String> {
  @override
  Future<QuizBoard> build(String arg) => _fetch(arg);

  Future<QuizBoard> _fetch(String childId) async {
    final result = await sl<GetQuiz>()(childId);
    return result.fold((f) => throw f, (board) => board);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(arg));
  }

  /// Optimistically toggles a question's enabled flag.
  Future<String?> toggle(String questionId, bool enabled) async {
    final result = await sl<SetQuestionEnabled>()(SetQuestionEnabledParams(
      childId: arg,
      questionId: questionId,
      enabled: enabled,
    ));
    return result.fold((f) => f.message, (_) {
      _fetch(arg).then((board) => state = AsyncData(board));
      return null;
    });
  }

  Future<String?> updateDefaultReward(int cents) async {
    final result = await sl<SetDefaultReward>()(
        SetDefaultRewardParams(childId: arg, rewardCents: cents));
    return result.fold((f) => f.message, (_) {
      refresh();
      return null;
    });
  }

  /// Define o teto diário de perguntas. `null` remove o limite.
  Future<String?> setDailyLimit(int? limit) async {
    final result =
        await sl<SetDailyLimit>()(SetDailyLimitParams(childId: arg, limit: limit));
    return result.fold((f) => f.message, (_) {
      refresh();
      return null;
    });
  }

  /// Liga/desliga a redação literal das perguntas (perfil TEA).
  Future<String?> setTeaProfile(bool enabled) async {
    final result = await sl<SetTeaProfile>()(
        SetTeaProfileParams(childId: arg, enabled: enabled));
    return result.fold((f) => f.message, (_) {
      // Recarrega porque o catálogo passa a devolver a OUTRA redação de cada
      // pergunta: sem isso o responsável continuaria revisando o texto que o
      // filho não vê mais.
      refresh();
      return null;
    });
  }

  /// Liga/desliga o quiz inteiro para a criança.
  Future<String?> setQuizEnabled(bool enabled) async {
    final result = await sl<SetQuizEnabled>()(
        SetQuizEnabledParams(childId: arg, enabled: enabled));
    return result.fold((f) => f.message, (_) {
      refresh();
      return null;
    });
  }
}

final quizProvider =
    AsyncNotifierProvider.family<QuizNotifier, QuizBoard, String>(
        QuizNotifier.new);

/// Age-band filter for the quiz list ("Todas" when null).
final quizAgeFilterProvider = StateProvider<String?>((ref) => null);
