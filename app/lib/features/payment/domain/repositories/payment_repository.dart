import '../../../../core/enums.dart';
import '../entities/payment_entity.dart';

/// Lançada quando a UI tenta efetivamente cobrar o cliente — a integração de
/// gateway (Stripe/Pix) é uma fase futura, então esta exceção é o sinal
/// explícito de "ainda não disponível" em vez de simular um pagamento.
class PaymentNotAvailableException implements Exception {
  const PaymentNotAvailableException();

  @override
  String toString() =>
      'O pagamento pelo app chega em breve. Combine a forma de pagamento diretamente com o prestador por enquanto.';
}

abstract class PaymentRepository {
  Future<Payment?> fetchForOrder(String orderId);

  /// Prepara a chamada real de cobrança (Stripe PaymentIntent, Pix, etc).
  /// Nesta fase sempre lança [PaymentNotAvailableException].
  Future<void> initiatePayment({
    required String orderId,
    required String quoteId,
    required num amount,
    required PaymentMethod method,
  });
}
