import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/quiz_repository.dart';
import '../datasources/quiz_remote_datasource.dart';

class QuizRepositoryImpl with RepositoryGuard implements QuizRepository {
  QuizRepositoryImpl(this._remote);

  final QuizRemoteDataSource _remote;

  @override
  ResultFuture<QuizBoard> getQuiz(String childId) =>
      guard(() async => await _remote.getQuiz(childId));

  @override
  ResultFuture<QuizQuestion> setEnabled({
    required String childId,
    required String questionId,
    required bool enabled,
  }) =>
      guard(() async => await _remote.setEnabled(questionId, childId, enabled));

  @override
  ResultVoid setDefaultReward({
    required String childId,
    required int rewardCents,
  }) =>
      guardVoid(() => _remote.setDefaultReward(childId, rewardCents));

  @override
  ResultVoid setQuizEnabled({required String childId, required bool enabled}) =>
      guardVoid(() => _remote.setQuizEnabled(childId, enabled));

  @override
  ResultVoid setDailyLimit({required String childId, required int? limit}) =>
      guardVoid(() => _remote.setDailyLimit(childId, limit));

  @override
  ResultVoid setTeaProfile({required String childId, required bool enabled}) =>
      guardVoid(() => _remote.setTeaProfile(childId, enabled));
}
