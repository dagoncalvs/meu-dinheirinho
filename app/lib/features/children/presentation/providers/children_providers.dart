import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/children_repository.dart';
import '../../domain/usecases/children_usecases.dart';

/// Loads and holds the list of children for the dashboard.
class ChildrenListNotifier extends AsyncNotifier<List<Child>> {
  @override
  Future<List<Child>> build() => _fetch();

  Future<List<Child>> _fetch() async {
    final result = await sl<GetChildren>()();
    return result.fold((f) => throw f, (children) => children);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }

  /// Total balance across all children (centavos), 0 while loading/error.
  int get totalBalanceCents => (state.valueOrNull ?? const [])
      .fold(0, (sum, c) => sum + c.balanceCents);
}

final childrenListProvider =
    AsyncNotifierProvider<ChildrenListNotifier, List<Child>>(
        ChildrenListNotifier.new);

/// Detail for a single child, keyed by id.
class ChildDetailNotifier extends FamilyAsyncNotifier<Child, String> {
  @override
  Future<Child> build(String arg) => _fetch(arg);

  Future<Child> _fetch(String id) async {
    final result = await sl<GetChild>()(id);
    return result.fold((f) => throw f, (child) => child);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(arg));
  }
}

final childDetailProvider =
    AsyncNotifierProvider.family<ChildDetailNotifier, Child, String>(
        ChildDetailNotifier.new);

/// Exposes create/update/delete usecases for form screens.
final childrenRepositoryProvider =
    Provider<ChildrenRepository>((ref) => sl<ChildrenRepository>());
