import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/transaction.dart';

/// Maps the real `Transacao` schema:
/// `{ id, criancaId, tipo, valorCentavos, descricao, origemTipo, origemId,
///    criadoEm }`.
class TransactionModel extends TransactionEntry {
  const TransactionModel({
    required super.id,
    required super.childId,
    required super.category,
    required super.amountCents,
    required super.kind,
    required super.createdAt,
    super.description,
  });

  factory TransactionModel.fromJson(DataMap json) {
    final rawCents =
        JsonParse.cents(json, ['valorCentavos', 'amountCents', 'valor']);
    final tipo = JsonParse.str(json, ['tipo', 'kind', 'direcao']).toLowerCase();
    final origem = JsonParse.str(json, ['origemTipo', 'origem', 'category']);
    final kind = switch (tipo) {
      'credito' || 'crédito' || 'credit' || 'entrada' => TransactionKind.credit,
      'debito' || 'débito' || 'debit' || 'saida' || 'saída' =>
        TransactionKind.debit,
      _ => rawCents < 0
          ? TransactionKind.debit
          : _categoryFrom(origem).defaultKind,
    };
    return TransactionModel(
      id: JsonParse.str(json, ['id', '_id']),
      childId: JsonParse.str(json, ['criancaId', 'childId', 'crianca_id']),
      category: _categoryFrom(origem),
      amountCents: rawCents.abs(),
      kind: kind,
      createdAt: JsonParse.date(json, ['criadoEm', 'createdAt', 'data', 'date']),
      description:
          JsonParse.pick(json, ['descricao', 'description', 'detalhe'])?.toString(),
    );
  }

  static TransactionCategory _categoryFrom(String raw) {
    switch (raw.toLowerCase()) {
      case 'tarefa':
      case 'taskreward':
      case 'task':
        return TransactionCategory.taskReward;
      case 'quiz':
      case 'quizreward':
        return TransactionCategory.quizReward;
      case 'deposito':
      case 'depósito':
      case 'deposit':
      case 'mesada':
        return TransactionCategory.deposit;
      case 'gasto':
      case 'expense':
        return TransactionCategory.expense;
      case 'meta':
      case 'resgate':
      case 'goalredeem':
        return TransactionCategory.goalRedeem;
      default:
        return TransactionCategory.other;
    }
  }
}
