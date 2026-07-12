import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/banner_dto.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<BannerDto>> fetchActiveBanners() async {
    final List<Map<String, dynamic>> rows = await _client
        .from('banners')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    return rows.map(BannerDto.fromJson).toList();
  }
}
