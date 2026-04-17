import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final double price;
  final double? originalPrice;
  final int stockQuantity;
  final String? thumbnail;
  final List<String> images;
  final String? brandName;
  final String? categoryName;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final Map<String, dynamic>? specs;
  final DateTime? createdAt;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.price,
    this.originalPrice,
    required this.stockQuantity,
    this.thumbnail,
    this.images = const [],
    this.brandName,
    this.categoryName,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isActive = true,
    this.specs,
    this.createdAt,
  });

  bool get isOnSale => originalPrice != null && originalPrice! > price;
  bool get isInStock => stockQuantity > 0;
  double get discountPercent =>
      isOnSale ? ((originalPrice! - price) / originalPrice! * 100) : 0;

  @override
  List<Object?> get props => [id, name, slug, price, stockQuantity];
}
