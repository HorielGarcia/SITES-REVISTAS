import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/rating_stars.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/favorite_entity.dart';
import '../providers/favorite_providers.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Favorite>> favoritesAsync = ref.watch(myFavoritesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: favoritesAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const ListTileSkeleton(),
        ),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(myFavoritesProvider)),
        data: (favorites) {
          if (favorites.isEmpty) {
            return const EmptyState(
              title: 'Nenhum favorito ainda',
              message: 'Favorite profissionais e empresas para encontrá-los rapidamente aqui.',
              icon: Icons.favorite_border_rounded,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final Favorite favorite = favorites[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.graphite100,
                    backgroundImage: favorite.providerAvatarUrl != null ? NetworkImage(favorite.providerAvatarUrl!) : null,
                    child: favorite.providerAvatarUrl == null
                        ? Icon(
                            favorite.providerKind == ProviderKind.company ? Icons.apartment_rounded : Icons.person_rounded,
                            color: AppColors.graphite500,
                          )
                        : null,
                  ),
                  title: Text(favorite.providerName ?? 'Prestador', style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: favorite.averageRating != null ? RatingStars(rating: favorite.averageRating!, size: 14) : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_rounded, color: AppColors.primary),
                    onPressed: () => ref.read(removeFavoriteControllerProvider.notifier).remove(favorite.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
