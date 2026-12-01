import 'account.dart';
import 'json.dart';

/// One tier as the server offers it: what it costs, what it buys, and how
/// much of each booking we keep.
///
/// The prices live on the server, not in the app, so changing them does not
/// need a release.
class PlanOffer {
  const PlanOffer({
    required this.plan,
    required this.name,
    required this.price,
    required this.currency,
    required this.takeRate,
    required this.summary,
    required this.features,
  });

  factory PlanOffer.fromJson(Map<String, dynamic> json) => PlanOffer(
    plan: asEnum(json['id'], AccountPlan.values, AccountPlan.free),
    name: asString(json['name'], 'Listed'),
    price: asDouble(json['price']),
    currency: asString(json['currency'], 'USD'),
    takeRate: asDouble(json['takeRate']),
    summary: asString(json['summary']),
    features: asStringList(json['features']),
  );

  final AccountPlan plan;
  final String name;
  final double price;
  final String currency;

  /// What we keep from each confirmed booking, in per cent.
  final double takeRate;

  final String summary;
  final List<String> features;

  bool get isFree => price == 0;

  String get priceLabel =>
      isFree ? 'Free' : '\$${price.toStringAsFixed(0)} / month';
}

/// The tiers, plus where a guide sends the transfer — card payments need a
/// registered business, so for now the money moves outside the app.
class PlanCatalog {
  const PlanCatalog({required this.plans, required this.paymentInstructions});

  factory PlanCatalog.fromJson(Map<String, dynamic> json) => PlanCatalog(
    plans: asObjectList(json['plans']).map(PlanOffer.fromJson).toList(),
    paymentInstructions: asString(json['paymentInstructions']),
  );

  final List<PlanOffer> plans;
  final String paymentInstructions;
}

/// Where a guide's "I have paid" claim stands.
enum PlanRequestStatus { pending, approved, declined }

extension PlanRequestStatusLabel on PlanRequestStatus {
  String get label => switch (this) {
    PlanRequestStatus.pending => 'Checking your payment',
    PlanRequestStatus.approved => 'Confirmed',
    PlanRequestStatus.declined => 'We could not find the payment',
  };
}

/// A claim that the money has been sent. Nothing is granted by it — somebody
/// matches it against the transfer first.
class PlanRequest {
  const PlanRequest({
    required this.id,
    required this.plan,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  factory PlanRequest.fromJson(Map<String, dynamic> json) => PlanRequest(
    id: asString(json['_id'], asString(json['id'])),
    plan: asEnum(json['plan'], AccountPlan.values, AccountPlan.free),
    note: asString(json['note']),
    status: asEnum(
      json['status'],
      PlanRequestStatus.values,
      PlanRequestStatus.pending,
    ),
    createdAt: DateTime.tryParse(asString(json['createdAt'])),
  );

  final String id;
  final AccountPlan plan;
  final String note;
  final PlanRequestStatus status;
  final DateTime? createdAt;
}
