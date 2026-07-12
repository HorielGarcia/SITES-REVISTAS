import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/category_icons.dart';
import '../../../../core/widgets/category_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/presentation/providers/category_providers.dart';

class CategoryGridSection extends ConsumerWidget {
  const CategoryGridSection({super.key, required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Category>> categoriesAsync = ref.watch(categoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Categorias', actionLabel: 'Ver todas', onAction: () => context.push('/categorias')),
        const SizedBox(height: 8),
        categoriesAsync.when(
          loading: () => GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemCount: columns * 2,
            itemBuilder: (_, __) => const CategoryCardSkeleton(),
          ),
          error: (e, _) => ErrorView(onRetry: () => ref.invalidate(categoriesProvider)),
          data: (categories) {
            final List<Category> preview = categories.take(columns * 2).toList();
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: preview.length,
              itemBuilder: (context, index) {
                final Category category = preview[index];
                return CategoryCard(
                  name: category.name,
                  icon: categoryIcon(category.slug),
                  isEmergency: category.isEmergency,
                  onTap: () => context.push('/busca?categoria=${category.id}'),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
