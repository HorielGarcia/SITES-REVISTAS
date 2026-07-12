import 'package:equatable/equatable.dart';

import '../../../../core/enums.dart';

class Review extends Equatable {
  const Review({
    required this.id,
    required this.orderId,
    required this.customerId,
    required this.providerKind,
    this.professionalId,
    this.companyId,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  final String id;
  final String orderId;
  final String customerId;
  final ProviderKind providerKind;
  final String? professionalId;
  final String? companyId;
  final int rating;
  final String? comment;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, orderId, rating, comment];
}
