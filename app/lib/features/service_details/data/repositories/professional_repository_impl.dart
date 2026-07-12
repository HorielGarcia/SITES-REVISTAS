import '../../domain/entities/professional.dart';
import '../../domain/repositories/professional_repository.dart';
import '../datasources/professional_remote_datasource.dart';

class ProfessionalRepositoryImpl implements ProfessionalRepository {
  ProfessionalRepositoryImpl(this._dataSource);

  final ProfessionalRemoteDataSource _dataSource;

  @override
  Future<List<Professional>> fetchTopRated({int limit = 10}) async {
    final professionals = await _dataSource.fetchTopRated(limit: limit);
    return professionals.map((p) => p.toEntity()).toList();
  }

  @override
  Future<List<Professional>> fetchByCategory(String categoryId, {int limit = 20}) async {
    final professionals = await _dataSource.fetchByCategory(categoryId, limit: limit);
    return professionals.map((p) => p.toEntity()).toList();
  }

  @override
  Future<List<Professional>> search(String query) async {
    final professionals = await _dataSource.search(query);
    return professionals.map((p) => p.toEntity()).toList();
  }

  @override
  Future<Professional?> fetchById(String profileId) async {
    final professional = await _dataSource.fetchById(profileId);
    return professional?.toEntity();
  }
}
