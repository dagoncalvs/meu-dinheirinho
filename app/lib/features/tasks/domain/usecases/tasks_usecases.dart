import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/task.dart';
import '../repositories/tasks_repository.dart';

class GetTasks implements UseCase<List<Task>, String?> {
  const GetTasks(this._repo);
  final TasksRepository _repo;

  @override
  ResultFuture<List<Task>> call(String? childId) =>
      _repo.getTasks(childId: childId);
}

class CreateTask implements UseCase<Task, TaskDraft> {
  const CreateTask(this._repo);
  final TasksRepository _repo;

  @override
  ResultFuture<Task> call(TaskDraft params) => _repo.createTask(params);
}

class UpdateTaskParams {
  const UpdateTaskParams({required this.id, required this.draft});
  final String id;
  final TaskDraft draft;
}

class UpdateTask implements UseCase<Task, UpdateTaskParams> {
  const UpdateTask(this._repo);
  final TasksRepository _repo;

  @override
  ResultFuture<Task> call(UpdateTaskParams params) =>
      _repo.updateTask(params.id, params.draft);
}

class DeleteTask implements UseCase<void, String> {
  const DeleteTask(this._repo);
  final TasksRepository _repo;

  @override
  ResultVoid call(String id) => _repo.deleteTask(id);
}

class ApproveTask implements UseCase<Task, String> {
  const ApproveTask(this._repo);
  final TasksRepository _repo;

  @override
  ResultFuture<Task> call(String id) => _repo.approveTask(id);
}
