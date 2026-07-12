/// Configuração de ambiente lida em tempo de build via `--dart-define`.
///
/// Nenhuma chave real do Supabase é hardcoded neste repositório — veja o
/// README na raiz do app para o comando completo de `flutter run`.
class Env {
  Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
