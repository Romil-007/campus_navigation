import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/campus.dart';
import '../models/campus_location.dart';
import '../models/direction_info.dart';
import '../models/admin_user.dart';
import '../models/marker_request.dart';
import '../utils/constants.dart';

/// Service class for all backend API communication.
class ApiService {
  final String baseUrl;

  ApiService({String? baseUrl}) : baseUrl = baseUrl ?? AppConstants.apiBaseUrl;

  // ── Campus Endpoints ────────────────────────────────────────────────────

  Future<List<Campus>> getCampuses() async {
    final response = await http.get(Uri.parse('$baseUrl/campuses'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['campuses'] as List)
          .map((j) => Campus.fromJson(j))
          .toList();
    }
    throw Exception('Failed to load campuses: ${response.statusCode}');
  }

  Future<List<Campus>> searchCampuses(String query) async {
    final response = await http.get(
      Uri.parse('$baseUrl/campuses/search?q=${Uri.encodeComponent(query)}'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List)
          .map((j) => Campus.fromJson(j))
          .toList();
    }
    throw Exception('Campus search failed: ${response.statusCode}');
  }

  Future<Campus> getCampusById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/campuses/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Campus.fromJson(data['campus']);
    }
    throw Exception('Campus not found: ${response.statusCode}');
  }

  // ── Location Endpoints ──────────────────────────────────────────────────

  Future<List<CampusLocation>> getLocations({String? campusId}) async {
    final url = campusId != null
        ? '$baseUrl/locations?campusId=$campusId'
        : '$baseUrl/locations';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['locations'] as List)
          .map((j) => CampusLocation.fromJson(j))
          .toList();
    }
    throw Exception('Failed to load locations: ${response.statusCode}');
  }

  Future<List<CampusLocation>> searchLocations(String query, {String? campusId}) async {
    var url = '$baseUrl/locations/search?q=${Uri.encodeComponent(query)}';
    if (campusId != null) url += '&campusId=$campusId';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['results'] as List)
          .map((j) => CampusLocation.fromJson(j))
          .toList();
    }
    throw Exception('Search failed: ${response.statusCode}');
  }

  Future<CampusLocation> getLocationById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/locations/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return CampusLocation.fromJson(data['location']);
    }
    throw Exception('Location not found: ${response.statusCode}');
  }

  Future<CampusLocation> createLocation(
      Map<String, dynamic> locationData, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/locations'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(locationData),
    );
    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return CampusLocation.fromJson(data['location']);
    }
    final error = json.decode(response.body)['error'] ?? 'Failed to create';
    throw Exception(error);
  }

  Future<CampusLocation> updateLocation(
      String id, Map<String, dynamic> updates, String token) async {
    final response = await http.put(
      Uri.parse('$baseUrl/locations/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(updates),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return CampusLocation.fromJson(data['location']);
    }
    final error = json.decode(response.body)['error'] ?? 'Failed to update';
    throw Exception(error);
  }

  Future<bool> deleteLocation(String id, String token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/locations/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response.statusCode == 200;
  }

  // ── Direction Endpoints ─────────────────────────────────────────────────

  Future<DirectionInfo> getDirections({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final response = await http.get(Uri.parse(
      '$baseUrl/directions?originLat=$originLat&originLng=$originLng&destLat=$destLat&destLng=$destLng',
    ));
    if (response.statusCode == 200) {
      return DirectionInfo.fromJson(json.decode(response.body));
    }
    throw Exception('Failed to get directions: ${response.statusCode}');
  }

  // ── Auth Endpoints ──────────────────────────────────────────────────────

  Future<AdminUser> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return AdminUser.fromJson(data['user'], data['token']);
    }
    final error = json.decode(response.body)['error'] ?? 'Login failed';
    throw Exception(error);
  }

  Future<AdminUser> register(
      String email, String password, String name,
      {String role = 'user', String? campusId}) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email, 'password': password, 'name': name,
      }),
    );
    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return AdminUser.fromJson(data['user'], data['token']);
    }
    final error = json.decode(response.body)['error'] ?? 'Registration failed';
    throw Exception(error);
  }

  // ── Marker Request Endpoints ────────────────────────────────────────────

  Future<MarkerRequest> submitMarkerRequest(
      String campusId, String message, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/marker-requests'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'campusId': campusId, 'message': message}),
    );
    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return MarkerRequest.fromJson(data['request']);
    }
    final error = json.decode(response.body)['error'] ?? 'Failed to submit';
    throw Exception(error);
  }

  Future<List<MarkerRequest>> getMarkerRequests(String token, {String? status}) async {
    var url = '$baseUrl/marker-requests';
    if (status != null) url += '?status=$status';
    final response = await http.get(
      Uri.parse(url),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['requests'] as List)
          .map((j) => MarkerRequest.fromJson(j))
          .toList();
    }
    throw Exception('Failed to fetch requests');
  }

  Future<void> approveMarkerRequest(String requestId, String token, {String? adminNote}) async {
    final response = await http.put(
      Uri.parse('$baseUrl/marker-requests/$requestId/approve'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'adminNote': adminNote ?? ''}),
    );
    if (response.statusCode != 200) {
      final error = json.decode(response.body)['error'] ?? 'Failed to approve';
      throw Exception(error);
    }
  }

  Future<void> rejectMarkerRequest(String requestId, String token, {String? adminNote}) async {
    final response = await http.put(
      Uri.parse('$baseUrl/marker-requests/$requestId/reject'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({'adminNote': adminNote ?? ''}),
    );
    if (response.statusCode != 200) {
      final error = json.decode(response.body)['error'] ?? 'Failed to reject';
      throw Exception(error);
    }
  }
}
