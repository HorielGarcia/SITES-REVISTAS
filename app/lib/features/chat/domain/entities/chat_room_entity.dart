import 'package:equatable/equatable.dart';

class ChatRoom extends Equatable {
  const ChatRoom({
    required this.id,
    required this.orderId,
    required this.customerId,
    this.professionalId,
    this.companyId,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String customerId;
  final String? professionalId;
  final String? companyId;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, orderId, customerId, professionalId, companyId];
}
