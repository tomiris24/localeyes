import 'package:equatable/equatable.dart';

import '../../models/cart_item.dart';

/// What the cart is, at one moment: the lines in it, what they cost and how
/// many there are.
///
/// Immutable — the bloc never edits [items], it emits a new state — and
/// [Equatable] compares the list by value, so a state that says the same
/// thing as the last one rebuilds nothing.
class CartState extends Equatable {
  const CartState({this.items = const <CartItem>[]});

  /// In the order the tours were added.
  final List<CartItem> items;

  /// What the badge on the app bar shows.
  int get count => items.length;

  bool get isEmpty => items.isEmpty;

  /// Price per person × travellers, over every line.
  double get totalPrice =>
      items.fold(0, (double sum, CartItem item) => sum + item.total);

  String get totalLabel => '\$${totalPrice.toStringAsFixed(0)}';

  /// Whether this tour is already in the cart — what the "Add to cart"
  /// toggles read to pick their state.
  bool contains(String tourId) =>
      items.any((CartItem item) => item.tourId == tourId);

  CartState copyWith({List<CartItem>? items}) =>
      CartState(items: items ?? this.items);

  @override
  List<Object?> get props => <Object?>[items];
}
