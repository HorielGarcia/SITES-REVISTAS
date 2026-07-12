import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

class Order extends Equatable {
  const Order({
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
  final UrgencyLevel urgency;
  final OrderStatus status;
  final DateTime? scheduledAt;

  // Campos de IA — ficam nulos nesta fase (a classificação automática de
  // fotos é uma feature futura via Edge Function).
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

  /// Preenchido apenas quando a query faz join com `categories` (não é
  /// coluna de `orders`).
  final String? categoryName;

  @override
  List<Object?> get props => [id, customerId, categoryId, addressId, description, urgency, status, acceptedQuoteId];
}
