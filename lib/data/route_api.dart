import 'package:latlong2/latlong.dart';

/// A route that could not be built, with a message already written for the UI.
class RouteException implements Exception {
  const RouteException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A line through the chosen spots.
class CityRoute {
  const CityRoute({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;

  String get distanceLabel => distanceMeters < 1000
      ? '${distanceMeters.round()} m'
      : '${(distanceMeters / 1000).toStringAsFixed(1)} km';

  String get durationLabel {
    final int minutes = (durationSeconds / 60).round();
    if (minutes < 60) return '$minutes min';
    return '${minutes ~/ 60} h ${minutes % 60} min';
  }
}

/// The route between the picked places, worked out on the phone.
///
/// It draws the straight line between the stops and estimates the time at
/// city driving speed. A real road network would need a routing service and a
/// key; the map screen says plainly that this is the direct line.
class RouteApi {
  /// What the estimate assumes: 30 km/h, which is about what Almaty traffic
  /// allows.
  static const double _metresPerSecond = 30000 / 3600;

  static const Distance _distance = Distance();

  Future<CityRoute> fetchRoute(List<LatLng> stops) async {
    if (stops.length < 2) {
      throw const RouteException('Pick at least two places for a route.');
    }

    double metres = 0;
    for (int i = 1; i < stops.length; i++) {
      metres += _distance.as(LengthUnit.Meter, stops[i - 1], stops[i]);
    }

    // A short pause so the screen's loading state is real.
    await Future<void>.delayed(const Duration(milliseconds: 250));

    return CityRoute(
      points: List<LatLng>.of(stops),
      distanceMeters: metres,
      durationSeconds: metres / _metresPerSecond,
    );
  }

  void dispose() {}
}
