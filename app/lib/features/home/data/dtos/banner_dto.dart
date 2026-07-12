import '../../domain/entities/banner_entity.dart';

class BannerDto {
  const BannerDto({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.link,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String title;
  final String imageUrl;
  final String? link;
  final int sortOrder;
  final bool isActive;

  factory BannerDto.fromJson(Map<String, dynamic> json) {
    return BannerDto(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      link: json['link'] as String?,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  AppBanner toEntity() {
    return AppBanner(id: id, title: title, imageUrl: imageUrl, link: link, sortOrder: sortOrder, isActive: isActive);
  }
}
