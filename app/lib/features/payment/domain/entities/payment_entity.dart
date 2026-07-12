import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

/// Espelha a tabela `payments`. Ainda não é escrita pelo app nesta fase —
/// existe para quando a integração de pagamento (Stripe/Pix) for ligada.
class Payment extends Equatable {
  const Payment({
    required this.id,
    required this.orderId,
    required this.quoteId,
    required this.amount,
    required this.method,
    required this.status,
    this.stripePaymentIntentId,
    this.paidAt,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String quoteId;
  final num amount;
  final PaymentMethod method;
  final PaymentStatus status;
  final String? stripePaymentIntentId;
  final DateTime? paidAt;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, orderId, quoteId, amount, method, status];
}
