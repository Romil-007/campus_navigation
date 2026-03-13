/// Data model for a campus building/location.
class CampusLocation {
  final String id;
  final String campusId;
  final String name;
  final String category;
  final double latitude;
  final double longitude;
  final String description;
  final String imageUrl;
  final String operatingHours;
  final String floor;
  final List<String> facilities;

  CampusLocation({
    required this.id,
    this.campusId = '',
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.description = '',
    this.imageUrl = '',
    this.operatingHours = '',
    this.floor = '',
    this.facilities = const [],
  });

  factory CampusLocation.fromJson(Map<String, dynamic> json) {
    return CampusLocation(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      campusId: json['campusId']?.toString() ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      operatingHours: json['operatingHours'] ?? '',
      floor: json['floor'] ?? '',
      facilities: List<String>.from(json['facilities'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'campusId': campusId,
      'name': name,
      'category': category,
      'latitude': latitude,
      'longitude': longitude,
      'description': description,
      'imageUrl': imageUrl,
      'operatingHours': operatingHours,
      'floor': floor,
      'facilities': facilities,
    };
  }
}
