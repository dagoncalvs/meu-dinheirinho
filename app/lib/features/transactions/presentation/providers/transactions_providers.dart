import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injector.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../../domain/usecases/transactions_usecases.dart';

typedef TransactionsQuery = ({String childId, TransactionPeriod period});

class TransactionsNotifier
    extends FamilyAsyncNotifier<List<TransactionEntry>, TransactionsQuery> {
  @override
  Future<List<TransactionEntry>> build(TransactionsQuery arg) => _fetch(arg);

  Future<List<TransactionEntry>> _fetch(TransactionsQuery q) async {
    final result = await sl<GetTransactions>()(
      GetTransactionsParams(childId: q.childId, period: q.period),
    );
    return result.fold((f) => throw f, (txs) => txs);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetch(arg));
  }
}

final transactionsProvider = AsyncNotifierProvider.family<TransactionsNotifier,
    List<TransactionEntry>, TransactionsQuery>(TransactionsNotifier.new);

/// Selected statement period for the Extrato tab.
final transactionsPeriodProvider =
    StateProvider<TransactionPeriod>((ref) => TransactionPeriod.thisMonth);

final transactionsRepositoryProvider =
    Provider<TransactionsRepository>((ref) => sl<TransactionsRepository>());

final depositUseCaseProvider = Provider<Deposit>((ref) => sl<Deposit>());
final registerExpenseUseCaseProvider =
    Provider<RegisterExpense>((ref) => sl<RegisterExpense>());
