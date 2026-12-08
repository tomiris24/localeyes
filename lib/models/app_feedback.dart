import 'json.dart';

/// What this account said about the app itself — not about a tour.
class AppFeedback {
  const AppFeedback({
    required this.id,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  factory AppFeedback.fromJson(Map<String, dynamic> json) => AppFeedback(
    id: asString(json['id']),
    // Missing is a real answer here: somebody can write without scoring.
    rating: json['rating'] == null ? null : asInt(json['rating']),
    text: asString(json['text']),
    createdAt:
        DateTime.tryParse(asString(json['createdAt']))?.toLocal() ??
        DateTime.now(),
  );

  final String id;
  final int? rating;
  final String text;
  final DateTime createdAt;
}
