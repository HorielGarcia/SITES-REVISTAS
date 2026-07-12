import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/category_providers.dart';

/// Resolve e mostra o nome da categoria a partir do `categoryId`.
///
/// Necessário porque o realtime do Supabase (`.stream()`) só entrega as
/// colunas da própria tabela `orders`, sem o join com `categories` que a
/// busca comum (`select('*, categories(name)')`) traz — então em telas
/// alimentadas por stream resolvemos o nome por aqui em vez de confiar em
/// `Order.categoryName`.
class CategoryLabel extends ConsumerWidget {
  const CategoryLabel({super.key, required this.categoryId, this.style, this.fallback = 'Chamado'});

  final String categoryId;
  final TextStyle? style;
  final String fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? name = ref.watch(categoryByIdProvider(categoryId)).valueOrNull?.name;
    return Text(name ?? fallback, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}
