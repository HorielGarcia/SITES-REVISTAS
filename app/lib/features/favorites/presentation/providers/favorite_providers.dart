import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/favorite_remote_datasource.dart';
import '../../data/repositories/favorite_repository_impl.dart';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/repositories/favorite_repository.dart';

final Provider<FavoriteRemoteDataSource> favoriteRemoteDataSourceProvider = Provider<FavoriteRemoteDataSource>((ref) {
  return FavoriteRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<FavoriteRepository> favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  return FavoriteRepositoryImpl(ref.watch(favoriteRemoteDataSourceProvider));
});

final FutureProvider<List<Favorite>> myFavoritesProvider = FutureProvider<List<Favorite>>((ref) async {
  final profile = await ref.watch(currentProfileProvider.future);
  if (profile == null) return [];
  return ref.watch(favoriteRepositoryProvider).fetchFavorites(profile.id);
});

class RemoveFavoriteController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> remove(String id) async {
    state = await AsyncValue.guard(() => ref.read(favoriteRepositoryProvider).removeFavorite(id));
    ref.invalidate(myFavoritesProvider);
  }
}

final AsyncNotifierProvider<RemoveFavoriteController, void> removeFavoriteControllerProvider =
    AsyncNotifierProvider<RemoveFavoriteController, void>(RemoveFavoriteController.new);
