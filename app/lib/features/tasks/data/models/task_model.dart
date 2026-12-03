import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/task.dart';

/// Maps the real `Tarefa` schema:
/// `{ id, criancaId, descricao, valorCentavos, status, criadoEm, concluidoEm }`.
class TaskModel extends Task {
  const TaskModel({
    required super.id,
    required super.childId,
    required super.description,
    required super.rewardCents,
    required super.status,
    required super.repetition,
    super.scheduleLabel,
    super.updatedAt,
  });

  factory TaskModel.fromJson(DataMap json) {
    final concluidoEm = JsonParse.date(json, ['concluidoEm', 'concludedAt']);
    return TaskModel(
      id: JsonParse.str(json, ['id', '_id']),
      childId: JsonParse.str(json, ['criancaId', 'childId', 'crianca_id']),
      description: JsonParse.str(json, ['descricao', 'description']),
      rewardCents: JsonParse.cents(json, ['valorCentavos', 'rewardCents']),
      status: _statusFrom(JsonParse.str(json, ['status', 'situacao']), concluidoEm),
      // Repetition is not part of the API; kept for the UI only.
      repetition: TaskRepetition.daily,
      updatedAt: concluidoEm,
    );
  }

  /// Maps the backend `TarefaStatus` enum. The distinction that matters:
  ///
  /// - `CONCLUIDA` = the CHILD pressed "Já fiz!" on the piggy bank. **Nothing
  ///   was credited** — it is waiting for the responsible to approve.
  /// - `RECOMPENSADA` = approved, reward already in the ledger.
  ///
  /// Collapsing the two (as this did) shows the task struck through as if paid
  /// and empties the "awaiting approval" list, so the child never gets the
  /// money.
  static TaskStatus _statusFrom(String raw, DateTime? concluidoEm) {
    switch (raw.toLowerCase()) {
      case 'recompensada':
      case 'rewarded':
      case 'aprovada':
        return TaskStatus.rewarded;
      case 'concluida':
      case 'concluída':
      case 'completed':
      case 'aguardando':
        return TaskStatus.completed;
      case 'pendente':
      case 'pending':
        return TaskStatus.pending;
      default:
        // The backend fills `concluidoEm` on CONCLUIDA — that is "awaiting
        // approval", never "already paid".
        return concluidoEm != null ? TaskStatus.completed : TaskStatus.pending;
    }
  }

  /// Request body for `POST /criancas/{id}/tarefas` — only these two fields.
  static DataMap draftToJson({
    required String description,
    required int rewardCents,
  }) {
    return {'descricao': description, 'valorCentavos': rewardCents};
  }
}
