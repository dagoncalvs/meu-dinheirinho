import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/devices_repository.dart';
import '../datasources/devices_remote_datasource.dart';

class DevicesRepositoryImpl with RepositoryGuard implements DevicesRepository {
  DevicesRepositoryImpl(this._remote);

  final DevicesRemoteDataSource _remote;

  @override
  ResultFuture<List<Device>> getDevices() =>
      guard(() async => (await _remote.getDevices()).cast<Device>());

  @override
  ResultFuture<PairingClaim> claimPairing(String childId, String code) =>
      // Só os dígitos: o campo mostra "842 917" com espaço pra facilitar a
      // leitura, e o usuário pode colar com hífen ou ponto.
      guard(() async =>
          _remote.claimPairing(childId, code.replaceAll(RegExp(r'\D'), '')));

  @override
  ResultFuture<Device> configureDevice(String id, DeviceConfig config) =>
      guard(() async => _remote.configureDevice(id, {
            'apelido': config.name,
            'volume': config.volumePercent,
            'brilho': config.brightnessPercent,
          }));

  @override
  ResultVoid unpairDevice(String id) =>
      guardVoid(() => _remote.unpairDevice(id));
}
