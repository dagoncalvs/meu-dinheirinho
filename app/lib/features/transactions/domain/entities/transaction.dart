/// Whether a ledger entry adds to or subtracts from the balance.
enum TransactionKind { credit, debit }

/// Origin of a transaction, used for the label and icon in the statement.
enum TransactionCategory {
  taskReward,
  quizReward,
  deposit,
  expense,
  goalRedeem,
  other,
}

extension TransactionCategoryInfo on TransactionCategory {
  String get label => switch (this) {
        TransactionCategory.taskReward => 'Recompensa de tarefa',
        TransactionCategory.quizReward => 'Recompensa de quiz',
        TransactionCategory.deposit => 'Depósito',
        TransactionCategory.expense => 'Gasto',
        TransactionCategory.goalRedeem => 'Resgate de meta',
        TransactionCategory.other => 'Movimentação',
      };

  TransactionKind get defaultKind => switch (this) {
        TransactionCategory.expense => TransactionKind.debit,
        TransactionCategory.goalRedeem => TransactionKind.debit,
        _ => TransactionKind.credit,
      };
}

/// A single ledger entry. [amountCents] is always positive; [kind] carries the
/// direction. The child's balance is the backend-derived sum of these.
class TransactionEntry {
  const TransactionEntry({
    required this.id,
    required this.childId,
    required this.category,
    required this.amountCents,
    required this.kind,
    required this.createdAt,
    this.description,
  });

  final String id;
  final String childId;
  final TransactionCategory category;
  final int amountCents;
  final TransactionKind kind;
  final DateTime? createdAt;

  /// Optional detail, e.g. "Lição de casa", "Figurinhas", "Mesada semanal".
  final String? description;

  bool get isCredit => kind == TransactionKind.credit;

  /// Signed value in centavos: positive credit / negative debit.
  int get signedCents => isCredit ? amountCents : -amountCents;
}
