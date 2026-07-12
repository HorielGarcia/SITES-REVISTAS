import '../../../../core/enums.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_datasource.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  PaymentRepositoryImpl(this._dataSource);

  final PaymentRemoteDataSource _dataSource;

  @override
  Future<Payment?> fetchForOrder(String orderId) async {
    final payment = await _dataSource.fetchForOrder(orderId);
    return payment?.toEntity();
  }

  @override
  Future<void> initiatePayment({
    required String orderId,
    required String quoteId,
    required num amount,
    required PaymentMethod method,
  }) async {
    // Nenhuma chamada a gateway é feita nesta fase — ver PaymentNotAvailableException.
    throw const PaymentNotAvailableException();
  }
}
