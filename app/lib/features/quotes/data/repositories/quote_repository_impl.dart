import '../../domain/entities/quote_entity.dart';
import '../../domain/repositories/quote_repository.dart';
import '../datasources/quote_remote_datasource.dart';

class QuoteRepositoryImpl implements QuoteRepository {
  QuoteRepositoryImpl(this._dataSource);

  final QuoteRemoteDataSource _dataSource;

  @override
  Stream<List<Quote>> watchQuotesForOrder(String orderId) {
    return _dataSource.watchQuotesForOrder(orderId).map((list) => list.map((q) => q.toEntity()).toList());
  }

  @override
  Future<void> acceptQuote({
    required String orderId,
    required String customerId,
    required Quote quote,
  }) {
    return _dataSource.acceptQuote(orderId: orderId, customerId: customerId, quote: quote);
  }
}
