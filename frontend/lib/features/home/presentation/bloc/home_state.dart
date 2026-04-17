import 'package:equatable/equatable.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/entities/category_entity.dart';
import '../../../products/domain/entities/product_entity.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<BannerEntity> banners;
  final List<CategoryEntity> categories;
  final List<ProductEntity> featuredProducts;
  final List<ProductEntity> newArrivals;
  final List<ProductEntity> bestSellers;

  const HomeLoaded({
    required this.banners,
    required this.categories,
    required this.featuredProducts,
    required this.newArrivals,
    required this.bestSellers,
  });

  @override
  List<Object?> get props => [
    banners,
    categories,
    featuredProducts,
    newArrivals,
    bestSellers,
  ];
}

class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}
