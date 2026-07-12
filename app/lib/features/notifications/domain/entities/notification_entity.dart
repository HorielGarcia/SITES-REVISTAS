import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  const AppNotification({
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

  bool get isRead => readAt != null;

  @override
  List<Object?> get props => [id, profileId, title, body, type, readAt];
}
