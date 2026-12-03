import '../../../../core/typedefs.dart';
import '../../../../core/utils/repository_guard.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../datasources/transactions_remote_datasource.dart';

class TransactionsRepositoryImpl
    with RepositoryGuard
    implements TransactionsRepository {
  TransactionsRepositoryImpl(this._remote);

  final TransactionsRemoteDataSource _remote;

  @override
  ResultFuture<List<TransactionEntry>> getTransactions({
    required String childId,
    TransactionPeriod period = TransactionPeriod.thisMonth,
  }) =>
      guard(() async {
        final all = await _remote.getStatement(childId);
        final filtered = _applyPeriod(all, period);
        // Newest first.
        filtered.sort((a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
        return filtered;
      });

  List<TransactionEntry> _applyPeriod(
      List<TransactionEntry> txs, TransactionPeriod period) {
    if (period == TransactionPeriod.all) return txs;
    final now = DateTime.now();
    final DateTime from = switch (period) {
      TransactionPeriod.last7Days => now.subtract(const Duration(days: 7)),
      TransactionPeriod.thisMonth => DateTime(now.year, now.month),
      TransactionPeriod.all => DateTime(0),
    };
    return txs
        .where((t) => t.createdAt == null || !t.createdAt!.isBefore(from))
        .toList();
  }

  @override
  ResultFuture<TransactionEntry> deposit({
    required String childId,
    required int amountCents,
    String? description,
  }) =>
      guard(() async => _remote.deposit(childId, _body(amountCents, description)));

  @override
  ResultFuture<TransactionEntry> registerExpense({
    required String childId,
    required int amountCents,
    String? description,
  }) =>
      guard(() async =>
          _remote.registerExpense(childId, _body(amountCents, description)));

  DataMap _body(int amountCents, String? description) => {
        'valorCentavos': amountCents,
        'descricao': ?(description != null && description.isNotEmpty
            ? description
            : null),
      };
}
