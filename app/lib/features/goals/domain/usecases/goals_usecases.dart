import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/goal.dart';
import '../repositories/goals_repository.dart';

class GetGoals implements UseCase<List<Goal>, String?> {
  const GetGoals(this._repo);
  final GoalsRepository _repo;

  @override
  ResultFuture<List<Goal>> call(String? childId) =>
      _repo.getGoals(childId: childId);
}

class CreateGoal implements UseCase<Goal, GoalDraft> {
  const CreateGoal(this._repo);
  final GoalsRepository _repo;

  @override
  ResultFuture<Goal> call(GoalDraft params) => _repo.createGoal(params);
}

class UpdateGoalParams {
  const UpdateGoalParams({required this.id, required this.draft});
  final String id;
  final GoalDraft draft;
}

class UpdateGoal implements UseCase<Goal, UpdateGoalParams> {
  const UpdateGoal(this._repo);
  final GoalsRepository _repo;

  @override
  ResultFuture<Goal> call(UpdateGoalParams params) =>
      _repo.updateGoal(params.id, params.draft);
}

class DeleteGoal implements UseCase<void, String> {
  const DeleteGoal(this._repo);
  final GoalsRepository _repo;

  @override
  ResultVoid call(String id) => _repo.deleteGoal(id);
}

class RedeemGoal implements UseCase<Goal, String> {
  const RedeemGoal(this._repo);
  final GoalsRepository _repo;

  @override
  ResultFuture<Goal> call(String id) => _repo.redeemGoal(id);
}
