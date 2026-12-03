import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../models/goal_model.dart';

abstract interface class GoalsRemoteDataSource {
  /// ✓ `GET /criancas/{id}/metas`.
  Future<List<GoalModel>> getGoals(String childId);

  /// ✓ `POST /criancas/{id}/metas` — body `{ descricao, valorAlvoCentavos }`.
  Future<GoalModel> createGoal(String childId, DataMap body);

  /// ✓ `PUT /metas/{id}`.
  Future<GoalModel> updateGoal(String id, DataMap body);

  /// ✓ `DELETE /metas/{id}`.
  Future<void> deleteGoal(String id);

  /// ✓ `POST /metas/{id}/resgatar`.
  Future<GoalModel> redeemGoal(String id);
}

class GoalsRemoteDataSourceImpl implements GoalsRemoteDataSource {
  GoalsRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<GoalModel>> getGoals(String childId) async {
    final data = await _client.get(ApiEndpoints.childGoals(childId));
    return JsonParse.list(data).map(GoalModel.fromJson).toList();
  }

  @override
  Future<GoalModel> createGoal(String childId, DataMap body) async =>
      _asGoal(await _client.post(ApiEndpoints.childGoals(childId), body: body));

  @override
  Future<GoalModel> updateGoal(String id, DataMap body) async =>
      _asGoal(await _client.put(ApiEndpoints.goal(id), body: body));

  @override
  Future<void> deleteGoal(String id) => _client.delete(ApiEndpoints.goal(id));

  @override
  Future<GoalModel> redeemGoal(String id) async =>
      _asGoal(await _client.post(ApiEndpoints.redeemGoal(id)));

  GoalModel _asGoal(dynamic data) {
    if (data is! DataMap) throw const ParsingException();
    final inner = data['meta'] ?? data['data'];
    return GoalModel.fromJson(inner is DataMap ? inner : data);
  }
}
