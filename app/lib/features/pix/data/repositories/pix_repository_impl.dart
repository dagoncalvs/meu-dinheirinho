import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/pix_key.dart';
import '../../domain/repositories/pix_repository.dart';
import '../datasources/pix_remote_datasource.dart';

class PixRepositoryImpl with RepositoryGuard implements PixRepository {
  PixRepositoryImpl(this._remote);

  final PixRemoteDataSource _remote;

  @override
  ResultFuture<PixKey> getKey() => guard(() async => await _remote.getKey());

  @override
  ResultFuture<PixKey> setKey({
    required PixKeyType type,
    required String key,
    required String city,
  }) =>
      guard(() async => await _remote.setKey(type: type, key: key, city: city));

  @override
  ResultVoid removeKey() => guardVoid(() => _remote.removeKey());
}
