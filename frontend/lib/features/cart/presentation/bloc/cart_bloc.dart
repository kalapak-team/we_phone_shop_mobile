import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/cart_item_model.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final List<CartItemModel> _items = [];
  String? _couponCode;
  double _couponDiscount = 0;

  CartBloc() : super(const CartInitial()) {
    on<CartLoadRequested>(_onCartLoadRequested);
    on<CartAddItem>(_onCartAddItem);
    on<CartUpdateQuantity>(_onCartUpdateQuantity);
    on<CartRemoveItem>(_onCartRemoveItem);
    on<CartClearAll>(_onCartClearAll);
    on<CartApplyCoupon>(_onCartApplyCoupon);
    on<CartRemoveCoupon>(_onCartRemoveCoupon);
  }

  void _emitLoaded(Emitter<CartState> emit) {
    emit(
      CartLoaded(
        items: List.unmodifiable(_items),
        couponCode: _couponCode,
        couponDiscount: _couponDiscount,
      ),
    );
  }

  Future<void> _onCartLoadRequested(
    CartLoadRequested event,
    Emitter<CartState> emit,
  ) async {
    _emitLoaded(emit);
  }

  Future<void> _onCartAddItem(
    CartAddItem event,
    Emitter<CartState> emit,
  ) async {
    final existingIndex = _items.indexWhere(
      (item) =>
          item.productId == event.item.productId &&
          item.variantId == event.item.variantId,
    );

    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      _items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + event.item.quantity,
      );
    } else {
      _items.add(event.item);
    }
    _emitLoaded(emit);
  }

  Future<void> _onCartUpdateQuantity(
    CartUpdateQuantity event,
    Emitter<CartState> emit,
  ) async {
    final index = _items.indexWhere((item) => item.id == event.itemId);
    if (index >= 0) {
      if (event.quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].copyWith(quantity: event.quantity);
      }
    }
    _emitLoaded(emit);
  }

  Future<void> _onCartRemoveItem(
    CartRemoveItem event,
    Emitter<CartState> emit,
  ) async {
    _items.removeWhere((item) => item.id == event.itemId);
    _emitLoaded(emit);
  }

  Future<void> _onCartClearAll(
    CartClearAll event,
    Emitter<CartState> emit,
  ) async {
    _items.clear();
    _couponCode = null;
    _couponDiscount = 0;
    _emitLoaded(emit);
  }

  Future<void> _onCartApplyCoupon(
    CartApplyCoupon event,
    Emitter<CartState> emit,
  ) async {
    final code = event.code.toUpperCase().trim();
    // Local coupon validation
    final subtotal = _items.fold<double>(0, (sum, item) => sum + item.total);
    if (code == 'WELCOME10' && subtotal >= 50) {
      final discount = (subtotal * 0.10).clamp(0, 100);
      _couponCode = code;
      _couponDiscount = discount.toDouble();
    } else if (code == 'SAVE20' && subtotal >= 200) {
      _couponCode = code;
      _couponDiscount = 20;
    } else if (code == 'SUMMER25' && subtotal >= 100) {
      final discount = (subtotal * 0.25).clamp(0, 50);
      _couponCode = code;
      _couponDiscount = discount.toDouble();
    } else {
      emit(const CartCouponError(message: 'Invalid coupon or minimum not met'));
      _emitLoaded(emit);
      return;
    }
    _emitLoaded(emit);
  }

  Future<void> _onCartRemoveCoupon(
    CartRemoveCoupon event,
    Emitter<CartState> emit,
  ) async {
    _couponCode = null;
    _couponDiscount = 0;
    _emitLoaded(emit);
  }
}
