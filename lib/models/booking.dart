import 'json.dart';

/// Where a booking request stands.
enum BookingStatus { pending, confirmed, declined, cancelled }

extension BookingStatusLabel on BookingStatus {
  String get label => switch (this) {
    BookingStatus.pending => 'Waiting for the guide',
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.declined => 'Declined',
    BookingStatus.cancelled => 'Cancelled',
  };
}

/// A request to join a tour on a date.
///
/// The title and the price are copied from the tour when the request is made:
/// what was agreed should not change because the guide edited the tour
/// afterwards.
class Booking {
  const Booking({
    required this.id,
    required this.tourId,
    required this.tourTitle,
    required this.travellerName,
    required this.date,
    required this.guests,
    required this.total,
    required this.status,
    this.reviewedAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: asString(json['_id'], asString(json['id'])),
    tourId: asString(json['tourId']),
    tourTitle: asString(json['tourTitle'], 'A tour'),
    travellerName: asString(json['travellerName'], 'A traveller'),
    date: asString(json['date']),
    guests: asInt(json['guests'], 1),
    total: asDouble(json['total']),
    status: asEnum(json['status'], BookingStatus.values, BookingStatus.pending),
    reviewedAt: DateTime.tryParse(asString(json['reviewedAt'])),
  );

  final String id;
  final String tourId;
  final String tourTitle;
  final String travellerName;
  final String date;
  final int guests;
  final double total;
  final BookingStatus status;

  /// When the traveller left their review, if they have.
  final DateTime? reviewedAt;

  /// A review is earned: the guide confirmed the booking and it has not been
  /// reviewed yet.
  bool get canBeReviewed =>
      status == BookingStatus.confirmed && reviewedAt == null;

  /// Only a request that is still open can be called off.
  bool get canBeCancelled =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  String get guestsLabel =>
      '$guests ${guests == 1 ? "traveller" : "travellers"}';
  String get totalLabel => '\$${total.toStringAsFixed(0)}';
}
