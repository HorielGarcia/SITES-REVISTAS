import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/notification_dto.dart';

class NotificationRemoteDataSource {
  NotificationRemoteDataSource(this._client);

  final SupabaseClient _client;

  Stream<List<NotificationDto>> watchNotifications(String profileId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('profile_id', profileId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(NotificationDto.fromJson).toList());
  }

  Future<void> markAsRead(String id) async {
    await _client.from('notifications').update({'read_at': DateTime.now().toIso8601String()}).eq('id', id);
  }

  Future<void> markAllAsRead(String profileId) async {
    await _client
        .from('notifications')
        .update({'read_at': DateTime.now().toIso8601String()})
        .eq('profile_id', profileId)
        .isFilter('read_at', null);
  }
}
