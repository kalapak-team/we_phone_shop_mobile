part of 'wishlist_bloc.dart';

abstract class WishlistState extends Equatable {
  const WishlistState();

  @override
  List<Object?> get props => [];
}

class WishlistInitial extends WishlistState {
  const WishlistInitial();
}

class WishlistLoaded extends WishlistState {
  final List<WishlistItemModel> items;

  const WishlistLoaded({required this.items});

  int get itemCount => items.length;
  bool get isEmpty => items.isEmpty;
  double get totalValue =>
      items.fold<double>(0, (sum, item) => sum + item.price);

  @override
  List<Object?> get props => [items];
}

class WishlistItemAdded extends WishlistState {
  final String productName;

  const WishlistItemAdded({required this.productName});

  @override
  List<Object?> get props => [productName];
}

class WishlistItemRemoved extends WishlistState {
  final String productName;

  const WishlistItemRemoved({required this.productName});

  @override
  List<Object?> get props => [productName];
}
