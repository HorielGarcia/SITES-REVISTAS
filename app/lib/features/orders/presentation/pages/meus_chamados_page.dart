import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/order_status_chip.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../categories/presentation/widgets/category_label.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_providers.dart';

class MeusChamadosPage extends ConsumerWidget {
  const MeusChamadosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Order>> ordersAsync = ref.watch(myOrdersStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus chamados'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Histórico',
            onPressed: () => context.push('/historico'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/abrir-chamado'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo chamado'),
      ),
      body: ordersAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const ListTileSkeleton(),
        ),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(myOrdersStreamProvider)),
        data: (orders) {
          final List<Order> active = orders.where((o) => !o.status.isHistorical).toList();
          if (active.isEmpty) {
            return EmptyState(
              title: 'Nenhum chamado em aberto',
              message: 'Precisa de um reparo? Abra um chamado agora mesmo.',
              icon: Icons.build_circle_outlined,
              actionLabel: 'Abrir chamado',
              onAction: () => context.push('/abrir-chamado'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myOrdersStreamProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: active.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _OrderCard(order: active[index]),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/chamados/${order.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: CategoryLabel(
                      categoryId: order.categoryId,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ),
                  OrderStatusChip(status: order.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                order.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.graphite500),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 14, color: AppColors.graphite300),
                  const SizedBox(width: 4),
                  Text(
                    order.createdAt != null ? Formatters.relative(order.createdAt!) : '',
                    style: const TextStyle(fontSize: 12, color: AppColors.graphite500),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
