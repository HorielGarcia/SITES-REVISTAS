import '../../../../core/enums.dart';
import '../../domain/entities/service_image_entity.dart';

class ServiceImageDto {
  const ServiceImageDto({
    required this.id,
    required this.orderId,
    required this.url,
    required this.mediaType,
    this.aiAnalysis,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String url;
  final String mediaType;
  final Map<String, dynamic>? aiAnalysis;
  final DateTime? createdAt;

  factory ServiceImageDto.fromJson(Map<String, dynamic> json) {
    return ServiceImageDto(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      url: json['url'] as String,
      mediaType: json['media_type'] as String? ?? 'photo',
      aiAnalysis: json['ai_analysis'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  ServiceImage toEntity() {
    return ServiceImage(
      id: id,
      orderId: orderId,
      url: url,
      mediaType: MediaType.fromDb(mediaType),
      aiAnalysis: aiAnalysis,
      createdAt: createdAt,
    );
  }
}
