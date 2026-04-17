import '../../domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.name,
    required super.slug,
    super.description,
    required super.price,
    super.originalPrice,
    required super.stockQuantity,
    super.thumbnail,
    super.images,
    super.brandName,
    super.categoryName,
    super.rating,
    super.reviewCount,
    super.isFeatured,
    super.isActive,
    super.specs,
    super.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      price: double.tryParse(json['price'].toString()) ?? 0,
      originalPrice: json['original_price'] != null
          ? double.tryParse(json['original_price'].toString())
          : null,
      stockQuantity: json['stock_quantity'] ?? 0,
      thumbnail: json['thumbnail'],
      images:
          (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      brandName: json['brand_name'] ?? json['brand']?['name'],
      categoryName: json['category_name'] ?? json['category']?['name'],
      rating: double.tryParse(json['rating'].toString()) ?? 0,
      reviewCount: json['review_count'] ?? 0,
      isFeatured: json['is_featured'] ?? false,
      isActive: json['is_active'] ?? true,
      specs: json['specs'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'price': price,
      'original_price': originalPrice,
      'stock_quantity': stockQuantity,
      'thumbnail': thumbnail,
      'images': images,
      'brand_name': brandName,
      'category_name': categoryName,
      'rating': rating,
      'review_count': reviewCount,
      'is_featured': isFeatured,
      'is_active': isActive,
      'specs': specs,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
