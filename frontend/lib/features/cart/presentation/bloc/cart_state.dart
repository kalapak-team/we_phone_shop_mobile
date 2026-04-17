part of 'cart_bloc.dart';

abstract class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartLoaded extends CartState {
  final List<CartItemModel> items;
  final String? couponCode;
  final double couponDiscount;

  const CartLoaded({
    required this.items,
    this.couponCode,
    this.couponDiscount = 0,
  });

  int get itemCount => items.fold<int>(0, (sum, item) => sum + item.quantity);
  double get subtotal => items.fold<double>(0, (sum, item) => sum + item.total);
  double get total => (subtotal - couponDiscount).clamp(0, double.infinity);
  bool get hasCoupon => couponCode != null;
  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items, couponCode, couponDiscount];
}

class CartError extends CartState {
  final String message;

  const CartError({required this.message});

  @override
  List<Object?> get props => [message];
}

class CartCouponError extends CartState {
  final String message;

  const CartCouponError({required this.message});

  @override
  List<Object?> get props => [message];
}
