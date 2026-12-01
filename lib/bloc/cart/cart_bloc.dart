import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/cart_item.dart';
import 'cart_event.dart';
import 'cart_state.dart';

export 'cart_event.dart';
export 'cart_state.dart';

/// The one object that knows what has been added.
///
/// Every screen — the feed, the detail screen, the cart — reads this bloc and
/// dispatches events to it, so removing a tour on the cart screen has already
/// flipped the button on the card behind it and dropped the app-bar badge.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddTourEvent>(_onAdd);
    on<RemoveTourEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  /// A tour cannot sit in the cart twice: adding one that is already there
  /// updates its row where it stands instead of appending a second line.
  void _onAdd(AddTourEvent event, Emitter<CartState> emit) {
    final List<CartItem> items = List<CartItem>.of(state.items);
    final int at = items.indexWhere(
      (CartItem item) => item.tourId == event.item.tourId,
    );
    if (at >= 0) {
      items[at] = event.item;
    } else {
      items.add(event.item);
    }
    emit(CartState(items: items));
  }

  void _onRemove(RemoveTourEvent event, Emitter<CartState> emit) {
    final List<CartItem> items = state.items
        .where((CartItem item) => item.tourId != event.tourId)
        .toList();
    if (items.length == state.items.length) return;
    emit(CartState(items: items));
  }

  /// "Clear All". An already empty cart emits nothing, so no screen rebuilds
  /// for a tap that changed nothing.
  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    if (state.isEmpty) return;
    emit(const CartState());
  }
}
