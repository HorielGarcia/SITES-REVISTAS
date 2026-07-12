import '../../../../core/enums.dart';
import '../../domain/entities/quote_entity.dart';

class QuoteDto {
  const QuoteDto({
    required this.id,
    required this.orderId,
    required this.providerKind,
    this.professionalId,
    this.companyId,
    required this.price,
    this.estimatedDurationMinutes,
    this.message,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.providerName,
    this.providerAvatarUrl,
  });

  final String id;
  final String orderId;
  final String providerKind;
  final String? professionalId;
  final String? companyId;
  final num price;
  final int? estimatedDurationMinutes;
  final String? message;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? providerName;
  final String? providerAvatarUrl;

  factory QuoteDto.fromJson(Map<String, dynamic> json) {
    return QuoteDto(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      providerKind: json['provider_kind'] as String? ?? 'professional',
      professionalId: json['professional_id'] as String?,
      companyId: json['company_id'] as String?,
      price: json['price'] as num? ?? 0,
      estimatedDurationMinutes: (json['estimated_duration_minutes'] as num?)?.toInt(),
      message: json['message'] as String?,
      status: json['status'] as String? ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
    );
  }

  QuoteDto withProvider({String? name, String? avatarUrl}) {
    return QuoteDto(
      id: id,
      orderId: orderId,
      providerKind: providerKind,
      professionalId: professionalId,
      companyId: companyId,
      price: price,
      estimatedDurationMinutes: estimatedDurationMinutes,
      message: message,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      providerName: name,
      providerAvatarUrl: avatarUrl,
    );
  }

  Quote toEntity() {
    return Quote(
      id: id,
      orderId: orderId,
      providerKind: ProviderKind.fromDb(providerKind),
      professionalId: professionalId,
      companyId: companyId,
      price: price,
      estimatedDurationMinutes: estimatedDurationMinutes,
      message: message,
      status: QuoteStatus.fromDb(status),
      createdAt: createdAt,
      updatedAt: updatedAt,
      providerName: providerName,
      providerAvatarUrl: providerAvatarUrl,
    );
  }
}
