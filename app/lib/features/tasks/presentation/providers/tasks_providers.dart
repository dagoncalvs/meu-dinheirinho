import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../../domain/usecases/tasks_usecases.dart';

/// Tasks for a given child id.
class TasksNotifier extends FamilyAsyncNotifier<List<Task>, String> {
  @override
  Future<List<Task>> build(String arg) => _fetch(arg);

  Future<List<Task>> _fetch(String childId) async {
    final result = await sl<GetTasks>()(childId);
    return result.fold((f) => throw f, (tasks) => tasks);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(arg));
  }
}

final tasksProvider =
    AsyncNotifierProvider.family<TasksNotifier, List<Task>, String>(
        TasksNotifier.new);

final tasksRepositoryProvider =
    Provider<TasksRepository>((ref) => sl<TasksRepository>());
