import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../models/cart_item.dart';

/// The one object that knows what has been added.
///
/// Every screen — the feed, the detail screen, the cart — reads this
/// controller, so removing a tour on the cart screen has already flipped the
/// button on the card behind it and dropped the app-bar badge.
///
/// The lines are written to the phone after every change, so closing the app
/// with a tour in the cart does not lose it.
class CartController extends ChangeNotifier {
  CartController() {
    _restore();
  }

  final List<CartItem> _items = <CartItem>[];

  List<CartItem> get items => List<CartItem>.unmodifiable(_items);

  /// What the badge on the app bar shows.
  int get count => _items.length;

  bool get isEmpty => _items.isEmpty;

  /// Price per person × travellers, over every line.
  double get totalPrice =>
      _items.fold(0, (double sum, CartItem item) => sum + item.total);

  String get totalLabel => '\$${totalPrice.toStringAsFixed(0)}';

  /// Whether this tour is already in the cart — what the "Add to cart"
  /// toggles read to pick their state.
  bool contains(String tourId) =>
      _items.any((CartItem item) => item.tourId == tourId);

  /// A tour cannot sit in the cart twice: adding one that is already there
  /// updates its row where it stands instead of appending a second line.
  void add(CartItem item) {
    final int at = _items.indexWhere(
      (CartItem line) => line.tourId == item.tourId,
    );
    if (at >= 0) {
      _items[at] = item;
    } else {
      _items.add(item);
    }
    _commit();
  }

  void remove(String tourId) {
    final int before = _items.length;
    _items.removeWhere((CartItem item) => item.tourId == tourId);
    if (_items.length != before) _commit();
  }

  /// "Clear All", and what signing out does: the cart belonged to that person.
  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _commit();
  }

  void _commit() {
    notifyListeners();
    LocalStore.setCartJson(
      jsonEncode(<Map<String, Object?>>[
        for (final CartItem item in _items) item.toJson(),
      ]),
    );
  }

  void _restore() {
    final String? raw = LocalStore.cartJson;
    if (raw == null) return;
    try {
      final List<dynamic> rows = jsonDecode(raw) as List<dynamic>;
      _items.addAll(
        rows.map(
          (dynamic row) => CartItem.fromJson(row as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      // A cart written by an older build is not worth a crash.
      LocalStore.setCartJson('[]');
    }
  }
}
