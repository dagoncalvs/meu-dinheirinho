import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../models/child_model.dart';

abstract interface class ChildrenRemoteDataSource {
  Future<List<ChildModel>> getChildren();
  Future<ChildModel> getChild(String id);
  Future<ChildModel> createChild(DataMap body);
  Future<ChildModel> updateChild(String id, DataMap body); // ✓ PUT
  Future<void> deleteChild(String id); // ✓ DELETE
  Future<int> getBalance(String id);
}

class ChildrenRemoteDataSourceImpl implements ChildrenRemoteDataSource {
  ChildrenRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<ChildModel>> getChildren() async {
    final data = await _client.get(ApiEndpoints.children);
    final base = JsonParse.list(data).map(ChildModel.fromJson).toList();
    // Balance is a separate endpoint; fetch all in parallel and merge.
    final balances = await Future.wait(
      base.map((c) => getBalance(c.id).catchError((_) => 0)),
    );
    return [
      for (var i = 0; i < base.length; i++) base[i].withBalance(balances[i]),
    ];
  }

  @override
  Future<ChildModel> getChild(String id) async {
    // No single-child endpoint — resolve from the list, then attach balance.
    final data = await _client.get(ApiEndpoints.children);
    final match = JsonParse.list(data)
        .map(ChildModel.fromJson)
        .where((c) => c.id == id)
        .toList();
    if (match.isEmpty) throw const ServerException('Criança não encontrada.');
    final balance = await getBalance(id).catchError((_) => 0);
    return match.first.withBalance(balance);
  }

  @override
  Future<ChildModel> createChild(DataMap body) async {
    final data = await _client.post(ApiEndpoints.children, body: body);
    if (data is! DataMap) throw const ParsingException();
    return ChildModel.fromJson(data);
  }

  @override
  Future<ChildModel> updateChild(String id, DataMap body) async {
    final data = await _client.put(ApiEndpoints.child(id), body: body);
    if (data is! DataMap) throw const ParsingException();
    return ChildModel.fromJson(data);
  }

  @override
  Future<void> deleteChild(String id) => _client.delete(ApiEndpoints.child(id));

  @override
  Future<int> getBalance(String id) async {
    final data = await _client.get(ApiEndpoints.childBalance(id));
    if (data is! DataMap) throw const ParsingException();
    return JsonParse.cents(data, ['saldoCentavos', 'saldo', 'balanceCents']);
  }
}
