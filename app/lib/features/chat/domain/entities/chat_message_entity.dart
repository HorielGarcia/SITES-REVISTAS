import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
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
  final MessageType messageType;
  final DateTime? readAt;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, chatRoomId, senderId, content, messageType, createdAt];
}
