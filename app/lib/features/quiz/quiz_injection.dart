import 'package:get_it/get_it.dart';

import 'data/datasources/quiz_remote_datasource.dart';
import 'data/repositories/quiz_repository_impl.dart';
import 'domain/repositories/quiz_repository.dart';
import 'domain/usecases/quiz_usecases.dart';

void registerQuizDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<QuizRemoteDataSource>(
      () => QuizRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<QuizRepository>(
      () => QuizRepositoryImpl(sl()),
    )
    ..registerFactory(() => GetQuiz(sl()))
    ..registerFactory(() => SetQuestionEnabled(sl()))
    ..registerFactory(() => SetDefaultReward(sl()))
    ..registerFactory(() => SetQuizEnabled(sl()))
    ..registerFactory(() => SetDailyLimit(sl()))
    ..registerFactory(() => SetTeaProfile(sl()));
}
