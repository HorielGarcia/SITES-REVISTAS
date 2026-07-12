import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/review_remote_datasource.dart';
import '../../data/repositories/review_repository_impl.dart';
import '../../domain/entities/review_entity.dart';
import '../../domain/repositories/review_repository.dart';

final Provider<ReviewRemoteDataSource> reviewRemoteDataSourceProvider = Provider<ReviewRemoteDataSource>((ref) {
  return ReviewRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<ReviewRepository> reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepositoryImpl(ref.watch(reviewRemoteDataSourceProvider));
});

final FutureProvider.family<Review?, String> reviewForOrderProvider =
    FutureProvider.family<Review?, String>((ref, orderId) {
  return ref.watch(reviewRepositoryProvider).fetchForOrder(orderId);
});

class CreateReviewController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> submit({
    required String orderId,
    required String customerId,
    required ProviderKind providerKind,
    String? professionalId,
    String? companyId,
    required int rating,
    String? comment,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(reviewRepositoryProvider).createReview(
          orderId: orderId,
          customerId: customerId,
          providerKind: providerKind,
          professionalId: professionalId,
          companyId: companyId,
          rating: rating,
          comment: comment,
        ));
    if (!state.hasError) {
      ref.invalidate(reviewForOrderProvider(orderId));
    }
    return !state.hasError;
  }
}

final AsyncNotifierProvider<CreateReviewController, void> createReviewControllerProvider =
    AsyncNotifierProvider<CreateReviewController, void>(CreateReviewController.new);
