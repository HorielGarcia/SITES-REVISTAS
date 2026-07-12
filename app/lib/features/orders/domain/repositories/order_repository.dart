import '../../../../core/enums.dart';
import '../entities/order_entity.dart';
import '../entities/service_image_entity.dart';

class NewOrderMedia {
  const NewOrderMedia({required this.bytes, required this.fileName, required this.mediaType});
  final List<int> bytes;
  final String fileName;
  final MediaType mediaType;
}

abstract class OrderRepository {
  /// Realtime: usado em "Meus chamados" para refletir mudanças de status
  /// assim que acontecem (nova quote, aceite, etc).
  Stream<List<Order>> watchMyOrders(String customerId);

  Future<List<Order>> fetchHistory(String customerId);

  Future<Order?> fetchById(String orderId);

  Stream<Order?> watchOrderById(String orderId);

  Future<Order> createOrder({
    required String customerId,
    required String categoryId,
    required String addressId,
    required String description,
    required UrgencyLevel urgency,
    DateTime? scheduledAt,
  });

  Future<List<ServiceImage>> uploadServiceMedia({
    required String orderId,
    required List<NewOrderMedia> media,
  });

  Future<List<ServiceImage>> fetchServiceImages(String orderId);

  Future<void> cancelOrder(String orderId);
}
