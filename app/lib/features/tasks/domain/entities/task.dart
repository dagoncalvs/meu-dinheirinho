/// Lifecycle of a chore/task.
enum TaskStatus {
  /// Created, not yet marked done by the child.
  pending,

  /// Marked done on the piggy-bank — awaiting the responsible's approval.
  completed,

  /// Approved and the reward credited to the child's balance.
  rewarded,
}

/// How often the task repeats.
enum TaskRepetition { daily, weekly, once }

extension TaskRepetitionLabel on TaskRepetition {
  String get label => switch (this) {
        TaskRepetition.daily => 'Diária',
        TaskRepetition.weekly => 'Semanal',
        TaskRepetition.once => 'Única',
      };

  String get apiValue => switch (this) {
        TaskRepetition.daily => 'daily',
        TaskRepetition.weekly => 'weekly',
        TaskRepetition.once => 'once',
      };
}

/// A task/chore assigned to a child, with a reward in centavos.
class Task {
  const Task({
    required this.id,
    required this.childId,
    required this.description,
    required this.rewardCents,
    required this.status,
    required this.repetition,
    this.scheduleLabel,
    this.updatedAt,
  });

  final String id;
  final String childId;
  final String description;
  final int rewardCents;
  final TaskStatus status;
  final TaskRepetition repetition;

  /// Optional human label like "Hoje", "Diária · manhã" shown under the title.
  final String? scheduleLabel;
  final DateTime? updatedAt;

  bool get isPending => status == TaskStatus.pending;
  bool get isCompleted => status == TaskStatus.completed;
  bool get isRewarded => status == TaskStatus.rewarded;
}
