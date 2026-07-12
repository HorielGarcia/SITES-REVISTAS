import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Texto de busca atual (atualizado com um pequeno debounce pela UI).
final StateProvider<String> searchQueryProvider = StateProvider<String>((ref) => '');
