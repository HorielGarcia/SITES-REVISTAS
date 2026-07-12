import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/datasources/order_remote_datasource.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/service_image_entity.dart';
import '../../domain/repositories/order_repository.dart';

final Provider<OrderRemoteDataSource> orderRemoteDataSourceProvider = Provider<OrderRemoteDataSource>((ref) {
  return OrderRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<OrderRepository> orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(ref.watch(orderRemoteDataSourceProvider));
});

/// Todos os chamados do cliente logado, atualizados em tempo real. As telas
/// (Meus chamados / Histórico) filtram por status a partir daqui.
final StreamProvider<List<Order>> myOrdersStreamProvider = StreamProvider<List<Order>>((ref) async* {
  final profile = await ref.watch(currentProfileProvider.future);
  if (profile == null) {
    yield <Order>[];
    return;
  }
  yield* ref.watch(orderRepositoryProvider).watchMyOrders(profile.id);
});

final Provider<List<Order>> activeOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(myOrdersStreamProvider).valueOrNull ?? const <Order>[];
  return orders.where((o) => !o.status.isHistorical).toList();
});

final Provider<List<Order>> historyOrdersProvider = Provider<List<Order>>((ref) {
  final orders = ref.watch(myOrdersStreamProvider).valueOrNull ?? const <Order>[];
  return orders.where((o) => o.status.isHistorical).toList();
});

final StreamProvider.family<Order?, String> orderByIdStreamProvider =
    StreamProvider.family<Order?, String>((ref, orderId) {
  return ref.watch(orderRepositoryProvider).watchOrderById(orderId);
});

final FutureProvider.family<List<ServiceImage>, String> serviceImagesProvider =
    FutureProvider.family<List<ServiceImage>, String>((ref, orderId) {
  return ref.watch(orderRepositoryProvider).fetchServiceImages(orderId);
});

class CancelOrderController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> cancel(String orderId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(orderRepositoryProvider).cancelOrder(orderId));
  }
}

final AsyncNotifierProvider<CancelOrderController, void> cancelOrderControllerProvider =
    AsyncNotifierProvider<CancelOrderController, void>(CancelOrderController.new);
