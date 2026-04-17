part of 'checkout_bloc.dart';

abstract class CheckoutEvent extends Equatable {
  const CheckoutEvent();

  @override
  List<Object?> get props => [];
}

class CheckoutSubmitted extends CheckoutEvent {
  final String addressId;
  final String paymentMethod;
  final String? shippingMethod;
  final String? notes;
  final List<CartItemModel> cartItems;

  const CheckoutSubmitted({
    required this.addressId,
    required this.paymentMethod,
    required this.cartItems,
    this.shippingMethod,
    this.notes,
  });

  @override
  List<Object?> get props => [
    addressId,
    paymentMethod,
    cartItems,
    shippingMethod,
    notes,
  ];
}

class CheckoutPaymentStatusChecked extends CheckoutEvent {
  final String orderNumber;

  const CheckoutPaymentStatusChecked({required this.orderNumber});

  @override
  List<Object?> get props => [orderNumber];
}

class CheckoutKhqrRegenerated extends CheckoutEvent {
  final String orderNumber;

  const CheckoutKhqrRegenerated({required this.orderNumber});

  @override
  List<Object?> get props => [orderNumber];
}

class CheckoutPaymentManuallyConfirmed extends CheckoutEvent {
  final String orderNumber;

  const CheckoutPaymentManuallyConfirmed({required this.orderNumber});

  @override
  List<Object?> get props => [orderNumber];
}
