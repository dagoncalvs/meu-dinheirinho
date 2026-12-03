import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/goal.dart';

/// Maps the real `Meta` schema:
/// `{ id, criancaId, descricao, valorAlvoCentavos, criadoEm, atingidoEm }`.
///
/// `valorAtualCentavos` (accumulated) and `emoji` are read when present so the
/// progress bar / icon work once the backend adds them (see MISSING_ENDPOINTS).
class GoalModel extends Goal {
  const GoalModel({
    required super.id,
    required super.childId,
    required super.title,
    required super.emoji,
    required super.currentCents,
    required super.targetCents,
    required super.status,
  });

  factory GoalModel.fromJson(DataMap json) {
    final target = JsonParse.cents(
        json, ['valorAlvoCentavos', 'targetCents', 'alvoCentavos']);
    // Quanto já foi juntado. O backend manda `guardadoCentavos` em dinheiro.
    //
    // ANTES isto era reconstruído do percentual inteiro
    // (`target * pct / 100`), e o resultado ficava errado por construção: com
    // alvo de R$ 2.000 cada ponto percentual vale R$ 20, então um saldo de
    // R$ 34,61 voltava como R$ 40,00, e R$ 10,00 num alvo de R$ 3.000 voltava
    // como R$ 0,00 - a tela afirmava que a criança não tinha juntado nada.
    //
    // A reconstrução fica só como ÚLTIMO recurso, para uma API anterior a
    // este campo. Ela continua imprecisa; é um degrau para não quebrar a tela,
    // não um caminho correto.
    final guardado = JsonParse.intOrNull(
        json, ['guardadoCentavos', 'valorAtualCentavos', 'acumuladoCentavos', 'currentCents']);
    final pct = JsonParse.intOrNull(json, ['percentualAtingido']);
    final current = guardado ??
        (pct != null ? (target * pct.clamp(0, 100) / 100).round() : 0);
    final atingidoEm = JsonParse.date(json, ['atingidoEm', 'concluidoEm']);
    final resgatadoEm = JsonParse.date(json, ['resgatadoEm', 'redeemedAt']);
    return GoalModel(
      id: JsonParse.str(json, ['id', '_id']),
      childId: JsonParse.str(json, ['criancaId', 'childId', 'crianca_id']),
      title: JsonParse.str(json, ['descricao', 'titulo', 'title']),
      emoji: JsonParse.str(json, ['emoji', 'icone', 'icon'], fallback: '🎯'),
      currentCents: current,
      targetCents: target,
      status: _statusFrom(
          JsonParse.str(json, ['status', 'situacao']),
          atingidoEm, resgatadoEm, current, target),
    );
  }

  static GoalStatus _statusFrom(String raw, DateTime? atingidoEm,
      DateTime? resgatadoEm, int current, int target) {
    switch (raw.toLowerCase()) {
      case 'redeemed':
      case 'resgatada':
        return GoalStatus.redeemed;
      case 'completed':
      case 'concluida':
      case 'concluída':
      case 'atingida':
        return GoalStatus.completed;
    }
    if (resgatadoEm != null) return GoalStatus.redeemed;
    if (atingidoEm != null) return GoalStatus.completed;
    if (target > 0 && current >= target) return GoalStatus.completed;
    return GoalStatus.active;
  }

  /// Request body for `POST /criancas/{id}/metas` — `{ descricao,
  /// valorAlvoCentavos }`. `emoji` is sent for the (pending) icon support.
  static DataMap draftToJson({
    required String title,
    required String emoji,
    required int targetCents,
  }) {
    return {
      'descricao': title,
      'valorAlvoCentavos': targetCents,
      'emoji': emoji,
    };
  }
}
