import '../../../../core/typedefs.dart';
import '../entities/device.dart';

class DeviceConfig {
  const DeviceConfig({
    required this.name,
    required this.volumePercent,
    required this.brightnessPercent,
  });

  final String name;
  final int volumePercent;
  final int brightnessPercent;
}

abstract interface class DevicesRepository {
  ResultFuture<List<Device>> getDevices();

  /// Claims the 6-digit code shown on the piggy-bank's screen for [childId].
  /// The device itself picks up its token right after, on its own poll.
  ResultFuture<PairingClaim> claimPairing(String childId, String code);

  ResultFuture<Device> configureDevice(String id, DeviceConfig config);

  /// Unpairs (revokes) the device. The child's balance is preserved.
  ResultVoid unpairDevice(String id);
}
