import 'package:get_it/get_it.dart';

import 'data/datasources/goals_remote_datasource.dart';
import 'data/repositories/goals_repository_impl.dart';
import 'domain/repositories/goals_repository.dart';
import 'domain/usecases/goals_usecases.dart';

void registerGoalsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<GoalsRemoteDataSource>(
      () => GoalsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<GoalsRepository>(
      () => GoalsRepositoryImpl(sl()),
    )
    ..registerFactory(() => GetGoals(sl()))
    ..registerFactory(() => CreateGoal(sl()))
    ..registerFactory(() => UpdateGoal(sl()))
    ..registerFactory(() => DeleteGoal(sl()))
    ..registerFactory(() => RedeemGoal(sl()));
}
