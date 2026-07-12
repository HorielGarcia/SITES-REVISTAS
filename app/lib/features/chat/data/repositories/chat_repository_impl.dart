import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._dataSource);

  final ChatRemoteDataSource _dataSource;

  @override
  Future<ChatRoom?> fetchRoomForOrder(String orderId) async {
    final room = await _dataSource.fetchRoomForOrder(orderId);
    return room?.toEntity();
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String chatRoomId) {
    return _dataSource.watchMessages(chatRoomId).map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Future<void> sendMessage({required String chatRoomId, required String senderId, required String content}) {
    return _dataSource.sendMessage(chatRoomId: chatRoomId, senderId: senderId, content: content);
  }
}
