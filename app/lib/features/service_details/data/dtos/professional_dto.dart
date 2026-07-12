import '../../domain/entities/professional.dart';

class ProfessionalDto {
  const ProfessionalDto({
    required this.profileId,
    required this.fullName,
    this.avatarUrl,
    this.bio,
    this.radiusKm = 10,
    this.isAvailable = true,
    this.averageRating = 0,
    this.totalReviews = 0,
    this.totalServices = 0,
    this.verified = false,
  });

  final String profileId;
  final String fullName;
  final String? avatarUrl;
  final String? bio;
  final num radiusKm;
  final bool isAvailable;
  final double averageRating;
  final int totalReviews;
  final int totalServices;
  final bool verified;

  factory ProfessionalDto.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? profile = json['profiles'] as Map<String, dynamic>?;
    return ProfessionalDto(
      profileId: json['profile_id'] as String,
      fullName: profile?['full_name'] as String? ?? 'Profissional',
      avatarUrl: profile?['avatar_url'] as String?,
      bio: json['bio'] as String?,
      radiusKm: json['radius_km'] as num? ?? 10,
      isAvailable: json['is_available'] as bool? ?? true,
      averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0,
      totalReviews: (json['total_reviews'] as num?)?.toInt() ?? 0,
      totalServices: (json['total_services'] as num?)?.toInt() ?? 0,
      verified: json['verified'] as bool? ?? false,
    );
  }

  Professional toEntity() {
    return Professional(
      profileId: profileId,
      fullName: fullName,
      avatarUrl: avatarUrl,
      bio: bio,
      radiusKm: radiusKm,
      isAvailable: isAvailable,
      averageRating: averageRating,
      totalReviews: totalReviews,
      totalServices: totalServices,
      verified: verified,
    );
  }
}
