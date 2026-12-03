import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/device.dart';
import '../repositories/devices_repository.dart';

class GetDevices implements UseCaseNoParams<List<Device>> {
  const GetDevices(this._repo);
  final DevicesRepository _repo;

  @override
  ResultFuture<List<Device>> call() => _repo.getDevices();
}

class ClaimPairingParams {
  const ClaimPairingParams({required this.childId, required this.code});
  final String childId;
  final String code;
}

class ClaimPairing implements UseCase<PairingClaim, ClaimPairingParams> {
  const ClaimPairing(this._repo);
  final DevicesRepository _repo;

  @override
  ResultFuture<PairingClaim> call(ClaimPairingParams params) =>
      _repo.claimPairing(params.childId, params.code);
}

class ConfigureDeviceParams {
  const ConfigureDeviceParams({required this.id, required this.config});
  final String id;
  final DeviceConfig config;
}

class ConfigureDevice implements UseCase<Device, ConfigureDeviceParams> {
  const ConfigureDevice(this._repo);
  final DevicesRepository _repo;

  @override
  ResultFuture<Device> call(ConfigureDeviceParams params) =>
      _repo.configureDevice(params.id, params.config);
}

class UnpairDevice implements UseCase<void, String> {
  const UnpairDevice(this._repo);
  final DevicesRepository _repo;

  @override
  ResultVoid call(String id) => _repo.unpairDevice(id);
}
