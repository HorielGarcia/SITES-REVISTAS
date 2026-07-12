import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

class Quote extends Equatable {
  const Quote({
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
  final ProviderKind providerKind;
  final String? professionalId;
  final String? companyId;
  final num price;
  final int? estimatedDurationMinutes;
  final String? message;
  final QuoteStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Preenchidos via lookup em `profiles` (professional_id/company_id
  /// compartilham o mesmo valor de `profiles.id`), não são coluna de `quotes`.
  final String? providerName;
  final String? providerAvatarUrl;

  String get providerId => professionalId ?? companyId ?? '';

  @override
  List<Object?> get props => [id, orderId, providerKind, professionalId, companyId, price, status];
}
