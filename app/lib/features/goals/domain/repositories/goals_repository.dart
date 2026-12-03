import '../../../../core/typedefs.dart';
import '../entities/goal.dart';

class GoalDraft {
  const GoalDraft({
    required this.childId,
    required this.title,
    required this.emoji,
    required this.targetCents,
  });

  final String childId;
  final String title;
  final String emoji;
  final int targetCents;
}

abstract interface class GoalsRepository {
  ResultFuture<List<Goal>> getGoals({String? childId});
  ResultFuture<Goal> createGoal(GoalDraft draft);
  ResultFuture<Goal> updateGoal(String id, GoalDraft draft);
  ResultVoid deleteGoal(String id);

  /// Confirms redeeming a completed goal (backend registers a withdrawal on
  /// the child's balance). Returns the updated goal.
  ResultFuture<Goal> redeemGoal(String id);
}
