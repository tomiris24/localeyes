import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/cart/cart_bloc.dart';
import '../core/app_theme.dart';
import '../data/analytics.dart';
import '../data/api_client.dart';
import '../data/localeyes_api.dart';
import '../models/booking.dart';
import '../models/cart_item.dart';
import '../widgets/booking_bar.dart';
import '../widgets/empty_state.dart';

/// Screen 2 of the cart: everything that was added, a delete button on every
/// row, the total, and "Clear All".
///
/// Nothing here is copied into local state. The screen renders [CartState]
/// and sends events back, so a change made here is already true on the feed
/// behind it — the badge and the "Add to cart" buttons follow without being
/// told.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The whole screen depends on the cart, so there is nothing to gain from
    // a narrower `buildWhen` here.
    return BlocBuilder<CartBloc, CartState>(
      builder: (BuildContext context, CartState cart) => _screen(context, cart),
    );
  }

  Widget _screen(BuildContext context, CartState cart) {
    final List<CartItem> items = cart.items;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your cart'),
        actions: <Widget>[
          // Only offered when there is something to clear.
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => _clearAll(context, cart),
              child: const Text('Clear All'),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message:
                  'Add a tour straight from the feed, or open one to choose '
                  'the date and the number of travellers first.',
              actionLabel: 'Back to tours',
              onAction: () => Navigator.of(context).maybePop(),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (BuildContext context, int index) {
                    final CartItem item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: AppRadius.cardAll,
                        border: Border.all(color: context.palette.line),
                      ),
                      child: Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              item.tour.image,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.tour.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.date} · ${item.guests} '
                                  '${item.guests == 1 ? "traveller" : "travellers"}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${item.total.toStringAsFixed(0)}',
                                  style: text.titleSmall?.copyWith(
                                    color: context.palette.brand,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove ${item.tour.title}',
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: context.palette.inkMuted,
                            ),
                            // `read`: a callback only dispatches, it does
                            // not need a subscription of its own.
                            onPressed: () => context.read<CartBloc>().add(
                              RemoveTourEvent(item.tourId),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : BookingBar(
              // The total comes from the state: the screen shows a number
              // it never calculates itself.
              total: cart.totalPrice,
              caption:
                  '${items.length} '
                  '${items.length == 1 ? "tour" : "tours"} · deposit 20%',
              label: 'Request to book',
              icon: Icons.lock_outline_rounded,
              onPressed: () => _requestBooking(context, cart),
            ),
    );
  }

  /// Sends one booking request per tour in the cart. The server reads the
  /// price off the tour, so the phone cannot name its own; the cart is only
  /// emptied once the requests are actually recorded.
  Future<void> _requestBooking(BuildContext context, CartState cart) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final CartBloc bloc = context.read<CartBloc>();

    try {
      final List<Booking> sent = await LocalEyesApi().requestBookings(
        <Map<String, Object?>>[
          for (final CartItem item in cart.items)
            <String, Object?>{
              'tourId': item.tourId,
              'date': item.date,
              'guests': item.guests,
            },
        ],
      );
      Analytics.track('booking_requested', <String, String>{
        'tours': sent.length.toString(),
      });
      bloc.add(const ClearCartEvent());
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              sent.length == 1
                  ? 'Request sent. ${sent.first.tourTitle} is waiting for the '
                        'guide to confirm.'
                  : '${sent.length} requests sent. The guides confirm each one.',
            ),
          ),
        );
      await navigator.maybePop();
    } on ApiException catch (error) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  /// Empties the cart and offers one undo, so a mis-tap on "Clear All" does
  /// not cost the whole cart.
  void _clearAll(BuildContext context, CartState cart) {
    final List<CartItem> removed = cart.items;
    final CartBloc bloc = context.read<CartBloc>();
    bloc.add(const ClearCartEvent());

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${removed.length} '
            '${removed.length == 1 ? "tour" : "tours"} removed',
          ),
          action: SnackBarAction(
            label: 'UNDO',
            textColor: Colors.white,
            onPressed: () {
              for (final CartItem item in removed) {
                bloc.add(AddTourEvent(item));
              }
            },
          ),
        ),
      );
  }
}
