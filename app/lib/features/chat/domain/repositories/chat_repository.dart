import '../entities/chat_message_entity.dart';
import '../entities/chat_room_entity.dart';

abstract class ChatRepository {
  Future<ChatRoom?> fetchRoomForOrder(String orderId);

  Stream<List<ChatMessage>> watchMessages(String chatRoomId);

  Future<void> sendMessage({
    required String chatRoomId,
    required String senderId,
    required String content,
  });
}
