import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../domain/repositories/order_repository.dart';
import '../dtos/order_dto.dart';
import '../dtos/service_image_dto.dart';

const String _orderSelect = '*, categories(name)';
const Uuid _uuid = Uuid();

class OrderRemoteDataSource {
  OrderRemoteDataSource(this._client);

  final SupabaseClient _client;

  Stream<List<OrderDto>> watchMyOrders(String customerId) {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('customer_id', customerId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(OrderDto.fromJson).toList());
  }

  Stream<OrderDto?> watchOrderById(String orderId) {
    return _client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .map((rows) => rows.isEmpty ? null : OrderDto.fromJson(rows.first));
  }

  Future<List<OrderDto>> fetchHistory(String customerId) async {
    final List<Map<String, dynamic>> rows = await _client
        .from('orders')
        .select(_orderSelect)
        .eq('customer_id', customerId)
        .inFilter('status', ['completed', 'cancelled'])
        .order('created_at', ascending: false);
    return rows.map(OrderDto.fromJson).toList();
  }

  Future<OrderDto?> fetchById(String orderId) async {
    final Map<String, dynamic>? row =
        await _client.from('orders').select(_orderSelect).eq('id', orderId).maybeSingle();
    if (row == null) return null;
    return OrderDto.fromJson(row);
  }

  Future<OrderDto> createOrder({
    required String customerId,
    required String categoryId,
    required String addressId,
    required String description,
    required String urgency,
    DateTime? scheduledAt,
  }) async {
    final Map<String, dynamic> row = await _client
        .from('orders')
        .insert({
          'customer_id': customerId,
          'category_id': categoryId,
          'address_id': addressId,
          'description': description,
          'urgency': urgency,
          'status': 'pending',
          if (scheduledAt != null) 'scheduled_at': scheduledAt.toIso8601String(),
        })
        .select(_orderSelect)
        .single();
    return OrderDto.fromJson(row);
  }

  // `service-media` é um bucket privado (contrato de schema): guardamos o
  // *caminho* do objeto na coluna `url` e resolvemos uma signed URL sempre
  // que a mídia precisa ser exibida, em vez de expor um link público fixo.
  static const int _signedUrlExpirySeconds = 3600;

  Future<List<ServiceImageDto>> uploadServiceMedia({
    required String orderId,
    required List<NewOrderMedia> media,
  }) async {
    final List<ServiceImageDto> uploaded = [];
    for (final NewOrderMedia item in media) {
      final String extension = item.fileName.contains('.') ? item.fileName.split('.').last : 'jpg';
      final String path = '$orderId/${_uuid.v4()}.$extension';
      await _client.storage.from('service-media').uploadBinary(
            path,
            Uint8List.fromList(item.bytes),
            fileOptions: FileOptions(
              contentType: item.mediaType.toDb == 'video' ? 'video/mp4' : 'image/jpeg',
              upsert: false,
            ),
          );
      final Map<String, dynamic> row = await _client
          .from('service_images')
          .insert({
            'order_id': orderId,
            'url': path,
            'media_type': item.mediaType.toDb,
          })
          .select()
          .single();
      final ServiceImageDto dto = ServiceImageDto.fromJson(row);
      uploaded.add(await _withSignedUrl(dto));
    }
    return uploaded;
  }

  Future<List<ServiceImageDto>> fetchServiceImages(String orderId) async {
    final List<Map<String, dynamic>> rows =
        await _client.from('service_images').select().eq('order_id', orderId).order('created_at');
    final List<ServiceImageDto> images = rows.map(ServiceImageDto.fromJson).toList();
    final List<ServiceImageDto> resolved = [];
    for (final ServiceImageDto image in images) {
      resolved.add(await _withSignedUrl(image));
    }
    return resolved;
  }

  Future<ServiceImageDto> _withSignedUrl(ServiceImageDto dto) async {
    final String signedUrl = await _client.storage
        .from('service-media')
        .createSignedUrl(dto.url, _signedUrlExpirySeconds);
    return ServiceImageDto(
      id: dto.id,
      orderId: dto.orderId,
      url: signedUrl,
      mediaType: dto.mediaType,
      aiAnalysis: dto.aiAnalysis,
      createdAt: dto.createdAt,
    );
  }

  Future<void> cancelOrder(String orderId) async {
    await _client.from('orders').update({'status': 'cancelled'}).eq('id', orderId);
  }
}
