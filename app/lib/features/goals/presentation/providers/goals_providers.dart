import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goals_repository.dart';
import '../../domain/usecases/goals_usecases.dart';

class GoalsNotifier extends FamilyAsyncNotifier<List<Goal>, String> {
  @override
  Future<List<Goal>> build(String arg) => _fetch(arg);

  Future<List<Goal>> _fetch(String childId) async {
    final result = await sl<GetGoals>()(childId);
    return result.fold((f) => throw f, (goals) => goals);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(arg));
  }
}

final goalsProvider =
    AsyncNotifierProvider.family<GoalsNotifier, List<Goal>, String>(
        GoalsNotifier.new);

final goalsRepositoryProvider =
    Provider<GoalsRepository>((ref) => sl<GoalsRepository>());
