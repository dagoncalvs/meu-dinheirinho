/// Tipos de chave aceitos pelo PIX.
enum PixKeyType { cpf, cnpj, email, phone, random }

extension PixKeyTypeX on PixKeyType {
  /// Valor que o back-end espera no campo `tipo`.
  String get apiValue => switch (this) {
        PixKeyType.cpf => 'CPF',
        PixKeyType.cnpj => 'CNPJ',
        PixKeyType.email => 'EMAIL',
        PixKeyType.phone => 'TELEFONE',
        PixKeyType.random => 'ALEATORIA',
      };

  String get label => switch (this) {
        PixKeyType.cpf => 'CPF',
        PixKeyType.cnpj => 'CNPJ',
        PixKeyType.email => 'E-mail',
        PixKeyType.phone => 'Celular',
        PixKeyType.random => 'Aleatória',
      };

  String get hint => switch (this) {
        PixKeyType.cpf => '000.000.000-00',
        PixKeyType.cnpj => '00.000.000/0000-00',
        PixKeyType.email => 'voce@exemplo.com',
        PixKeyType.phone => '(31) 99999-8888',
        PixKeyType.random => '00000000-0000-0000-0000-000000000000',
      };

  static PixKeyType fromApi(String raw) => switch (raw.toUpperCase()) {
        'CNPJ' => PixKeyType.cnpj,
        'EMAIL' => PixKeyType.email,
        'TELEFONE' => PixKeyType.phone,
        'ALEATORIA' => PixKeyType.random,
        _ => PixKeyType.cpf,
      };
}

/// Chave PIX do responsável.
///
/// Serve apenas para o cofrinho montar um QR estático de recebimento. O
/// dinheiro vai direto para a conta do responsável — o app nunca movimenta
/// valor, e por isso não há confirmação automática: o depósito é registrado
/// manualmente, como qualquer outro aporte.
class PixKey {
  const PixKey({
    required this.registered,
    this.type,
    this.key,
    this.city,
  });

  const PixKey.empty() : registered = false, type = null, key = null, city = null;

  final bool registered;
  final PixKeyType? type;
  final String? key;
  final String? city;
}
