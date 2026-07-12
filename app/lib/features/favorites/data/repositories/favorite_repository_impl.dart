import '../../../../core/enums.dart';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_remote_datasource.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  FavoriteRepositoryImpl(this._dataSource);

  final FavoriteRemoteDataSource _dataSource;

  @override
  Future<List<Favorite>> fetchFavorites(String customerId) async {
    final favorites = await _dataSource.fetchFavorites(customerId);
    return favorites.map((f) => f.toEntity()).toList();
  }

  @override
  Future<void> addFavorite({
    required String customerId,
    required ProviderKind providerKind,
    String? professionalId,
    String? companyId,
  }) {
    return _dataSource.addFavorite(
      customerId: customerId,
      providerKind: providerKind.toDb,
      professionalId: professionalId,
      companyId: companyId,
    );
  }

  @override
  Future<void> removeFavorite(String id) {
    return _dataSource.removeFavorite(id);
  }
}
