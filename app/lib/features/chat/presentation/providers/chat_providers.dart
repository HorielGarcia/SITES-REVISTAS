import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/repositories/chat_repository_impl.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/repositories/chat_repository.dart';

final Provider<ChatRemoteDataSource> chatRemoteDataSourceProvider = Provider<ChatRemoteDataSource>((ref) {
  return ChatRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<ChatRepository> chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepositoryImpl(ref.watch(chatRemoteDataSourceProvider));
});

final FutureProvider.family<ChatRoom?, String> chatRoomForOrderProvider =
    FutureProvider.family<ChatRoom?, String>((ref, orderId) {
  return ref.watch(chatRepositoryProvider).fetchRoomForOrder(orderId);
});

final StreamProvider.family<List<ChatMessage>, String> chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, String>((ref, chatRoomId) {
  return ref.watch(chatRepositoryProvider).watchMessages(chatRoomId);
});

class SendMessageController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> send({required String chatRoomId, required String senderId, required String content}) async {
    if (content.trim().isEmpty) return;
    state = await AsyncValue.guard(
      () => ref.read(chatRepositoryProvider).sendMessage(chatRoomId: chatRoomId, senderId: senderId, content: content.trim()),
    );
  }
}

final AsyncNotifierProvider<SendMessageController, void> sendMessageControllerProvider =
    AsyncNotifierProvider<SendMessageController, void>(SendMessageController.new);
