import '../entities/banner_entity.dart';

abstract class BannerRepository {
  Future<List<AppBanner>> fetchActiveBanners();
}
