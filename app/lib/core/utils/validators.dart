/// Form field validators returning a pt-BR error message or null when valid.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[\w.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');

  static String? email(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Informe seu e-mail.';
    if (!_emailRegex.hasMatch(v)) return 'E-mail inválido.';
    return null;
  }

  static String? required(String? value, {String field = 'Este campo'}) {
    if ((value ?? '').trim().isEmpty) return '$field é obrigatório.';
    return null;
  }

  static String? password(String? value, {int min = 8}) {
    final v = value ?? '';
    if (v.isEmpty) return 'Informe uma senha.';
    if (v.length < min) return 'Use ao menos $min caracteres.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Confirme a senha.';
    if (value != original) return 'As senhas não conferem.';
    return null;
  }

  /// Password strength on a 0–4 scale for the strength meter.
  static int passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'\d').hasMatch(value)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    return score;
  }
}
