import 'package:equatable/equatable.dart';

class CartItemModel extends Equatable {
  final String id;
  final String productId;
  final String? variantId;
  final String name;
  final String? variantName;
  final String? thumbnail;
  final double price;
  final double? originalPrice;
  final int quantity;
  final int stockQuantity;
  final String? brandName;
  final String? color;
  final String? storage;

  const CartItemModel({
    required this.id,
    required this.productId,
    this.variantId,
    required this.name,
    this.variantName,
    this.thumbnail,
    required this.price,
    this.originalPrice,
    required this.quantity,
    this.stockQuantity = 99,
    this.brandName,
    this.color,
    this.storage,
  });

  double get total => price * quantity;
  bool get isOnSale => originalPrice != null && originalPrice! > price;
  double get discountPercent =>
      isOnSale ? ((originalPrice! - price) / originalPrice! * 100) : 0;

  CartItemModel copyWith({
    String? id,
    String? productId,
    String? variantId,
    String? name,
    String? variantName,
    String? thumbnail,
    double? price,
    double? originalPrice,
    int? quantity,
    int? stockQuantity,
    String? brandName,
    String? color,
    String? storage,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      name: name ?? this.name,
      variantName: variantName ?? this.variantName,
      thumbnail: thumbnail ?? this.thumbnail,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      quantity: quantity ?? this.quantity,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      brandName: brandName ?? this.brandName,
      color: color ?? this.color,
      storage: storage ?? this.storage,
    );
  }

  @override
  List<Object?> get props => [id, productId, variantId, quantity];
}
