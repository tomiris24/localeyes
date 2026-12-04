import 'json.dart';

const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Which side of the marketplace an account belongs to.
enum UserRole { traveller, guide }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.traveller => 'Traveller',
    UserRole.guide => 'Guide',
  };
}

/// What a guide pays for. Listed is the free tier; the paid ones buy the
/// take rate down, which is why only the server may set them.
enum AccountPlan { free, pro, studio }

extension AccountPlanLabel on AccountPlan {
  String get label => switch (this) {
    AccountPlan.free => 'Listed',
    AccountPlan.pro => 'Pro',
    AccountPlan.studio => 'Studio',
  };

  bool get isPaid => this != AccountPlan.free;
}

/// The signed-in person, as the server describes them. Never holds a
/// password: the app only ever sees the token it got back.
class Account {
  const Account({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.interests = const <String>[],
    this.savedTourIds = const <String>[],
    this.savedLocalIds = const <String>[],
    this.localId,
    this.isVerified = false,
    this.plan = AccountPlan.free,
    this.planSince,
    this.planUntil,
    this.bio = '',
    this.languages = const <String>[],
    this.memberSince,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
    id: asString(json['id']),
    name: asString(json['name'], 'Traveller'),
    email: asString(json['email']),
    role: asEnum(json['role'], UserRole.values, UserRole.traveller),
    interests: asStringList(json['interests']),
    savedTourIds: asStringList(json['savedTourIds']),
    savedLocalIds: asStringList(json['savedLocalIds']),
    localId: json['localId'] is String ? json['localId'] as String : null,
    isVerified: asBool(json['isVerified']),
    plan: asEnum(json['plan'], AccountPlan.values, AccountPlan.free),
    planSince: DateTime.tryParse(asString(json['planSince'])),
    planUntil: DateTime.tryParse(asString(json['planUntil'])),
    bio: asString(json['bio']),
    languages: asStringList(json['languages']),
    memberSince: DateTime.tryParse(asString(json['memberSince'])),
  );

  final String id;
  final String name;
  final String email;
  final UserRole role;

  /// What this traveller is into — the list a local is matched against.
  final List<String> interests;

  final List<String> savedTourIds;
  final List<String> savedLocalIds;

  /// Set once the account has published a "meet a local" profile.
  final String? localId;

  /// Whether the identity document has actually been checked. False for
  /// everybody today: nothing in the app verifies one yet, and a badge
  /// nobody earned is worse than no badge.
  final bool isVerified;

  /// The tier this account is on, and when it started. Set by the server
  /// after a payment arrives — the app can show it, never change it.
  final AccountPlan plan;
  final DateTime? planSince;

  /// When the paid period runs out. Nothing renews by itself: after this
  /// date the guide is back on Listed until they pay again.
  final DateTime? planUntil;

  /// A paid tier that is still running. An expired one keeps its name — the
  /// payment was real — but buys nothing any more.
  bool get isPlanActive {
    if (!plan.isPaid) return false;
    final DateTime? until = planUntil;
    return until == null || until.isAfter(DateTime.now());
  }

  /// "3 Jan 2027", or null when the tier has no end date.
  String? get planUntilLabel {
    final DateTime? until = planUntil;
    if (until == null) return null;
    final DateTime local = until.toLocal();
    return '${local.day} ${_months[local.month - 1]} ${local.year}';
  }

  /// The one line the profile and the plans screen both show about the tier.
  String get planStatusLine {
    if (!plan.isPaid) return 'Pay less of each booking';
    final String? until = planUntilLabel;
    if (until == null) return 'You are on ${plan.label}';
    return isPlanActive
        ? '${plan.label} until $until · no auto-renewal'
        : '${plan.label} ended on $until';
  }

  final String bio;
  final List<String> languages;
  final DateTime? memberSince;

  bool get isLocal => (localId ?? '').isNotEmpty;

  /// Two letters for the avatar circle, e.g. "Tomiris Suleimenova" -> "TS".
  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length < 2) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  /// "Tomiris S." — the short form the profile and the cards show.
  String get shortName {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) return name.trim();
    return '${parts.first} ${parts[1][0].toUpperCase()}.';
  }
}
