import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Stream<List<AppNotification>> watchNotifications(String profileId);

  Future<void> markAsRead(String id);

  Future<void> markAllAsRead(String profileId);
}
