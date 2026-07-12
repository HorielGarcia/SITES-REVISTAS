import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/supabase_provider.dart';
import '../../data/datasources/home_remote_datasource.dart';
import '../../data/repositories/banner_repository_impl.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/repositories/banner_repository.dart';

final Provider<HomeRemoteDataSource> homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSource(ref.watch(supabaseClientProvider));
});

final Provider<BannerRepository> bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepositoryImpl(ref.watch(homeRemoteDataSourceProvider));
});

final FutureProvider<List<AppBanner>> activeBannersProvider = FutureProvider<List<AppBanner>>((ref) {
  return ref.watch(bannerRepositoryProvider).fetchActiveBanners();
});
