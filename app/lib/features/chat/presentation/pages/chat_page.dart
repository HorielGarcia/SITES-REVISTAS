import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../providers/chat_providers.dart';

class ChatPage extends ConsumerWidget {
  const ChatPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<ChatRoom?> roomAsync = ref.watch(chatRoomForOrderProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Chat do chamado')),
      body: roomAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(chatRoomForOrderProvider(orderId))),
        data: (room) {
          if (room == null) {
            return const EmptyState(
              title: 'Chat ainda não disponível',
              message: 'O chat é liberado assim que você aceitar um orçamento.',
              icon: Icons.chat_bubble_outline_rounded,
            );
          }
          return _ChatBody(chatRoomId: room.id);
        },
      ),
    );
  }
}

class _ChatBody extends ConsumerStatefulWidget {
  const _ChatBody({required this.chatRoomId});
  final String chatRoomId;

  @override
  ConsumerState<_ChatBody> createState() => _ChatBodyState();
}

class _ChatBodyState extends ConsumerState<_ChatBody> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _send() async {
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile == null || _controller.text.trim().isEmpty) return;
    final String content = _controller.text;
    _controller.clear();
    await ref.read(sendMessageControllerProvider.notifier).send(
          chatRoomId: widget.chatRoomId,
          senderId: profile.id,
          content: content,
        );
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<ChatMessage>> messagesAsync = ref.watch(chatMessagesProvider(widget.chatRoomId));
    final String? myId = ref.watch(currentProfileProvider).valueOrNull?.id;

    return Column(
      children: [
        Expanded(
          child: messagesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(onRetry: () => ref.invalidate(chatMessagesProvider(widget.chatRoomId))),
            data: (messages) {
              if (messages.isEmpty) {
                return const EmptyState(
                  title: 'Nenhuma mensagem ainda',
                  message: 'Envie uma mensagem para o prestador.',
                  icon: Icons.forum_outlined,
                );
              }
              _scrollToBottom();
              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final ChatMessage message = messages[index];
                  final bool mine = message.senderId == myId;
                  return Align(
                    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                      decoration: BoxDecoration(
                        color: mine ? AppColors.primary : AppColors.graphite100,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(mine ? 16 : 4),
                          bottomRight: Radius.circular(mine ? 4 : 16),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            message.content,
                            style: TextStyle(color: mine ? Colors.white : AppColors.graphite900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            message.createdAt != null ? Formatters.time(message.createdAt) : '',
                            style: TextStyle(
                              fontSize: 10,
                              color: mine ? Colors.white70 : AppColors.graphite500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(hintText: 'Digite uma mensagem...'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
