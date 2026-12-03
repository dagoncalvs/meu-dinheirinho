import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/pix_key.dart';
import '../../domain/usecases/pix_usecases.dart';

class PixKeyNotifier extends AsyncNotifier<PixKey> {
  @override
  Future<PixKey> build() => _fetch();

  Future<PixKey> _fetch() async {
    final result = await sl<GetPixKey>()(null);
    return result.fold((f) => throw f, (key) => key);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  /// Devolve a mensagem de erro, ou null em caso de sucesso.
  Future<String?> save({
    required PixKeyType type,
    required String key,
    required String city,
  }) async {
    final result = await sl<SetPixKey>()(
      SetPixKeyParams(type: type, key: key, city: city),
    );
    return result.fold((f) => f.message, (saved) {
      state = AsyncData(saved);
      return null;
    });
  }

  Future<String?> remove() async {
    final result = await sl<RemovePixKey>()(null);
    return result.fold((f) => f.message, (_) {
      state = const AsyncData(PixKey.empty());
      return null;
    });
  }
}

final pixKeyProvider =
    AsyncNotifierProvider<PixKeyNotifier, PixKey>(PixKeyNotifier.new);
