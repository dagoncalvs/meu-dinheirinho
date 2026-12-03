import '../../../../core/typedefs.dart';
import '../entities/transaction.dart';

/// Time window filter for the statement.
enum TransactionPeriod { thisMonth, last7Days, all }

extension TransactionPeriodLabel on TransactionPeriod {
  String get label => switch (this) {
        TransactionPeriod.thisMonth => 'Este mês',
        TransactionPeriod.last7Days => '7 dias',
        TransactionPeriod.all => 'Tudo',
      };

  String get apiValue => switch (this) {
        TransactionPeriod.thisMonth => 'month',
        TransactionPeriod.last7Days => 'week',
        TransactionPeriod.all => 'all',
      };
}

abstract interface class TransactionsRepository {
  ResultFuture<List<TransactionEntry>> getTransactions({
    required String childId,
    TransactionPeriod period = TransactionPeriod.thisMonth,
  });

  /// Deposits money into the child's balance (allowance). Returns the created
  /// entry.
  ResultFuture<TransactionEntry> deposit({
    required String childId,
    required int amountCents,
    String? description,
  });

  /// Registers a spend. The caller must ensure it does not overdraw the balance.
  ResultFuture<TransactionEntry> registerExpense({
    required String childId,
    required int amountCents,
    String? description,
  });
}
