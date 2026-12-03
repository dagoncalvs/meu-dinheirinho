import 'package:get_it/get_it.dart';

import 'data/datasources/pix_remote_datasource.dart';
import 'data/repositories/pix_repository_impl.dart';
import 'domain/repositories/pix_repository.dart';
import 'domain/usecases/pix_usecases.dart';

void registerPixDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<PixRemoteDataSource>(
      () => PixRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<PixRepository>(() => PixRepositoryImpl(sl()))
    ..registerFactory(() => GetPixKey(sl()))
    ..registerFactory(() => SetPixKey(sl()))
    ..registerFactory(() => RemovePixKey(sl()));
}
