import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/pix_key.dart';
import '../repositories/pix_repository.dart';

class GetPixKey implements UseCase<PixKey, void> {
  const GetPixKey(this._repo);
  final PixRepository _repo;

  @override
  ResultFuture<PixKey> call(void _) => _repo.getKey();
}

class SetPixKeyParams {
  const SetPixKeyParams({
    required this.type,
    required this.key,
    required this.city,
  });

  final PixKeyType type;
  final String key;
  final String city;
}

class SetPixKey implements UseCase<PixKey, SetPixKeyParams> {
  const SetPixKey(this._repo);
  final PixRepository _repo;

  @override
  ResultFuture<PixKey> call(SetPixKeyParams params) =>
      _repo.setKey(type: params.type, key: params.key, city: params.city);
}

class RemovePixKey implements UseCase<void, void> {
  const RemovePixKey(this._repo);
  final PixRepository _repo;

  @override
  ResultVoid call(void _) => _repo.removeKey();
}
