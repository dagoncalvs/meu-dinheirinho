import 'package:fpdart/fpdart.dart';

import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/goal.dart';
import '../../domain/repositories/goals_repository.dart';
import '../datasources/goals_remote_datasource.dart';
import '../models/goal_model.dart';

class GoalsRepositoryImpl with RepositoryGuard implements GoalsRepository {
  GoalsRepositoryImpl(this._remote);

  final GoalsRemoteDataSource _remote;

  @override
  ResultFuture<List<Goal>> getGoals({String? childId}) {
    if (childId == null) return Future.value(const Right(<Goal>[]));
    return guard(() async => (await _remote.getGoals(childId)).cast<Goal>());
  }

  @override
  ResultFuture<Goal> createGoal(GoalDraft draft) =>
      guard(() async => _remote.createGoal(draft.childId, _body(draft)));

  @override
  ResultFuture<Goal> updateGoal(String id, GoalDraft draft) =>
      guard(() async => _remote.updateGoal(id, _body(draft)));

  @override
  ResultVoid deleteGoal(String id) => guardVoid(() => _remote.deleteGoal(id));

  @override
  ResultFuture<Goal> redeemGoal(String id) =>
      guard(() async => await _remote.redeemGoal(id));

  DataMap _body(GoalDraft d) => GoalModel.draftToJson(
        title: d.title,
        emoji: d.emoji,
        targetCents: d.targetCents,
      );
}
