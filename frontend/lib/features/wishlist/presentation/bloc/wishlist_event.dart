part of 'wishlist_bloc.dart';

abstract class WishlistEvent extends Equatable {
  const WishlistEvent();

  @override
  List<Object?> get props => [];
}

class WishlistLoadRequested extends WishlistEvent {
  const WishlistLoadRequested();
}

class WishlistToggleItem extends WishlistEvent {
  final WishlistItemModel item;

  const WishlistToggleItem({required this.item});

  @override
  List<Object?> get props => [item];
}

class WishlistRemoveItem extends WishlistEvent {
  final String productId;

  const WishlistRemoveItem({required this.productId});

  @override
  List<Object?> get props => [productId];
}

class WishlistClearAll extends WishlistEvent {
  const WishlistClearAll();
}

enum WishlistSort { newest, priceLow, priceHigh, name }

class WishlistSortChanged extends WishlistEvent {
  final WishlistSort sortBy;

  const WishlistSortChanged({required this.sortBy});

  @override
  List<Object?> get props => [sortBy];
}
