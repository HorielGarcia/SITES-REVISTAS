import '../../../../core/enums.dart';
import '../../domain/entities/review_entity.dart';

class ReviewDto {
  const ReviewDto({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.providerKind,
    this.professionalId,
    this.companyId,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String customerId;
  final String providerKind;
  final String? professionalId;
  final String? companyId;
  final int rating;
  final String? comment;
  final DateTime? createdAt;

  factory ReviewDto.fromJson(Map<String, dynamic> json) {
    return ReviewDto(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      customerId: json['customer_id'] as String,
      providerKind: json['provider_kind'] as String? ?? 'professional',
      professionalId: json['professional_id'] as String?,
      companyId: json['company_id'] as String?,
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  Review toEntity() {
    return Review(
      id: id,
      orderId: orderId,
      customerId: customerId,
      providerKind: ProviderKind.fromDb(providerKind),
      professionalId: professionalId,
      companyId: companyId,
      rating: rating,
      comment: comment,
      createdAt: createdAt,
    );
  }
}
