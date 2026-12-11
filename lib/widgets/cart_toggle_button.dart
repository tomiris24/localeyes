import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/cart_item.dart';
import '../models/tour.dart';
import '../providers/cart_controller.dart';

/// The "Add to cart" toggle that sits on every tour card.
///
/// It has no `bool` of its own: whether it reads "Add to cart" or "In cart"
/// comes straight from [CartController]. That is why deleting a tour on the cart
/// screen flips this button back by itself — there is no second copy of the
/// truth to keep in sync.
///
/// It is styled quietly on purpose. The button shares its row with the price,
/// and the price is what should carry the weight there, so this is a tint and
/// a word rather than a solid block with an icon in it.
class CartToggleButton extends StatelessWidget {
  const CartToggleButton({super.key, required this.tour});

  final Tour tour;

  static const Size _size = Size(0, 38);
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
  );
  static const TextStyle _label = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
  );

  @override
  Widget build(BuildContext context) {
    // `select` narrows the subscription to one boolean: this button rebuilds
    // when *its* tour goes in or out of the cart, and sits still when another
    // card changes.
    final bool inCart = context.select<CartController, bool>(
      (CartController cart) => cart.contains(tour.id),
    );
    return _toggle(context, inCart: inCart);
  }

  Widget _toggle(BuildContext context, {required bool inCart}) {
    void onPressed() {
      // `read`, not `watch`: a tap only calls a method on the store.
      final CartController cart = context.read<CartController>();
      if (inCart) {
        cart.remove(tour.id);
      } else {
        cart.add(CartItem.quick(tour));
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            duration: const Duration(milliseconds: 1400),
            content: Text(
              inCart
                  ? '${tour.title} removed from cart'
                  : '${tour.title} added to cart',
            ),
          ),
        );
    }

    // Only size and colour are overridden; the pill shape and the rest keep
    // coming from the button themes, so these cannot drift from the brand.
    if (inCart) {
      return OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: context.palette.inkMuted,
          minimumSize: _size,
          padding: _padding,
          textStyle: _label,
        ),
        child: const Text('In cart'),
      );
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: context.palette.brand.withValues(alpha: 0.08),
        foregroundColor: context.palette.brand,
        minimumSize: _size,
        padding: _padding,
        textStyle: _label,
      ),
      child: const Text('Add to cart'),
    );
  }
}
