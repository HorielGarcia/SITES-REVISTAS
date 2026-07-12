import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/professional_dto.dart';

const String _professionalSelect = '*, profiles(full_name, avatar_url)';

class ProfessionalRemoteDataSource {
  ProfessionalRemoteDataSource(this._client);

  final SupabaseClient _client;

  // Não há geolocalização real ainda (current_lat/current_lng existem no
  // schema, mas o app não calcula distância) — usamos `average_rating desc`
  // como um proxy razoável de destaque até a fase de matching por raio.
  Future<List<ProfessionalDto>> fetchTopRated({int limit = 10}) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('professionals')
        .select(_professionalSelect)
        .eq('is_available', true)
        .order('average_rating', ascending: false)
        .limit(limit);
    return rows.map(ProfessionalDto.fromJson).toList();
  }

  Future<List<ProfessionalDto>> fetchByCategory(String categoryId, {int limit = 20}) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('professional_specialties')
        .select('professionals($_professionalSelect)')
        .eq('category_id', categoryId)
        .limit(limit);
    return rows
        .map((row) => row['professionals'] as Map<String, dynamic>?)
        .whereType<Map<String, dynamic>>()
        .map(ProfessionalDto.fromJson)
        .toList();
  }

  Future<List<ProfessionalDto>> search(String query) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('professionals')
        .select('*, profiles!inner(full_name, avatar_url)')
        .ilike('profiles.full_name', '%$query%')
        .order('average_rating', ascending: false)
        .limit(30);
    return rows.map(ProfessionalDto.fromJson).toList();
  }

  Future<ProfessionalDto?> fetchById(String profileId) async {
    final Map<String, dynamic>? row = await _client
        .from('professionals')
        .select(_professionalSelect)
        .eq('profile_id', profileId)
        .maybeSingle();
    if (row == null) return null;
    return ProfessionalDto.fromJson(row);
  }
}
