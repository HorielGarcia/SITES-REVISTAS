import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/payment_dto.dart';

class PaymentRemoteDataSource {
  PaymentRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<PaymentDto?> fetchForOrder(String orderId) async {
    final Map<String, dynamic>? row =
        await _client.from('payments').select().eq('order_id', orderId).maybeSingle();
    if (row == null) return null;
    return PaymentDto.fromJson(row);
  }
}
