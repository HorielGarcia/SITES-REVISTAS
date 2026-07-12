import '../../domain/entities/banner_entity.dart';
import '../../domain/repositories/banner_repository.dart';
import '../datasources/home_remote_datasource.dart';

class BannerRepositoryImpl implements BannerRepository {
  BannerRepositoryImpl(this._dataSource);

  final HomeRemoteDataSource _dataSource;

  @override
  Future<List<AppBanner>> fetchActiveBanners() async {
    final banners = await _dataSource.fetchActiveBanners();
    return banners.map((b) => b.toEntity()).toList();
  }
}
