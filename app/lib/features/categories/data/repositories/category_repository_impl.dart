import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';
import '../datasources/category_remote_datasource.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._dataSource);

  final CategoryRemoteDataSource _dataSource;

  @override
  Future<List<Category>> fetchCategories() async {
    final categories = await _dataSource.fetchCategories();
    return categories.map((c) => c.toEntity()).toList();
  }

  @override
  Future<List<Category>> fetchEmergencyCategories() async {
    final categories = await _dataSource.fetchEmergencyCategories();
    return categories.map((c) => c.toEntity()).toList();
  }

  @override
  Future<Category?> fetchById(String id) async {
    final category = await _dataSource.fetchById(id);
    return category?.toEntity();
  }
}
