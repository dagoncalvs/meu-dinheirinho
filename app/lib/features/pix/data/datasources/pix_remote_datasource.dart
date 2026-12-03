import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../../domain/entities/pix_key.dart';
import '../models/pix_key_model.dart';

abstract interface class PixRemoteDataSource {
  /// ✓ `GET /auth/pix`
  Future<PixKeyModel> getKey();

  /// ✓ `PUT /auth/pix`
  Future<PixKeyModel> setKey({
    required PixKeyType type,
    required String key,
    required String city,
  });

  /// ✓ `DELETE /auth/pix`
  Future<void> removeKey();
}

class PixRemoteDataSourceImpl implements PixRemoteDataSource {
  const PixRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<PixKeyModel> getKey() async {
    final data = await _client.get(ApiEndpoints.pixKey);
    if (data is! DataMap) throw const ParsingException();
    return PixKeyModel.fromJson(data);
  }

  @override
  Future<PixKeyModel> setKey({
    required PixKeyType type,
    required String key,
    required String city,
  }) async {
    final data = await _client.put(
      ApiEndpoints.pixKey,
      body: PixKeyModel.toJson(type: type, key: key, city: city),
    );
    if (data is! DataMap) throw const ParsingException();
    return PixKeyModel.fromJson(data);
  }

  @override
  Future<void> removeKey() => _client.delete(ApiEndpoints.pixKey);
}
