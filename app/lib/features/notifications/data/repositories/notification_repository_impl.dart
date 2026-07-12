import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._dataSource);

  final NotificationRemoteDataSource _dataSource;

  @override
  Stream<List<AppNotification>> watchNotifications(String profileId) {
    return _dataSource.watchNotifications(profileId).map((list) => list.map((n) => n.toEntity()).toList());
  }

  @override
  Future<void> markAsRead(String id) {
    return _dataSource.markAsRead(id);
  }

  @override
  Future<void> markAllAsRead(String profileId) {
    return _dataSource.markAllAsRead(profileId);
  }
}
