import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/category_dto.dart';

class CategoryRemoteDataSource {
  CategoryRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<List<CategoryDto>> fetchCategories() async {
    final List<Map<String, dynamic>> rows = await _client
        .from('categories')
        .select()
        .eq('is_active', true)
        .order('sort_order');
    return rows.map(CategoryDto.fromJson).toList();
  }

  Future<List<CategoryDto>> fetchEmergencyCategories() async {
    final List<Map<String, dynamic>> rows = await _client
        .from('categories')
        .select()
        .eq('is_active', true)
        .eq('is_emergency', true)
        .order('sort_order');
    return rows.map(CategoryDto.fromJson).toList();
  }

  Future<CategoryDto?> fetchById(String id) async {
    final Map<String, dynamic>? row =
        await _client.from('categories').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return CategoryDto.fromJson(row);
  }
}
