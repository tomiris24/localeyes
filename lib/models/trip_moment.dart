import 'json.dart';

/// One geotagged photo in the traveller's diary: what was seen, where it was
/// standing and when.
///
/// Moments never reach the server. The photograph stays in the app's own
/// folder on the phone and only its path is stored, so the diary works on a
/// mountain with no signal — which is where most of it is written.
class TripMoment {
  const TripMoment({
    required this.id,
    required this.photoPath,
    required this.caption,
    required this.takenAt,
    this.latitude,
    this.longitude,
    this.accuracy,
  });

  /// Rebuilds a moment from one decoded JSON object. Every field falls back:
  /// a diary written by an older build must still open.
  factory TripMoment.fromJson(Map<String, dynamic> json) => TripMoment(
    id: asString(json['id']),
    photoPath: asString(json['photoPath']),
    caption: asString(json['caption']),
    takenAt: DateTime.tryParse(asString(json['takenAt'])) ?? DateTime(2020),
    latitude: json['latitude'] == null ? null : asDouble(json['latitude']),
    longitude: json['longitude'] == null ? null : asDouble(json['longitude']),
    accuracy: json['accuracy'] == null ? null : asDouble(json['accuracy']),
  );

  final String id;
  final String photoPath;
  final String caption;
  final DateTime takenAt;

  /// Null when the moment was saved without a fix — a photo taken indoors, or
  /// with location refused. The entry is still worth keeping.
  final double? latitude;
  final double? longitude;

  /// How far off the fix can be, in metres, as the GPS reported it.
  final double? accuracy;

  bool get hasLocation => latitude != null && longitude != null;

  /// "43.2389° N, 76.8897° E" — four decimals is about 11 m, which is as
  /// precise as the reading itself.
  String get coordinatesLabel {
    if (!hasLocation) return 'No location saved';
    final String lat =
        '${latitude!.abs().toStringAsFixed(4)}° ${latitude! >= 0 ? 'N' : 'S'}';
    final String lon =
        '${longitude!.abs().toStringAsFixed(4)}° ${longitude! >= 0 ? 'E' : 'W'}';
    return '$lat, $lon';
  }

  String get accuracyLabel =>
      accuracy == null ? '—' : '± ${accuracy!.toStringAsFixed(1)} m';

  /// "24 Nov 2026 · 14:30" — the diary is read, never sorted by this string.
  String get timeLabel {
    const List<String> months = <String>[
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
    final String hh = takenAt.hour.toString().padLeft(2, '0');
    final String mm = takenAt.minute.toString().padLeft(2, '0');
    return '${takenAt.day} ${months[takenAt.month - 1]} ${takenAt.year} · '
        '$hh:$mm';
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'photoPath': photoPath,
    'caption': caption,
    'takenAt': takenAt.toIso8601String(),
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
  };
}
