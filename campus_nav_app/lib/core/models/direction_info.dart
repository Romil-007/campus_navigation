/// Data model for route/direction information.
class DirectionInfo {
  final String distance;
  final int distanceValue;
  final String duration;
  final int durationValue;
  final String? polyline;
  final List<Map<String, double>>? polylinePoints;
  final List<RouteStep> steps;
  final bool isMock;

  DirectionInfo({
    required this.distance,
    required this.distanceValue,
    required this.duration,
    required this.durationValue,
    this.polyline,
    this.polylinePoints,
    this.steps = const [],
    this.isMock = false,
  });

  factory DirectionInfo.fromJson(Map<String, dynamic> json) {
    return DirectionInfo(
      distance: json['distance'] ?? '',
      distanceValue: json['distanceValue'] ?? 0,
      duration: json['duration'] ?? '',
      durationValue: json['durationValue'] ?? 0,
      polyline: json['polyline'],
      polylinePoints: json['polylinePoints'] != null
          ? List<Map<String, double>>.from(
              (json['polylinePoints'] as List).map(
                (p) => {
                  'lat': (p['lat'] as num).toDouble(),
                  'lng': (p['lng'] as num).toDouble(),
                },
              ),
            )
          : null,
      steps: json['steps'] != null
          ? List<RouteStep>.from(
              (json['steps'] as List).map((s) => RouteStep.fromJson(s)))
          : [],
      isMock: json['isMock'] ?? false,
    );
  }
}

class RouteStep {
  final String instruction;
  final String distance;
  final String duration;

  RouteStep({
    required this.instruction,
    required this.distance,
    required this.duration,
  });

  factory RouteStep.fromJson(Map<String, dynamic> json) {
    return RouteStep(
      instruction: json['instruction'] ?? '',
      distance: json['distance'] ?? '',
      duration: json['duration'] ?? '',
    );
  }
}
