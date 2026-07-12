import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/review_dto.dart';

class ReviewRemoteDataSource {
  ReviewRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<ReviewDto?> fetchForOrder(String orderId) async {
    final Map<String, dynamic>? row =
        await _client.from('reviews').select().eq('order_id', orderId).maybeSingle();
    if (row == null) return null;
    return ReviewDto.fromJson(row);
  }

  Future<ReviewDto> createReview({
    required String orderId,
    required String customerId,
    required String providerKind,
    String? professionalId,
    String? companyId,
    required int rating,
    String? comment,
  }) async {
    final Map<String, dynamic> row = await _client
        .from('reviews')
        .insert({
          'order_id': orderId,
          'customer_id': customerId,
          'provider_kind': providerKind,
          'professional_id': professionalId,
          'company_id': companyId,
          'rating': rating,
          'comment': comment,
        })
        .select()
        .single();
    return ReviewDto.fromJson(row);
  }
}
