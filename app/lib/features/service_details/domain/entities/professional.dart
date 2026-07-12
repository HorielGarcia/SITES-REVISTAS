import 'package:equatable/equatable.dart';

class Professional extends Equatable {
  const Professional({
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

  @override
  List<Object?> get props => [profileId, fullName, averageRating, totalReviews, verified];
}
