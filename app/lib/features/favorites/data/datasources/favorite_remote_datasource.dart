import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/favorite_dto.dart';

class FavoriteRemoteDataSource {
  FavoriteRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<FavoriteDto>> fetchFavorites(String customerId) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('favorites')
        .select()
        .eq('customer_id', customerId)
        .order('created_at', ascending: false);
    final List<FavoriteDto> favorites = rows.map(FavoriteDto.fromJson).toList();
    if (favorites.isEmpty) return favorites;
    return _attachProviderInfo(favorites);
  }

  Future<List<FavoriteDto>> _attachProviderInfo(List<FavoriteDto> favorites) async {
    final Set<String> professionalIds = favorites.where((f) => f.professionalId != null).map((f) => f.professionalId!).toSet();
    final Set<String> companyIds = favorites.where((f) => f.companyId != null).map((f) => f.companyId!).toSet();
    final Set<String> allIds = {...professionalIds, ...companyIds};
    if (allIds.isEmpty) return favorites;

    final List<Map<String, dynamic>> profileRows =
        await _client.from('profiles').select('id, full_name, avatar_url').inFilter('id', allIds.toList());
    final Map<String, Map<String, dynamic>> profilesById = {for (final row in profileRows) row['id'] as String: row};

    Map<String, double> ratingById = {};
    if (professionalIds.isNotEmpty) {
      final List<Map<String, dynamic>> rows = await _client
          .from('professionals')
          .select('profile_id, average_rating')
          .inFilter('profile_id', professionalIds.toList());
      for (final row in rows) {
        ratingById[row['profile_id'] as String] = (row['average_rating'] as num?)?.toDouble() ?? 0;
      }
    }
    if (companyIds.isNotEmpty) {
      final List<Map<String, dynamic>> rows = await _client
          .from('companies')
          .select('profile_id, average_rating')
          .inFilter('profile_id', companyIds.toList());
      for (final row in rows) {
        ratingById[row['profile_id'] as String] = (row['average_rating'] as num?)?.toDouble() ?? 0;
      }
    }

    return favorites.map((f) {
      final String providerId = f.professionalId ?? f.companyId ?? '';
      final Map<String, dynamic>? profile = profilesById[providerId];
      return f.withProvider(
        name: profile?['full_name'] as String?,
        avatarUrl: profile?['avatar_url'] as String?,
        rating: ratingById[providerId],
      );
    }).toList();
  }

  Future<void> addFavorite({
    required String customerId,
    required String providerKind,
    String? professionalId,
    String? companyId,
  }) async {
    await _client.from('favorites').insert({
      'customer_id': customerId,
      'provider_kind': providerKind,
      'professional_id': professionalId,
      'company_id': companyId,
    });
  }

  Future<void> removeFavorite(String id) async {
    await _client.from('favorites').delete().eq('id', id);
  }
}
