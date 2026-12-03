import '../../../../core/typedefs.dart';
import '../entities/task.dart';

class TaskDraft {
  const TaskDraft({
    required this.childId,
    required this.description,
    required this.rewardCents,
    required this.repetition,
  });

  final String childId;
  final String description;
  final int rewardCents;
  final TaskRepetition repetition;
}

abstract interface class TasksRepository {
  /// Lists tasks, optionally filtered to a single child.
  ResultFuture<List<Task>> getTasks({String? childId});

  ResultFuture<Task> createTask(TaskDraft draft);
  ResultFuture<Task> updateTask(String id, TaskDraft draft);
  ResultVoid deleteTask(String id);

  /// Approves a completed task, crediting its reward to the child (backend
  /// creates the transaction). Returns the updated task.
  ResultFuture<Task> approveTask(String id);

  /// Sends a task the child reported as done back to "open", for when the
  /// responsible adult checks and it was not actually done. Fails with a
  /// conflict if the reward was already credited.
  ResultFuture<Task> rejectTask(String id);
}
