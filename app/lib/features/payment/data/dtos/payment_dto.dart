import '../../../../core/enums.dart';
import '../../domain/entities/payment_entity.dart';

class PaymentDto {
  const PaymentDto({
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
  final String method;
  final String status;
  final String? stripePaymentIntentId;
  final DateTime? paidAt;
  final DateTime? createdAt;

  factory PaymentDto.fromJson(Map<String, dynamic> json) {
    return PaymentDto(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      quoteId: json['quote_id'] as String,
      amount: json['amount'] as num? ?? 0,
      method: json['method'] as String? ?? 'pix',
      status: json['status'] as String? ?? 'pending',
      stripePaymentIntentId: json['stripe_payment_intent_id'] as String?,
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Payment toEntity() {
    return Payment(
      id: id,
      orderId: orderId,
      quoteId: quoteId,
      amount: amount,
      method: PaymentMethod.fromDb(method),
      status: PaymentStatus.fromDb(status),
      stripePaymentIntentId: stripePaymentIntentId,
      paidAt: paidAt,
      createdAt: createdAt,
    );
  }
}
