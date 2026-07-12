import 'package:equatable/equatable.dart';

class Category extends Equatable {
  const Category({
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

  @override
  List<Object?> get props => [id, name, slug, icon, isEmergency, sortOrder, isActive];
}
