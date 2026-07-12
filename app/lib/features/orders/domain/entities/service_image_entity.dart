import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

class ServiceImage extends Equatable {
  const ServiceImage({
    required this.id,
    required this.orderId,
    required this.url,
    required this.mediaType,
    this.aiAnalysis,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String url;
  final MediaType mediaType;

  /// Fica nulo nesta fase (análise de IA é feature futura).
  final Map<String, dynamic>? aiAnalysis;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, orderId, url, mediaType];
}
