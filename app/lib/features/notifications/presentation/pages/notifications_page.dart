import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/notification_entity.dart';
import '../providers/notification_providers.dart';

IconData _iconForType(String type) {
  switch (type) {
    case 'order_update':
      return Icons.build_circle_outlined;
    case 'quote_received':
      return Icons.request_quote_outlined;
    case 'chat_message':
      return Icons.chat_bubble_outline_rounded;
    case 'promo':
      return Icons.local_offer_outlined;
    default:
      return Icons.notifications_outlined;
  }
}

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<AppNotification>> notificationsAsync = ref.watch(myNotificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        actions: [
          notificationsAsync.maybeWhen(
            data: (list) => list.any((n) => !n.isRead)
                ? TextButton(
                    onPressed: () async {
                      final profileId = list.first.profileId;
                      await ref.read(notificationRepositoryProvider).markAllAsRead(profileId);
                    },
                    child: const Text('Marcar tudo como lido'),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const ListTileSkeleton(),
        ),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(myNotificationsProvider)),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyState(
              title: 'Nenhuma notificação',
              message: 'Novidades sobre seus chamados aparecem aqui.',
              icon: Icons.notifications_none_rounded,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final AppNotification notification = notifications[index];
              return Card(
                color: notification.isRead ? null : AppColors.primary.withValues(alpha: 0.06),
                child: ListTile(
                  leading: Icon(_iconForType(notification.type), color: AppColors.primary),
                  title: Text(notification.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(notification.body),
                  trailing: Text(
                    notification.createdAt != null ? Formatters.relative(notification.createdAt!) : '',
                    style: const TextStyle(fontSize: 11, color: AppColors.graphite500),
                  ),
                  onTap: () {
                    if (!notification.isRead) {
                      ref.read(notificationRepositoryProvider).markAsRead(notification.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
