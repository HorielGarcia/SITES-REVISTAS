import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/order_status_chip.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../categories/presentation/widgets/category_label.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/service_image_entity.dart';
import '../providers/order_providers.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Order?> orderAsync = ref.watch(orderByIdStreamProvider(orderId));

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do chamado')),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(orderByIdStreamProvider(orderId))),
        data: (order) {
          if (order == null) {
            return const Center(child: Text('Chamado não encontrado.'));
          }
          return _OrderDetailBody(order: order);
        },
      ),
    );
  }
}

class _OrderDetailBody extends ConsumerWidget {
  const _OrderDetailBody({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<ServiceImage>> imagesAsync = ref.watch(serviceImagesProvider(order.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: CategoryLabel(
                categoryId: order.categoryId,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            OrderStatusChip(status: order.status),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          order.createdAt != null ? 'Aberto em ${Formatters.dateTime(order.createdAt)}' : '',
          style: const TextStyle(color: AppColors.graphite500, fontSize: 12.5),
        ),
        const SizedBox(height: 20),
        _SectionCard(
          title: 'Descrição',
          child: Text(order.description),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Urgência',
          child: Text(order.urgency.label),
        ),
        const SizedBox(height: 12),
        imagesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, _) => const SizedBox.shrink(),
          data: (images) {
            if (images.isEmpty) return const SizedBox.shrink();
            return _SectionCard(
              title: 'Fotos e vídeos',
              child: SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final ServiceImage image = images[index];
                    if (image.mediaType == MediaType.video) {
                      return Container(
                        width: 84,
                        decoration: BoxDecoration(
                          color: AppColors.graphite100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.play_circle_outline_rounded, color: AppColors.graphite500),
                      );
                    }
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: image.url,
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.graphite100),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.graphite100,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Text('Próximos passos', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'Ver orçamentos',
          icon: Icons.request_quote_outlined,
          onPressed: () => context.push('/chamados/${order.id}/orcamentos'),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Abrir chat',
          outlined: true,
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: order.status == OrderStatus.pending || order.status == OrderStatus.searchingProfessional
              ? null
              : () => context.push('/chamados/${order.id}/chat'),
        ),
        if (order.acceptedQuoteId != null) ...[
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Pagamento',
            outlined: true,
            icon: Icons.payments_outlined,
            onPressed: () => context.push('/chamados/${order.id}/pagamento'),
          ),
        ],
        if (order.status == OrderStatus.completed) ...[
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Avaliar serviço',
            outlined: true,
            icon: Icons.star_border_rounded,
            onPressed: () => context.push('/chamados/${order.id}/avaliar'),
          ),
        ],
        if (order.status == OrderStatus.pending || order.status == OrderStatus.searchingProfessional) ...[
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: () => _confirmCancel(context, ref),
            icon: const Icon(Icons.cancel_outlined, color: AppColors.danger),
            label: const Text('Cancelar chamado', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context, WidgetRef ref) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar chamado?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Voltar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancelar chamado', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(cancelOrderControllerProvider.notifier).cancel(order.id);
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppColors.graphite500)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
