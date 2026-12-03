import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/device.dart';
import '../../domain/repositories/devices_repository.dart';
import '../../domain/usecases/devices_usecases.dart';

class DevicesNotifier extends AsyncNotifier<List<Device>> {
  @override
  Future<List<Device>> build() => _fetch();

  Future<List<Device>> _fetch() async {
    final result = await sl<GetDevices>()();
    return result.fold((f) => throw f, (devices) => devices);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

final devicesProvider =
    AsyncNotifierProvider<DevicesNotifier, List<Device>>(DevicesNotifier.new);

final devicesRepositoryProvider =
    Provider<DevicesRepository>((ref) => sl<DevicesRepository>());
