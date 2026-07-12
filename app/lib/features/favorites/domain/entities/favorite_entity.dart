import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

class Favorite extends Equatable {
  const Favorite({
    required this.id,
    required this.customerId,
    required this.providerKind,
    this.professionalId,
    this.companyId,
    this.createdAt,
    this.providerName,
    this.providerAvatarUrl,
    this.averageRating,
  });

  final String id;
  final String customerId;
  final ProviderKind providerKind;
  final String? professionalId;
  final String? companyId;
  final DateTime? createdAt;

  final String? providerName;
  final String? providerAvatarUrl;
  final double? averageRating;

  String get providerId => professionalId ?? companyId ?? '';

  @override
  List<Object?> get props => [id, customerId, providerKind, professionalId, companyId];
}
