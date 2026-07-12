import '../../../../core/enums.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  ReviewRepositoryImpl(this._dataSource);

  final ReviewRemoteDataSource _dataSource;

  @override
  Future<Review?> fetchForOrder(String orderId) async {
    final review = await _dataSource.fetchForOrder(orderId);
    return review?.toEntity();
  }

  @override
  Future<Review> createReview({
    required String orderId,
    required String customerId,
    required ProviderKind providerKind,
    String? professionalId,
    String? companyId,
    required int rating,
    String? comment,
  }) async {
    final review = await _dataSource.createReview(
      orderId: orderId,
      customerId: customerId,
      providerKind: providerKind.toDb,
      professionalId: professionalId,
      companyId: companyId,
      rating: rating,
      comment: comment,
    );
    return review.toEntity();
  }
}
