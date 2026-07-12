import 'package:supabase_flutter/supabase_flutter.dart';

import '../dtos/chat_dtos.dart';

class ChatRemoteDataSource {
  ChatRemoteDataSource(this._client);

  final SupabaseClient _client;

  Future<ChatRoomDto?> fetchRoomForOrder(String orderId) async {
    final Map<String, dynamic>? row =
        await _client.from('chat_rooms').select().eq('order_id', orderId).maybeSingle();
    if (row == null) return null;
    return ChatRoomDto.fromJson(row);
  }

  Stream<List<ChatMessageDto>> watchMessages(String chatRoomId) {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('chat_room_id', chatRoomId)
        .order('created_at')
        .map((rows) => rows.map(ChatMessageDto.fromJson).toList());
  }

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String content,
  }) async {
    await _client.from('chat_messages').insert({
      'chat_room_id': chatRoomId,
      'sender_id': senderId,
      'content': content,
      'message_type': 'text',
    });
  }
}
