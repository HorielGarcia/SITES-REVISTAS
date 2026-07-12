import '../../domain/entities/category.dart';

class CategoryDto {
  const CategoryDto({
    required this.id,
    required this.name,
    required this.slug,
    required this.icon,
    this.description,
    this.isEmergency = false,
    this.sortOrder = 0,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String slug;
  final String icon;
  final String? description;
  final bool isEmergency;
  final int sortOrder;
  final bool isActive;

  factory CategoryDto.fromJson(Map<String, dynamic> json) {
    return CategoryDto(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      description: json['description'] as String?,
      isEmergency: json['is_emergency'] as bool? ?? false,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Category toEntity() {
    return Category(
      id: id,
      name: name,
      slug: slug,
      icon: icon,
      description: description,
      isEmergency: isEmergency,
      sortOrder: sortOrder,
      isActive: isActive,
    );
  }
}
