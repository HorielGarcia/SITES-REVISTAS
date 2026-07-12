import '../../../../core/enums.dart';
import '../../domain/entities/favorite_entity.dart';

class FavoriteDto {
  const FavoriteDto({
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
  final String providerKind;
  final String? professionalId;
  final String? companyId;
  final DateTime? createdAt;
  final String? providerName;
  final String? providerAvatarUrl;
  final double? averageRating;

  factory FavoriteDto.fromJson(Map<String, dynamic> json) {
    return FavoriteDto(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      providerKind: json['provider_kind'] as String? ?? 'professional',
      professionalId: json['professional_id'] as String?,
      companyId: json['company_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  FavoriteDto withProvider({String? name, String? avatarUrl, double? rating}) {
    return FavoriteDto(
      id: id,
      customerId: customerId,
      providerKind: providerKind,
      professionalId: professionalId,
      companyId: companyId,
      createdAt: createdAt,
      providerName: name,
      providerAvatarUrl: avatarUrl,
      averageRating: rating,
    );
  }

  Favorite toEntity() {
    return Favorite(
      id: id,
      customerId: customerId,
      providerKind: ProviderKind.fromDb(providerKind),
      professionalId: professionalId,
      companyId: companyId,
      createdAt: createdAt,
      providerName: providerName,
      providerAvatarUrl: providerAvatarUrl,
      averageRating: averageRating,
    );
  }
}
