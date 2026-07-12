import '../../../../core/enums.dart';
import '../entities/review_entity.dart';

abstract class ReviewRepository {
  Future<Review?> fetchForOrder(String orderId);

  Future<Review> createReview({
    required String orderId,
    required String customerId,
    required ProviderKind providerKind,
    String? professionalId,
    String? companyId,
    required int rating,
    String? comment,
  });
}
