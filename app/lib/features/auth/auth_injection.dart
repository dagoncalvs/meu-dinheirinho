import 'package:get_it/get_it.dart';

import 'data/datasources/auth_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecases.dart';

/// Registers the auth feature's data/domain dependencies in [sl].
void registerAuthDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()),
    )
    ..registerFactory(() => Login(sl()))
    ..registerFactory(() => Register(sl()))
    ..registerFactory(() => ForgotPassword(sl()))
    ..registerFactory(() => ChangePassword(sl()))
    ..registerFactory(() => GetCurrentUser(sl()))
    ..registerFactory(() => Logout(sl()));
}
