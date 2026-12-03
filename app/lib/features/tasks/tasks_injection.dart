import 'package:get_it/get_it.dart';

import 'data/datasources/tasks_remote_datasource.dart';
import 'data/repositories/tasks_repository_impl.dart';
import 'domain/repositories/tasks_repository.dart';
import 'domain/usecases/tasks_usecases.dart';

void registerTasksDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<TasksRemoteDataSource>(
      () => TasksRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<TasksRepository>(
      () => TasksRepositoryImpl(sl()),
    )
    ..registerFactory(() => GetTasks(sl()))
    ..registerFactory(() => CreateTask(sl()))
    ..registerFactory(() => UpdateTask(sl()))
    ..registerFactory(() => DeleteTask(sl()))
    ..registerFactory(() => ApproveTask(sl()));
}
