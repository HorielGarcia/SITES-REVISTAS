import '../../../../core/enums.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/service_image_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  OrderRepositoryImpl(this._dataSource);

  final OrderRemoteDataSource _dataSource;

  @override
  Stream<List<Order>> watchMyOrders(String customerId) {
    return _dataSource.watchMyOrders(customerId).map((list) => list.map((o) => o.toEntity()).toList());
  }

  @override
  Stream<Order?> watchOrderById(String orderId) {
    return _dataSource.watchOrderById(orderId).map((dto) => dto?.toEntity());
  }

  @override
  Future<List<Order>> fetchHistory(String customerId) async {
    final orders = await _dataSource.fetchHistory(customerId);
    return orders.map((o) => o.toEntity()).toList();
  }

  @override
  Future<Order?> fetchById(String orderId) async {
    final order = await _dataSource.fetchById(orderId);
    return order?.toEntity();
  }

  @override
  Future<Order> createOrder({
    required String customerId,
    required String categoryId,
    required String addressId,
    required String description,
    required UrgencyLevel urgency,
    DateTime? scheduledAt,
  }) async {
    final created = await _dataSource.createOrder(
      customerId: customerId,
      categoryId: categoryId,
      addressId: addressId,
      description: description,
      urgency: urgency.toDb,
      scheduledAt: scheduledAt,
    );
    return created.toEntity();
  }

  @override
  Future<List<ServiceImage>> uploadServiceMedia({
    required String orderId,
    required List<NewOrderMedia> media,
  }) async {
    final uploaded = await _dataSource.uploadServiceMedia(orderId: orderId, media: media);
    return uploaded.map((i) => i.toEntity()).toList();
  }

  @override
  Future<List<ServiceImage>> fetchServiceImages(String orderId) async {
    final images = await _dataSource.fetchServiceImages(orderId);
    return images.map((i) => i.toEntity()).toList();
  }

  @override
  Future<void> cancelOrder(String orderId) {
    return _dataSource.cancelOrder(orderId);
  }
}
