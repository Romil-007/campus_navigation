/// App-wide constants and configuration.
class AppConstants {
  // ── Backend API base URL ──────────────────────────────────────────────────
  // Change this to your deployed backend URL in production.
  // For Android emulator use: http://10.0.2.2:3000
  // For iOS simulator / web use: http://localhost:3000
  static const String apiBaseUrl = 'http://localhost:3000/api';

  // ── OpenStreetMap tile URL (free, no API key needed) ──────────────────────
  static const String osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // ── Default campus center coordinates ─────────────────────────────────────
  static const double defaultLat = 28.6139;
  static const double defaultLng = 77.2090;
  static const double defaultZoom = 16.0;

  // ── Category icon mapping ─────────────────────────────────────────────────
  static const Map<String, String> categoryLabels = {
    'academic': 'Academic Building',
    'library': 'Library',
    'cafeteria': 'Cafeteria',
    'sports': 'Sports Facility',
    'administrative': 'Administration',
    'health': 'Health Center',
    'restroom': 'Restroom',
    'parking': 'Parking',
    'hostel': 'Hostel',
  };

  static const List<String> categories = [
    'academic',
    'library',
    'cafeteria',
    'sports',
    'administrative',
    'health',
    'restroom',
    'parking',
    'hostel',
  ];
}
