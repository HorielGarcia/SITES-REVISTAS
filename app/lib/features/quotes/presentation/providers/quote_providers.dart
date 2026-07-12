import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/quote_remote_datasource.dart';
import '../../data/repositories/quote_repository_impl.dart';
import '../../domain/entities/quote_entity.dart';
import '../../domain/repositories/quote_repository.dart';

final Provider<QuoteRemoteDataSource> quoteRemoteDataSourceProvider = Provider<QuoteRemoteDataSource>((ref) {
  return QuoteRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<QuoteRepository> quoteRepositoryProvider = Provider<QuoteRepository>((ref) {
  return QuoteRepositoryImpl(ref.watch(quoteRemoteDataSourceProvider));
});

final StreamProvider.family<List<Quote>, String> quotesForOrderProvider =
    StreamProvider.family<List<Quote>, String>((ref, orderId) {
  return ref.watch(quoteRepositoryProvider).watchQuotesForOrder(orderId);
});

class AcceptQuoteController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> accept({required String orderId, required String customerId, required Quote quote}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(quoteRepositoryProvider).acceptQuote(orderId: orderId, customerId: customerId, quote: quote),
    );
    return !state.hasError;
  }
}

final AsyncNotifierProvider<AcceptQuoteController, void> acceptQuoteControllerProvider =
    AsyncNotifierProvider<AcceptQuoteController, void>(AcceptQuoteController.new);
