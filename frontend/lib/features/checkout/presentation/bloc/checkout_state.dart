part of 'checkout_bloc.dart';

abstract class CheckoutState extends Equatable {
  const CheckoutState();

  @override
  List<Object?> get props => [];
}

class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

class CheckoutLoading extends CheckoutState {
  const CheckoutLoading();
}

class CheckoutSuccess extends CheckoutState {
  final String orderNumber;
  final Map<String, dynamic>? khqrData;
  final String paymentMethod;

  const CheckoutSuccess({
    required this.orderNumber,
    this.khqrData,
    required this.paymentMethod,
  });

  @override
  List<Object?> get props => [orderNumber, khqrData, paymentMethod];
}

class CheckoutPaymentConfirmed extends CheckoutState {
  final String orderNumber;
  final String? transactionId;

  const CheckoutPaymentConfirmed({
    required this.orderNumber,
    this.transactionId,
  });

  @override
  List<Object?> get props => [orderNumber, transactionId];
}

class CheckoutError extends CheckoutState {
  final String message;

  const CheckoutError({required this.message});

  @override
  List<Object?> get props => [message];
}
