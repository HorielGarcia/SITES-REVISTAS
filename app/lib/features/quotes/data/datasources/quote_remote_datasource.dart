import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/quote_entity.dart';
import '../dtos/quote_dto.dart';

class QuoteRemoteDataSource {
  QuoteRemoteDataSource(this._client);

  final SupabaseClient _client;

  Stream<List<QuoteDto>> watchQuotesForOrder(String orderId) {
    return _client
        .from('quotes')
        .stream(primaryKey: ['id'])
        .eq('order_id', orderId)
        .order('created_at')
        .asyncMap(_attachProviderInfo);
  }

  /// `professional_id`/`company_id` de `quotes` guardam o mesmo valor de
  /// `profiles.id` (chave primária compartilhada), então buscamos o nome e
  /// avatar do prestador diretamente em `profiles` sem depender de embedding
  /// PostgREST ambíguo entre duas FKs opcionais.
  Future<List<QuoteDto>> _attachProviderInfo(List<Map<String, dynamic>> rows) async {
    final List<QuoteDto> quotes = rows.map(QuoteDto.fromJson).toList();
    if (quotes.isEmpty) return quotes;

    final Set<String> providerIds = quotes.map((q) => q.professionalId ?? q.companyId ?? '').where((id) => id.isNotEmpty).toSet();
    if (providerIds.isEmpty) return quotes;

    final List<Map<String, dynamic>> profileRows =
        await _client.from('profiles').select('id, full_name, avatar_url').inFilter('id', providerIds.toList());

    final Map<String, Map<String, dynamic>> profilesById = {
      for (final row in profileRows) row['id'] as String: row,
    };

    return quotes.map((q) {
      final String providerId = q.professionalId ?? q.companyId ?? '';
      final Map<String, dynamic>? profile = profilesById[providerId];
      return q.withProvider(
        name: profile?['full_name'] as String?,
        avatarUrl: profile?['avatar_url'] as String?,
      );
    }).toList();
  }

  Future<void> acceptQuote({
    required String orderId,
    required String customerId,
    required Quote quote,
  }) async {
    await _client.from('quotes').update({'status': 'accepted'}).eq('id', quote.id);
    await _client
        .from('quotes')
        .update({'status': 'rejected'})
        .eq('order_id', orderId)
        .eq('status', 'pending')
        .neq('id', quote.id);
    await _client.from('orders').update({
      'accepted_quote_id': quote.id,
      'status': 'accepted',
      'assigned_professional_id': quote.professionalId,
      'assigned_company_id': quote.companyId,
    }).eq('id', orderId);

    final Map<String, dynamic>? existingRoom =
        await _client.from('chat_rooms').select('id').eq('order_id', orderId).maybeSingle();
    if (existingRoom == null) {
      await _client.from('chat_rooms').insert({
        'order_id': orderId,
        'customer_id': customerId,
        'professional_id': quote.professionalId,
        'company_id': quote.companyId,
      });
    }
  }
}
