import '../../../../core/typedefs.dart';
import '../entities/pix_key.dart';

abstract interface class PixRepository {
  ResultFuture<PixKey> getKey();

  ResultFuture<PixKey> setKey({
    required PixKeyType type,
    required String key,
    required String city,
  });

  ResultVoid removeKey();
}
