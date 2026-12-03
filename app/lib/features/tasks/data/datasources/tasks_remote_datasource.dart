import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../models/task_model.dart';

abstract interface class TasksRemoteDataSource {
  /// Lists a child's tasks. ✓ `GET /criancas/{id}/tarefas`.
  Future<List<TaskModel>> getTasks(String childId);

  /// ✓ `POST /criancas/{id}/tarefas` — body `{ descricao, valorCentavos }`.
  Future<TaskModel> createTask(String childId, DataMap body);

  /// ✓ `PUT /tarefas/{id}`.
  Future<TaskModel> updateTask(String id, DataMap body);

  /// ✓ `DELETE /tarefas/{id}`.
  Future<void> deleteTask(String id);

  /// ✓ `PATCH /tarefas/{id}/concluir` — completes and credits the reward.
  Future<TaskModel> completeTask(String id);

  /// ✓ `PATCH /tarefas/{id}/reabrir` — sends the task back to open.
  Future<TaskModel> reopenTask(String id);
}

class TasksRemoteDataSourceImpl implements TasksRemoteDataSource {
  TasksRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<TaskModel>> getTasks(String childId) async {
    final data = await _client.get(ApiEndpoints.childTasks(childId));
    return JsonParse.list(data).map(TaskModel.fromJson).toList();
  }

  @override
  Future<TaskModel> createTask(String childId, DataMap body) async {
    final data = await _client.post(ApiEndpoints.childTasks(childId), body: body);
    if (data is! DataMap) throw const ParsingException();
    return TaskModel.fromJson(data);
  }

  @override
  Future<TaskModel> updateTask(String id, DataMap body) async {
    final data = await _client.put(ApiEndpoints.task(id), body: body);
    if (data is! DataMap) throw const ParsingException();
    return TaskModel.fromJson(data);
  }

  @override
  Future<void> deleteTask(String id) => _client.delete(ApiEndpoints.task(id));

  @override
  Future<TaskModel> completeTask(String id) async {
    final data = await _client.patch(ApiEndpoints.completeTask(id));
    if (data is! DataMap) throw const ParsingException();
    // Response wraps the task under `tarefa`.
    final tarefa = data['tarefa'];
    return TaskModel.fromJson(tarefa is DataMap ? tarefa : data);
  }
  @override
  Future<TaskModel> reopenTask(String id) async {
    final data = await _client.patch(ApiEndpoints.reopenTask(id));
    if (data is! DataMap) throw const ParsingException();
    // Unlike /concluir there is no transaction to report, so the task comes
    // back at the top level.
    return TaskModel.fromJson(data);
  }

}
