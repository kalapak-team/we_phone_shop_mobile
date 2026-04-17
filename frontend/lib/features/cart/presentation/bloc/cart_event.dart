part of 'cart_bloc.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartLoadRequested extends CartEvent {
  const CartLoadRequested();
}

class CartAddItem extends CartEvent {
  final CartItemModel item;

  const CartAddItem({required this.item});

  @override
  List<Object?> get props => [item];
}

class CartUpdateQuantity extends CartEvent {
  final String itemId;
  final int quantity;

  const CartUpdateQuantity({required this.itemId, required this.quantity});

  @override
  List<Object?> get props => [itemId, quantity];
}

class CartRemoveItem extends CartEvent {
  final String itemId;

  const CartRemoveItem({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}

class CartClearAll extends CartEvent {
  const CartClearAll();
}

class CartApplyCoupon extends CartEvent {
  final String code;

  const CartApplyCoupon({required this.code});

  @override
  List<Object?> get props => [code];
}

class CartRemoveCoupon extends CartEvent {
  const CartRemoveCoupon();
}
