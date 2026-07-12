import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/professional_remote_datasource.dart';
import '../../data/repositories/professional_repository_impl.dart';
import '../../domain/entities/professional.dart';
import '../../domain/repositories/professional_repository.dart';

final Provider<ProfessionalRemoteDataSource> professionalRemoteDataSourceProvider =
    Provider<ProfessionalRemoteDataSource>((ref) {
  return ProfessionalRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<ProfessionalRepository> professionalRepositoryProvider = Provider<ProfessionalRepository>((ref) {
  return ProfessionalRepositoryImpl(ref.watch(professionalRemoteDataSourceProvider));
});

final FutureProvider<List<Professional>> nearbyProfessionalsProvider = FutureProvider<List<Professional>>((ref) {
  return ref.watch(professionalRepositoryProvider).fetchTopRated(limit: 8);
});

final FutureProvider<List<Professional>> topRatedProfessionalsProvider = FutureProvider<List<Professional>>((ref) {
  return ref.watch(professionalRepositoryProvider).fetchTopRated(limit: 12);
});

final FutureProvider.family<List<Professional>, String> professionalsByCategoryProvider =
    FutureProvider.family<List<Professional>, String>((ref, categoryId) {
  return ref.watch(professionalRepositoryProvider).fetchByCategory(categoryId);
});

final FutureProvider.family<List<Professional>, String> searchProfessionalsProvider =
    FutureProvider.family<List<Professional>, String>((ref, query) {
  if (query.trim().isEmpty) return Future.value(const []);
  return ref.watch(professionalRepositoryProvider).search(query.trim());
});

final FutureProvider.family<Professional?, String> professionalByIdProvider =
    FutureProvider.family<Professional?, String>((ref, profileId) {
  return ref.watch(professionalRepositoryProvider).fetchById(profileId);
});
