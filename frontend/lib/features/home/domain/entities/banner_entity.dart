import 'package:equatable/equatable.dart';

class BannerEntity extends Equatable {
  final String id;
  final String title;
  final String? subtitle;
  final String image;
  final String? link;
  final int sortOrder;

  const BannerEntity({
    required this.id,
    required this.title,
    this.subtitle,
    required this.image,
    this.link,
    this.sortOrder = 0,
  });

  @override
  List<Object?> get props => [id, title, image];
}
