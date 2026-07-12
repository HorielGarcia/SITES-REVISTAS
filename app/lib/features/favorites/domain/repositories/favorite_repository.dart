import '../../../../core/enums.dart';
import '../entities/favorite_entity.dart';

abstract class FavoriteRepository {
  Future<List<Favorite>> fetchFavorites(String customerId);

  Future<void> addFavorite({
    required String customerId,
    required ProviderKind providerKind,
    String? professionalId,
    String? companyId,
  });

  Future<void> removeFavorite(String id);
}
