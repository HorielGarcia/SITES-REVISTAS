import '../entities/quote_entity.dart';

abstract class QuoteRepository {
  Stream<List<Quote>> watchQuotesForOrder(String orderId);

  /// Aceita a quote: marca `orders.accepted_quote_id`/status='accepted' e
  /// garante a `chat_rooms` do pedido.
  Future<void> acceptQuote({
    required String orderId,
    required String customerId,
    required Quote quote,
  });
}
