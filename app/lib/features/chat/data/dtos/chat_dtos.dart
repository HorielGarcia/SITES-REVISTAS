import '../../../../core/enums.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';

class ChatRoomDto {
  const ChatRoomDto({
    required this.id,
    required this.orderId,
    required this.customerId,
    this.professionalId,
    this.companyId,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String customerId;
  final String? professionalId;
  final String? companyId;
  final DateTime? createdAt;

  factory ChatRoomDto.fromJson(Map<String, dynamic> json) {
    return ChatRoomDto(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      customerId: json['customer_id'] as String,
      professionalId: json['professional_id'] as String?,
      companyId: json['company_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  ChatRoom toEntity() => ChatRoom(
        id: id,
        orderId: orderId,
        customerId: customerId,
        professionalId: professionalId,
        companyId: companyId,
        createdAt: createdAt,
      );
}

class ChatMessageDto {
  const ChatMessageDto({
    required this.id,
    required this.chatRoomId,
    required this.senderId,
    required this.content,
    required this.messageType,
    this.readAt,
    this.createdAt,
  });

  final String id;
  final String chatRoomId;
  final String senderId;
  final String content;
  final String messageType;
  final DateTime? readAt;
  final DateTime? createdAt;

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) {
    return ChatMessageDto(
      id: json['id'] as String,
      chatRoomId: json['chat_room_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String? ?? '',
      messageType: json['message_type'] as String? ?? 'text',
      readAt: json['read_at'] != null ? DateTime.parse(json['read_at'] as String) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
    );
  }

  ChatMessage toEntity() => ChatMessage(
        id: id,
        chatRoomId: chatRoomId,
        senderId: senderId,
        content: content,
        messageType: MessageType.fromDb(messageType),
        readAt: readAt,
        createdAt: createdAt,
      );
}
