import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../cart/data/models/cart_item_model.dart';
import '../../data/datasources/checkout_remote_datasource.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  final CheckoutRemoteDataSource _dataSource;

  CheckoutBloc({required CheckoutRemoteDataSource dataSource})
    : _dataSource = dataSource,
      super(const CheckoutInitial()) {
    on<CheckoutSubmitted>(_onCheckoutSubmitted);
    on<CheckoutPaymentStatusChecked>(_onPaymentStatusChecked);
    on<CheckoutKhqrRegenerated>(_onKhqrRegenerated);
    on<CheckoutPaymentManuallyConfirmed>(_onPaymentManuallyConfirmed);
  }

  Future<void> _onCheckoutSubmitted(
    CheckoutSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    emit(const CheckoutLoading());

    try {
      // Sync local cart to server before placing order
      await _dataSource.syncCart(event.cartItems);

      final response = await _dataSource.checkout(
        addressId: event.addressId,
        paymentMethod: event.paymentMethod,
        shippingMethod: event.shippingMethod,
        notes: event.notes,
      );

      final data = response['data'];
      final order = data['order'];
      final orderNumber = order['order_number'] as String;
      final khqrData = data['khqr'] as Map<String, dynamic>?;

      emit(
        CheckoutSuccess(
          orderNumber: orderNumber,
          khqrData: khqrData,
          paymentMethod: event.paymentMethod,
        ),
      );
    } catch (e) {
      emit(CheckoutError(message: _extractError(e)));
    }
  }

  Future<void> _onPaymentStatusChecked(
    CheckoutPaymentStatusChecked event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      final response = await _dataSource.checkPaymentStatus(event.orderNumber);
      final data = response['data'];
      final paymentStatus = data['payment_status'] as String?;

      if (paymentStatus == 'paid') {
        emit(
          CheckoutPaymentConfirmed(
            orderNumber: event.orderNumber,
            transactionId: data['transaction_id'] as String?,
          ),
        );
      }
      // If still pending, state stays unchanged (UI keeps polling)
    } catch (_) {
      // Silently ignore polling errors
    }
  }

  Future<void> _onKhqrRegenerated(
    CheckoutKhqrRegenerated event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      final response = await _dataSource.generateKhqr(event.orderNumber);
      final data = response['data'] as Map<String, dynamic>;

      emit(
        CheckoutSuccess(
          orderNumber: event.orderNumber,
          khqrData: data,
          paymentMethod: 'bakong',
        ),
      );
    } catch (e) {
      emit(CheckoutError(message: _extractError(e)));
    }
  }

  Future<void> _onPaymentManuallyConfirmed(
    CheckoutPaymentManuallyConfirmed event,
    Emitter<CheckoutState> emit,
  ) async {
    try {
      await _dataSource.confirmPayment(event.orderNumber);
      emit(CheckoutPaymentConfirmed(orderNumber: event.orderNumber));
    } catch (e) {
      emit(CheckoutError(message: _extractError(e)));
    }
  }

  String _extractError(dynamic e) {
    if (e is Exception) return e.toString().replaceAll('Exception: ', '');
    return 'Something went wrong. Please try again.';
  }
}
