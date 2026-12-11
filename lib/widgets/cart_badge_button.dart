import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/cart_controller.dart';

/// The round cart button in the feed's app bar, with the live counter on it.
///
/// It reads [CartController] itself instead of taking the count as a
/// parameter, so no screen has to pass the number down. `select` narrows the
/// subscription to the number: a date or a group size changing rebuilds
/// nothing here.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final int count = context.select<CartController, int>(
      (CartController cart) => cart.count,
    );
    return _button(context, count);
  }

  Widget _button(BuildContext context, int count) {
    return Material(
      color: context.palette.surfaceHigh,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Icon(
                Icons.shopping_bag_outlined,
                size: 22,
                color: context.palette.ink,
              ),
              // No badge at all on an empty cart — an empty circle would read
              // as "zero somethings" instead of "nothing yet".
              if (count > 0)
                Positioned(
                  top: 9,
                  right: 8,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 16),
                    height: 16,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: context.palette.brandDeep,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
