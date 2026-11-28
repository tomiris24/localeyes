import 'guide.dart';
import 'json.dart';
import 'review.dart';

/// One stop of the route, shown on the "Route" tab of the detail screen.
class RouteStop {
  const RouteStop({
    required this.time,
    required this.title,
    required this.note,
  });

  factory RouteStop.fromJson(Map<String, dynamic> json) => RouteStop(
    time: asString(json['time']),
    title: asString(json['title']),
    note: asString(json['note']),
  );

  final String time;
  final String title;
  final String note;
}

/// The honest tour details travellers said they were missing
/// (difficulty, walking time, real group size, language level).
class TourFacts {
  const TourFacts({
    required this.difficulty,
    required this.walkingTime,
    required this.groupSize,
    required this.languageLevel,
    required this.meetingPoint,
  });

  factory TourFacts.fromJson(Map<String, dynamic> json) => TourFacts(
    difficulty: asString(json['difficulty']),
    walkingTime: asString(json['walkingTime']),
    groupSize: asString(json['groupSize']),
    languageLevel: asString(json['languageLevel']),
    meetingPoint: asString(json['meetingPoint']),
  );

  final String difficulty;
  final String walkingTime;
  final String groupSize;
  final String languageLevel;
  final String meetingPoint;
}

/// A tour offered by a guide. This is the "product" of the app.
class Tour {
  const Tour({
    required this.id,
    this.ownerId = '',
    required this.title,
    required this.area,
    required this.image,
    required this.imageCredit,
    required this.category,
    required this.pricePerPerson,
    required this.rating,
    required this.reviewCount,
    required this.duration,
    required this.tags,
    required this.summary,
    required this.included,
    required this.route,
    required this.facts,
    required this.guide,
    required this.reviews,
    required this.availableDates,
    this.maxGuests = 8,
  });

  factory Tour.fromJson(Map<String, dynamic> json) => Tour(
    id: asString(json['id']),
    ownerId: asString(json['ownerId']),
    title: asString(json['title'], 'Untitled tour'),
    area: asString(json['area']),
    image: asString(json['image']),
    imageCredit: asString(json['imageCredit']),
    category: asString(json['category']),
    pricePerPerson: asDouble(json['pricePerPerson']),
    rating: asDouble(json['rating']),
    reviewCount: asInt(json['reviewCount']),
    duration: asString(json['duration']),
    tags: asStringList(json['tags']),
    summary: asString(json['summary']),
    included: asStringList(json['included']),
    route: asObjectList(json['route']).map(RouteStop.fromJson).toList(),
    facts: TourFacts.fromJson(asObject(json['facts'])),
    guide: Guide.fromJson(asObject(json['guide'])),
    reviews: asObjectList(json['reviews']).map(Review.fromJson).toList(),
    availableDates: asStringList(json['availableDates']),
    maxGuests: asInt(json['maxGuests'], 8),
  );

  final String id;

  /// The account that published it. Empty on the seeded demo tours, which is
  /// what makes them read-only.
  final String ownerId;

  final String title;
  final String area;
  final String image;
  final String imageCredit;
  final String category;
  final double pricePerPerson;
  final double rating;
  final int reviewCount;
  final String duration;
  final List<String> tags;
  final String summary;
  final List<String> included;
  final List<RouteStop> route;
  final TourFacts facts;
  final Guide guide;
  final List<Review> reviews;
  final List<String> availableDates;
  final int maxGuests;

  bool get isTopRated => rating >= 4.9;

  bool isOwnedBy(String accountId) =>
      ownerId.isNotEmpty && ownerId == accountId;

  /// What a guide's form sends. The id, the owner, the guide block and the
  /// ratings are the server's business and are deliberately left out.
  Map<String, Object?> toEditJson() => <String, Object?>{
    'title': title,
    'area': area,
    'image': image,
    'imageCredit': imageCredit,
    'category': category,
    'pricePerPerson': pricePerPerson,
    'duration': duration,
    'tags': tags,
    'summary': summary,
    'included': included,
    'route': <Map<String, Object?>>[
      for (final RouteStop stop in route)
        <String, Object?>{
          'time': stop.time,
          'title': stop.title,
          'note': stop.note,
        },
    ],
    'facts': <String, Object?>{
      'difficulty': facts.difficulty,
      'walkingTime': facts.walkingTime,
      'groupSize': facts.groupSize,
      'languageLevel': facts.languageLevel,
      'meetingPoint': facts.meetingPoint,
    },
    'availableDates': availableDates,
    'maxGuests': maxGuests,
  };

  double totalFor(int guests) => pricePerPerson * guests;
}
