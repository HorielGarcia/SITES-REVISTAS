import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/order_status_chip.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../../categories/presentation/widgets/category_label.dart';
import '../../domain/entities/order_entity.dart';
import '../providers/order_providers.dart';

class HistoricoPage extends ConsumerWidget {
  const HistoricoPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Order>> ordersAsync = ref.watch(myOrdersStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico')),
      body: ordersAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 5,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, __) => const ListTileSkeleton(),
        ),
        error: (e, _) => ErrorView(onRetry: () => ref.invalidate(myOrdersStreamProvider)),
        data: (orders) {
          final List<Order> historical = orders.where((o) => o.status.isHistorical).toList();
          if (historical.isEmpty) {
            return const EmptyState(
              title: 'Nenhum chamado concluído ainda',
              message: 'Seus chamados finalizados ou cancelados aparecem aqui.',
              icon: Icons.inventory_2_outlined,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: historical.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final Order order = historical[index];
              return Card(
                child: ListTile(
                  onTap: () => context.push('/chamados/${order.id}'),
                  title: CategoryLabel(
                    categoryId: order.categoryId,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(order.createdAt != null ? Formatters.date(order.createdAt) : ''),
                  trailing: OrderStatusChip(status: order.status),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
