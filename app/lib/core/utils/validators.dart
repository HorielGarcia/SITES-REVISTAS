class Validators {
  Validators._();

  static final RegExp _emailRegex =
      RegExp(r'^[\w\.\-\+]+@[\w\-]+\.[\w\-\.]+$');

  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Informe seu e-mail';
    if (!_emailRegex.hasMatch(v)) return 'E-mail inválido';
    return null;
  }

  static String? password(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Informe sua senha';
    if (v.length < 6) return 'A senha deve ter ao menos 6 caracteres';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value != original) return 'As senhas não coincidem';
    return null;
  }

  static String? required(String? value, {String message = 'Campo obrigatório'}) {
    if ((value ?? '').trim().isEmpty) return message;
    return null;
  }

  static String? fullName(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Informe seu nome completo';
    if (!v.contains(' ')) return 'Informe nome e sobrenome';
    return null;
  }

  static String? phone(String? value) {
    final String v = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (v.isEmpty) return 'Informe um telefone';
    if (v.length < 10) return 'Telefone inválido';
    return null;
  }

  static String? zipCode(String? value) {
    final String v = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (v.isEmpty) return 'Informe o CEP';
    if (v.length != 8) return 'CEP inválido';
    return null;
  }
}
