import 'package:equatable/equatable.dart';

class WishlistItemModel extends Equatable {
  final String id;
  final String productId;
  final String name;
  final String slug;
  final String? thumbnail;
  final double price;
  final double? originalPrice;
  final int stockQuantity;
  final String? brandName;
  final String? categoryName;
  final double rating;
  final int reviewCount;
  final DateTime? addedAt;

  const WishlistItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.slug,
    this.thumbnail,
    required this.price,
    this.originalPrice,
    this.stockQuantity = 99,
    this.brandName,
    this.categoryName,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.addedAt,
  });

  bool get isOnSale => originalPrice != null && originalPrice! > price;
  bool get isInStock => stockQuantity > 0;
  double get discountPercent =>
      isOnSale ? ((originalPrice! - price) / originalPrice! * 100) : 0;

  @override
  List<Object?> get props => [id, productId];
}
