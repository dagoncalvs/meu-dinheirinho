import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../models/device_model.dart';

abstract interface class DevicesRemoteDataSource {
  /// ✓ `GET /dispositivos`.
  Future<List<DeviceModel>> getDevices();

  /// ✓ `POST /criancas/{id}/pareamentos` — body `{ codigo }` →
  /// `{ vinculado, criancaId, nomeCrianca }`.
  ///
  /// 404 = código inexistente, vencido ou já usado (o backend não distingue
  /// de propósito: distinguir ajudaria quem está adivinhando). 409 = o código
  /// já foi reivindicado por outra criança.
  Future<PairingClaimModel> claimPairing(String childId, String codigo);

  /// ✓ `PUT /dispositivos/{id}`.
  Future<DeviceModel> configureDevice(String id, DataMap body);

  /// ✓ `DELETE /dispositivos/{id}`.
  Future<void> unpairDevice(String id);
}

class DevicesRemoteDataSourceImpl implements DevicesRemoteDataSource {
  DevicesRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<DeviceModel>> getDevices() async {
    final data = await _client.get(ApiEndpoints.devices);
    return JsonParse.list(data).map(DeviceModel.fromJson).toList();
  }

  @override
  Future<PairingClaimModel> claimPairing(String childId, String codigo) async {
    final data = await _client.post(
      ApiEndpoints.childPairings(childId),
      body: {'codigo': codigo},
    );
    if (data is! DataMap) throw const ParsingException();
    final inner = data['data'];
    return PairingClaimModel.fromJson(inner is DataMap ? inner : data);
  }

  @override
  Future<DeviceModel> configureDevice(String id, DataMap body) async {
    final data = await _client.put(ApiEndpoints.device(id), body: body);
    if (data is! DataMap) throw const ParsingException();
    final inner = data['data'];
    return DeviceModel.fromJson(inner is DataMap ? inner : data);
  }

  @override
  Future<void> unpairDevice(String id) =>
      _client.delete(ApiEndpoints.device(id));
}
