import 'package:get_it/get_it.dart';

import 'data/datasources/children_remote_datasource.dart';
import 'data/repositories/children_repository_impl.dart';
import 'domain/repositories/children_repository.dart';
import 'domain/usecases/children_usecases.dart';

void registerChildrenDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ChildrenRemoteDataSource>(
      () => ChildrenRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<ChildrenRepository>(
      () => ChildrenRepositoryImpl(sl()),
    )
    ..registerFactory(() => GetChildren(sl()))
    ..registerFactory(() => GetChild(sl()))
    ..registerFactory(() => CreateChild(sl()))
    ..registerFactory(() => UpdateChild(sl()))
    ..registerFactory(() => DeleteChild(sl()));
}
