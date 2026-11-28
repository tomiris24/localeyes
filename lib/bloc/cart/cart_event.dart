import 'package:equatable/equatable.dart';

import '../../models/cart_item.dart';
import '../../models/tour.dart';

/// Everything that can happen to the cart. The screens never change the cart
/// themselves — they `add()` one of these to [CartBloc].
sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

/// Put a tour in the cart with the date and group size that were chosen.
/// Adding a tour that is already there replaces the options, in place.
class AddTourEvent extends CartEvent {
  const AddTourEvent(this.item);

  /// The quick add from a card: one traveller, the first free date.
  AddTourEvent.quick(Tour tour) : item = CartItem.quick(tour);

  final CartItem item;

  @override
  List<Object?> get props => <Object?>[item];
}

class RemoveTourEvent extends CartEvent {
  const RemoveTourEvent(this.tourId);

  final String tourId;

  @override
  List<Object?> get props => <Object?>[tourId];
}

class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}
