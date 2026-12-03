import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/typedefs.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/transaction.dart';
import '../repositories/transactions_repository.dart';

class GetTransactionsParams {
  const GetTransactionsParams({required this.childId, required this.period});
  final String childId;
  final TransactionPeriod period;
}

class GetTransactions
    implements UseCase<List<TransactionEntry>, GetTransactionsParams> {
  const GetTransactions(this._repo);
  final TransactionsRepository _repo;

  @override
  ResultFuture<List<TransactionEntry>> call(GetTransactionsParams params) =>
      _repo.getTransactions(childId: params.childId, period: params.period);
}

class MoneyMovementParams {
  const MoneyMovementParams({
    required this.childId,
    required this.amountCents,
    this.description,
  });
  final String childId;
  final int amountCents;
  final String? description;
}

class Deposit implements UseCase<TransactionEntry, MoneyMovementParams> {
  const Deposit(this._repo);
  final TransactionsRepository _repo;

  @override
  ResultFuture<TransactionEntry> call(MoneyMovementParams params) {
    if (params.amountCents <= 0) {
      return Future.value(
          const Left(ValidationFailure('Informe um valor maior que zero.')));
    }
    return _repo.deposit(
      childId: params.childId,
      amountCents: params.amountCents,
      description: params.description,
    );
  }
}

/// Registers a spend, validating the child has enough balance first.
class RegisterExpenseParams {
  const RegisterExpenseParams({
    required this.childId,
    required this.amountCents,
    required this.currentBalanceCents,
    this.description,
  });
  final String childId;
  final int amountCents;
  final int currentBalanceCents;
  final String? description;
}

class RegisterExpense
    implements UseCase<TransactionEntry, RegisterExpenseParams> {
  const RegisterExpense(this._repo);
  final TransactionsRepository _repo;

  @override
  ResultFuture<TransactionEntry> call(RegisterExpenseParams params) {
    if (params.amountCents <= 0) {
      return Future.value(
          const Left(ValidationFailure('Informe um valor maior que zero.')));
    }
    // Domain rule: a spend must never leave the balance negative.
    if (params.amountCents > params.currentBalanceCents) {
      return Future.value(const Left(
          ValidationFailure('Valor maior que o saldo disponível')));
    }
    return _repo.registerExpense(
      childId: params.childId,
      amountCents: params.amountCents,
      description: params.description,
    );
  }
}
