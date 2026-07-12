import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/payment_remote_datasource.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/repositories/payment_repository.dart';

final Provider<PaymentRemoteDataSource> paymentRemoteDataSourceProvider = Provider<PaymentRemoteDataSource>((ref) {
  return PaymentRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<PaymentRepository> paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(ref.watch(paymentRemoteDataSourceProvider));
});

final FutureProvider.family<Payment?, String> paymentForOrderProvider =
    FutureProvider.family<Payment?, String>((ref, orderId) {
  return ref.watch(paymentRepositoryProvider).fetchForOrder(orderId);
});

class InitiatePaymentController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> pay({
    required String orderId,
    required String quoteId,
    required num amount,
    required PaymentMethod method,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(paymentRepositoryProvider).initiatePayment(
            orderId: orderId,
            quoteId: quoteId,
            amount: amount,
            method: method,
          ),
    );
  }
}

final AsyncNotifierProvider<InitiatePaymentController, void> initiatePaymentControllerProvider =
    AsyncNotifierProvider<InitiatePaymentController, void>(InitiatePaymentController.new);
