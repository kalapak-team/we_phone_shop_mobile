import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/wishlist_item_model.dart';

part 'wishlist_event.dart';
part 'wishlist_state.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final List<WishlistItemModel> _items = [];

  WishlistBloc() : super(const WishlistInitial()) {
    on<WishlistLoadRequested>(_onLoadRequested);
    on<WishlistToggleItem>(_onToggleItem);
    on<WishlistRemoveItem>(_onRemoveItem);
    on<WishlistClearAll>(_onClearAll);
    on<WishlistSortChanged>(_onSortChanged);
  }

  bool isWishlisted(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  void _emitLoaded(Emitter<WishlistState> emit) {
    emit(WishlistLoaded(items: List.unmodifiable(_items)));
  }

  Future<void> _onLoadRequested(
    WishlistLoadRequested event,
    Emitter<WishlistState> emit,
  ) async {
    _emitLoaded(emit);
  }

  Future<void> _onToggleItem(
    WishlistToggleItem event,
    Emitter<WishlistState> emit,
  ) async {
    final existingIndex = _items.indexWhere(
      (item) => item.productId == event.item.productId,
    );

    if (existingIndex >= 0) {
      _items.removeAt(existingIndex);
      emit(WishlistItemRemoved(productName: event.item.name));
    } else {
      _items.insert(0, event.item);
      emit(WishlistItemAdded(productName: event.item.name));
    }
    _emitLoaded(emit);
  }

  Future<void> _onRemoveItem(
    WishlistRemoveItem event,
    Emitter<WishlistState> emit,
  ) async {
    final item = _items.firstWhere(
      (item) => item.productId == event.productId,
      orElse: () => _items.first,
    );
    _items.removeWhere((item) => item.productId == event.productId);
    emit(WishlistItemRemoved(productName: item.name));
    _emitLoaded(emit);
  }

  Future<void> _onClearAll(
    WishlistClearAll event,
    Emitter<WishlistState> emit,
  ) async {
    _items.clear();
    _emitLoaded(emit);
  }

  Future<void> _onSortChanged(
    WishlistSortChanged event,
    Emitter<WishlistState> emit,
  ) async {
    switch (event.sortBy) {
      case WishlistSort.newest:
        _items.sort(
          (a, b) => (b.addedAt ?? DateTime.now()).compareTo(
            a.addedAt ?? DateTime.now(),
          ),
        );
        break;
      case WishlistSort.priceLow:
        _items.sort((a, b) => a.price.compareTo(b.price));
        break;
      case WishlistSort.priceHigh:
        _items.sort((a, b) => b.price.compareTo(a.price));
        break;
      case WishlistSort.name:
        _items.sort((a, b) => a.name.compareTo(b.name));
        break;
    }
    _emitLoaded(emit);
  }
}
