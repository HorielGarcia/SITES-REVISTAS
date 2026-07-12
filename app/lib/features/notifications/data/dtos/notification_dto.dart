import '../../domain/entities/notification_entity.dart';

class NotificationDto {
  const NotificationDto({
    required this.id,
    required this.profileId,
    required this.title,
    required this.body,
    required this.type,
    this.data,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String profileId;
  final String title;
  final String body;
  final String type;
  final Map<String, dynamic>? data;
  final DateTime? readAt;
  final DateTime? createdAt;

  factory NotificationDto.fromJson(Map<String, dynamic> json) {
    return NotificationDto(
      id: json['id'] as String,
      profileId: json['profile_id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      type: json['type'] as String? ?? '',
      data: json['data'] as Map<String, dynamic>?,
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  AppNotification toEntity() {
    return AppNotification(
      id: id,
      profileId: profileId,
      title: title,
      body: body,
      type: type,
      data: data,
      readAt: readAt,
      createdAt: createdAt,
    );
  }
}
