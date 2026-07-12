import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/category_remote_datasource.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

final Provider<CategoryRemoteDataSource> categoryRemoteDataSourceProvider =
    Provider<CategoryRemoteDataSource>((ref) {
  return CategoryRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<CategoryRepository> categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.watch(categoryRemoteDataSourceProvider));
});

final FutureProvider<List<Category>> categoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).fetchCategories();
});

final FutureProvider<List<Category>> emergencyCategoriesProvider = FutureProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).fetchEmergencyCategories();
});

final FutureProvider.family<Category?, String> categoryByIdProvider =
    FutureProvider.family<Category?, String>((ref, id) {
  return ref.watch(categoryRepositoryProvider).fetchById(id);
});
