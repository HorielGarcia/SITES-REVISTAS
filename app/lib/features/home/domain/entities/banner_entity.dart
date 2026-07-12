import 'package:equatable/equatable.dart';

class AppBanner extends Equatable {
  const AppBanner({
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

  @override
  List<Object?> get props => [id, title, imageUrl, link, sortOrder];
}
