import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../models/transaction_model.dart';

abstract interface class TransactionsRemoteDataSource {
  /// ✓ `GET /criancas/{id}/extrato` — returns the full ledger (period filtering
  /// is applied client-side).
  Future<List<TransactionModel>> getStatement(String childId);

  /// ✓ `POST /criancas/{id}/depositos` — body `{ valorCentavos, descricao }`.
  Future<TransactionModel> deposit(String childId, DataMap body);

  /// ✓ `POST /criancas/{id}/gastos` — body `{ valorCentavos, descricao }`
  ///.
  Future<TransactionModel> registerExpense(String childId, DataMap body);
}

class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  TransactionsRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<List<TransactionModel>> getStatement(String childId) async {
    final data = await _client.get(ApiEndpoints.childStatement(childId));
    return JsonParse.list(data).map(TransactionModel.fromJson).toList();
  }

  @override
  Future<TransactionModel> deposit(String childId, DataMap body) async =>
      _asTx(await _client.post(ApiEndpoints.childDeposits(childId), body: body));

  @override
  Future<TransactionModel> registerExpense(String childId, DataMap body) async =>
      _asTx(await _client.post(ApiEndpoints.childExpenses(childId), body: body));

  TransactionModel _asTx(dynamic data) {
    if (data is! DataMap) throw const ParsingException();
    final inner = data['transacao'] ?? data['data'];
    return TransactionModel.fromJson(inner is DataMap ? inner : data);
  }
}
