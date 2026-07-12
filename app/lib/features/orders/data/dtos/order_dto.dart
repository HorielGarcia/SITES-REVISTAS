import '../../../../core/enums.dart';
import '../../domain/entities/order_entity.dart';

class OrderDto {
  const OrderDto({
    required this.id,
    required this.customerId,
    required this.categoryId,
    required this.addressId,
    required this.description,
    required this.urgency,
    required this.status,
    this.scheduledAt,
    this.aiSuggestedCategoryId,
    this.aiSeverity,
    this.aiEstimatedPriceMin,
    this.aiEstimatedPriceMax,
    this.aiEstimatedDurationMinutes,
    this.aiMaterials,
    this.acceptedQuoteId,
    this.assignedProfessionalId,
    this.assignedCompanyId,
    this.createdAt,
    this.updatedAt,
    this.categoryName,
  });

  final String id;
  final String customerId;
  final String categoryId;
  final String addressId;
  final String description;
  final String urgency;
  final String status;
  final DateTime? scheduledAt;
  final String? aiSuggestedCategoryId;
  final String? aiSeverity;
  final num? aiEstimatedPriceMin;
  final num? aiEstimatedPriceMax;
  final int? aiEstimatedDurationMinutes;
  final Map<String, dynamic>? aiMaterials;
  final String? acceptedQuoteId;
  final String? assignedProfessionalId;
  final String? assignedCompanyId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? categoryName;

  factory OrderDto.fromJson(Map<String, dynamic> json) {
    return OrderDto(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      categoryId: json['category_id'] as String,
      addressId: json['address_id'] as String,
      description: json['description'] as String? ?? '',
      urgency: json['urgency'] as String? ?? 'normal',
      status: json['status'] as String? ?? 'pending',
      scheduledAt: json['scheduled_at'] != null ? DateTime.parse(json['scheduled_at'] as String) : null,
      aiSuggestedCategoryId: json['ai_suggested_category_id'] as String?,
      aiSeverity: json['ai_severity'] as String?,
      aiEstimatedPriceMin: json['ai_estimated_price_min'] as num?,
      aiEstimatedPriceMax: json['ai_estimated_price_max'] as num?,
      aiEstimatedDurationMinutes: (json['ai_estimated_duration_minutes'] as num?)?.toInt(),
      aiMaterials: json['ai_materials'] as Map<String, dynamic>?,
      acceptedQuoteId: json['accepted_quote_id'] as String?,
      assignedProfessionalId: json['assigned_professional_id'] as String?,
      assignedCompanyId: json['assigned_company_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
      categoryName: (json['categories'] is Map) ? (json['categories']['name'] as String?) : null,
    );
  }

  Order toEntity() {
    return Order(
      id: id,
      customerId: customerId,
      categoryId: categoryId,
      addressId: addressId,
      description: description,
      urgency: UrgencyLevel.fromDb(urgency),
      status: OrderStatus.fromDb(status),
      scheduledAt: scheduledAt,
      aiSuggestedCategoryId: aiSuggestedCategoryId,
      aiSeverity: aiSeverity,
      aiEstimatedPriceMin: aiEstimatedPriceMin,
      aiEstimatedPriceMax: aiEstimatedPriceMax,
      aiEstimatedDurationMinutes: aiEstimatedDurationMinutes,
      aiMaterials: aiMaterials,
      acceptedQuoteId: acceptedQuoteId,
      assignedProfessionalId: assignedProfessionalId,
      assignedCompanyId: assignedCompanyId,
      createdAt: createdAt,
      updatedAt: updatedAt,
      categoryName: categoryName,
    );
  }
}
