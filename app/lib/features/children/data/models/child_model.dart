import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/child.dart';

/// Mapeia `Crianca`: `{ id, nome, dataNasc, corAvatar, saldoCentavos,
/// metaAtiva }`. O saldo também chega por `GET /criancas/{id}/saldo` e é
/// injetado por [withBalance] — a lista traz o valor para que a tela inicial
/// consiga mostrar o progresso da meta antes de cada saldo individual chegar.
class ChildModel extends Child {
  const ChildModel({
    required super.id,
    required super.name,
    required super.birthDate,
    required super.balanceCents,
    super.avatarColorHex,
    super.activeGoal,
  });

  factory ChildModel.fromJson(DataMap json) {
    return ChildModel(
      id: JsonParse.str(json, ['id', '_id']),
      name: JsonParse.str(json, ['nome', 'name']),
      birthDate: JsonParse.date(json, ['dataNasc', 'dataNascimento', 'birthDate']),
      balanceCents: JsonParse.cents(
        json,
        ['saldoCentavos', 'balanceCents', 'saldo'],
      ),
      avatarColorHex: JsonParse.pick(json, ['avatarColor', 'corAvatar'])?.toString(),
      activeGoal: _goalFrom(JsonParse.pick(json, ['metaAtiva', 'activeGoal'])),
    );
  }

  /// A meta ativa vem embutida na lista de crianças. Null é o caso normal:
  /// criança sem meta em andamento.
  static ChildGoalSummary? _goalFrom(Object? raw) {
    if (raw is! DataMap) return null;
    return ChildGoalSummary(
      title: JsonParse.str(raw, ['descricao', 'title']),
      emoji: JsonParse.str(raw, ['emoji'], fallback: '🎯'),
      currentCents: JsonParse.cents(raw, ['valorAtualCentavos']),
      targetCents: JsonParse.cents(raw, ['valorAlvoCentavos']),
    );
  }

  /// Returns a copy with the balance (centavos) fetched from `/saldo`.
  ChildModel withBalance(int balanceCents) => ChildModel(
        id: id,
        name: name,
        birthDate: birthDate,
        balanceCents: balanceCents,
        avatarColorHex: avatarColorHex,
        activeGoal: activeGoal,
      );

  /// Corpo de criar/editar criança. `corAvatar` é aceito nos dois — era só no
  /// editar, e a cor escolhida no cadastro era descartada em silêncio.
  static DataMap draftToJson({
    required String name,
    DateTime? birthDate,
    String? avatarColorHex,
  }) {
    final iso = birthDate?.toIso8601String().split('T').first; // date only
    return {
      'nome': name,
      'dataNasc': ?iso,
      'corAvatar': ?avatarColorHex,
    };
  }
}
