/// Data model for a campus/school.
class Campus {
  final String id;
  final String name;
  final String shortName;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final String address;

  Campus({
    required this.id,
    required this.name,
    required this.shortName,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    this.address = '',
  });

  factory Campus.fromJson(Map<String, dynamic> json) {
    return Campus(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      shortName: json['shortName'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radiusMeters: (json['radiusMeters'] as num?)?.toDouble() ?? 500.0,
      address: json['address'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'shortName': shortName,
    'latitude': latitude, 'longitude': longitude,
    'radiusMeters': radiusMeters, 'address': address,
  };
}
