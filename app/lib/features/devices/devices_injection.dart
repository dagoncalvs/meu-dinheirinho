import 'package:get_it/get_it.dart';

import 'data/datasources/devices_remote_datasource.dart';
import 'data/repositories/devices_repository_impl.dart';
import 'domain/repositories/devices_repository.dart';
import 'domain/usecases/devices_usecases.dart';

void registerDevicesDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<DevicesRemoteDataSource>(
      () => DevicesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<DevicesRepository>(
      () => DevicesRepositoryImpl(sl()),
    )
    ..registerFactory(() => GetDevices(sl()))
    ..registerFactory(() => ClaimPairing(sl()))
    ..registerFactory(() => ConfigureDevice(sl()))
    ..registerFactory(() => UnpairDevice(sl()));
}
