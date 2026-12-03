import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../models/quiz_models.dart';

/// Quiz management for the responsible is entirely pending on the backend
/// (today only the ESP32 `/device/quiz/*` endpoints exist). These call the
/// proposed responsible-side endpoints — see MISSING_ENDPOINTS.md.
abstract interface class QuizRemoteDataSource {
  /// ✓ `GET /criancas/{id}/quiz`.
  Future<QuizBoardModel> getQuiz(String childId);

  /// ✓ `PATCH /quiz/perguntas/{id}` — body `{ habilitada }`.
  Future<QuizQuestionModel> setEnabled(
      String questionId, String childId, bool enabled);

  /// ✓ `PUT /criancas/{id}/quiz/recompensa-padrao`.
  Future<void> setDefaultReward(String childId, int rewardCents);

  /// ✓ `PUT /criancas/{id}/quiz/status` — interruptor geral do quiz.
  Future<void> setQuizEnabled(String childId, bool enabled);

  /// ✓ `PUT /criancas/{id}/quiz/limite-diario` — `null` remove o limite.
  Future<void> setDailyLimit(String childId, int? limit);

  /// ✓ `PUT /criancas/{id}/quiz/perfil-tea` — redação literal das perguntas.
  Future<void> setTeaProfile(String childId, bool enabled);
}

class QuizRemoteDataSourceImpl implements QuizRemoteDataSource {
  QuizRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<QuizBoardModel> getQuiz(String childId) async {
    final data = await _client.get(ApiEndpoints.childQuiz(childId));
    return QuizBoardModel.fromJson(data);
  }

  @override
  Future<QuizQuestionModel> setEnabled(
      String questionId, String childId, bool enabled) async {
    final data = await _client.patch(
      ApiEndpoints.quizQuestion(questionId),
      // `criancaId` tem que ir como NÚMERO: o zod do backend usa
      // z.number().int().positive() e rejeita a string do id do app.
      body: {'habilitada': enabled, 'criancaId': int.parse(childId)},
    );
    if (data is! DataMap) throw const ParsingException();
    final inner = data['data'];
    return QuizQuestionModel.fromJson(inner is DataMap ? inner : data);
  }

  @override
  Future<void> setDefaultReward(String childId, int rewardCents) =>
      _client.put(
        ApiEndpoints.childQuizDefaultReward(childId),
        body: {'recompensaPadraoCentavos': rewardCents},
      );

  @override
  Future<void> setQuizEnabled(String childId, bool enabled) => _client.put(
        ApiEndpoints.childQuizStatus(childId),
        body: {'habilitado': enabled},
      );

  @override
  Future<void> setDailyLimit(String childId, int? limit) => _client.put(
        ApiEndpoints.childQuizDailyLimit(childId),
        body: {'limiteDiario': limit},
      );

  @override
  Future<void> setTeaProfile(String childId, bool enabled) => _client.put(
        ApiEndpoints.childQuizTeaProfile(childId),
        body: {'perfilTea': enabled},
      );
}
