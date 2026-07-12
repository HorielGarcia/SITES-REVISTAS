import '../entities/category.dart';

abstract class CategoryRepository {
  Future<List<Category>> fetchCategories();
  Future<List<Category>> fetchEmergencyCategories();
  Future<Category?> fetchById(String id);
}
