import 'package:fpdart/fpdart.dart' hide Task;

import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_remote_datasource.dart';
import '../models/task_model.dart';

class TasksRepositoryImpl with RepositoryGuard implements TasksRepository {
  TasksRepositoryImpl(this._remote);

  final TasksRemoteDataSource _remote;

  @override
  ResultFuture<List<Task>> getTasks({String? childId}) {
    if (childId == null) return Future.value(const Right(<Task>[]));
    return guard(() async => (await _remote.getTasks(childId)).cast<Task>());
  }

  @override
  ResultFuture<Task> createTask(TaskDraft draft) => guard(
        () async => _remote.createTask(draft.childId, _body(draft)),
      );

  @override
  ResultFuture<Task> updateTask(String id, TaskDraft draft) =>
      guard(() async => _remote.updateTask(id, _body(draft)));

  @override
  ResultVoid deleteTask(String id) => guardVoid(() => _remote.deleteTask(id));

  /// "Aprovar e creditar" maps to the backend's PATCH .../concluir, which
  /// completes the task and creates the reward transaction in one call.
  @override
  ResultFuture<Task> approveTask(String id) =>
      guard(() async => await _remote.completeTask(id));

  /// "Não fez" maps to PATCH .../reabrir, which only undoes the child's own
  /// report. The backend refuses once the reward exists, because the ledger
  /// entry is immutable.
  @override
  ResultFuture<Task> rejectTask(String id) =>
      guard(() async => await _remote.reopenTask(id));

  DataMap _body(TaskDraft d) => TaskModel.draftToJson(
        description: d.description,
        rewardCents: d.rewardCents,
      );
}
