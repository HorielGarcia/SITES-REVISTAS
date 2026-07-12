import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/category_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/category.dart';
import '../providers/category_providers.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  int _columns(double width) {
    if (width >= 1100) return 6;
    if (width >= 800) return 5;
    if (width >= 560) return 4;
    return 3;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Category>> categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final int columns = _columns(constraints.maxWidth);
          final double padding = constraints.maxWidth >= 800 ? 24 : 16;

          return categoriesAsync.when(
            loading: () => GridView.builder(
              padding: EdgeInsets.all(padding),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: columns * 3,
              itemBuilder: (_, __) => const CategoryCardSkeleton(),
            ),
            error: (error, _) => ErrorView(onRetry: () => ref.invalidate(categoriesProvider)),
            data: (categories) {
              if (categories.isEmpty) {
                return const EmptyState(
                  title: 'Nenhuma categoria disponível',
                  message: 'Volte mais tarde para ver os serviços oferecidos.',
                  icon: Icons.category_outlined,
                );
              }
              return GridView.builder(
                padding: EdgeInsets.all(padding),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final Category category = categories[index];
                  return CategoryCard(
                    name: category.name,
                    icon: categoryIcon(category.slug),
                    isEmergency: category.isEmergency,
                    onTap: () => context.push('/busca?categoria=${category.id}'),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
