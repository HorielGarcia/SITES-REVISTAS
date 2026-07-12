import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Cliente Supabase único da aplicação. `Supabase.initialize` é chamado em
/// `main.dart` antes de `runApp`, então `Supabase.instance.client` já está
/// disponível quando este provider é lido.
final Provider<SupabaseClient> supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Stream do estado de autenticação, usada pelo router para redirects.
final StreamProvider<AuthState> authStateChangesProvider = StreamProvider<AuthState>((ref) {
  final SupabaseClient client = ref.watch(supabaseClientProvider);
  return client.auth.onAuthStateChange;
});
