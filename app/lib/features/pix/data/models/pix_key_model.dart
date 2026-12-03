import '../../../../core/typedefs.dart';
import '../../../../core/utils/json_parse.dart';
import '../../domain/entities/pix_key.dart';

class PixKeyModel extends PixKey {
  const PixKeyModel({
    required super.registered,
    super.type,
    super.key,
    super.city,
  });

  /// `GET /auth/pix` devolve `{cadastrada:false}` ou a chave completa.
  factory PixKeyModel.fromJson(DataMap json) {
    final registered = JsonParse.boolean(json, ['cadastrada', 'registered']);
    if (!registered) return const PixKeyModel(registered: false);
    return PixKeyModel(
      registered: true,
      type: PixKeyTypeX.fromApi(JsonParse.str(json, ['tipo', 'type'])),
      key: JsonParse.strOrNull(json, ['chave', 'key']),
      city: JsonParse.strOrNull(json, ['cidade', 'city']),
    );
  }

  /// Corpo do `PUT /auth/pix`. A chave vai como o responsável digitou: quem
  /// normaliza para o formato do BR Code é o back-end, num lugar só.
  static DataMap toJson({
    required PixKeyType type,
    required String key,
    required String city,
  }) {
    return {'tipo': type.apiValue, 'chave': key, 'cidade': city};
  }
}
