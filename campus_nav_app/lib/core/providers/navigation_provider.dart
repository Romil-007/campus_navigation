import 'package:flutter/material.dart';
import '../models/direction_info.dart';
import '../models/campus_location.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

/// Provider that manages route navigation state.
class NavigationProvider extends ChangeNotifier {
  final ApiService _apiService;

  DirectionInfo? _directionInfo;
  CampusLocation? _destination;
  bool _isLoading = false;
  String? _error;

  // Default origin is campus center (simulating "current location")
  double _originLat = AppConstants.defaultLat;
  double _originLng = AppConstants.defaultLng;

  NavigationProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // ── Getters ─────────────────────────────────────────────────────────────
  DirectionInfo? get directionInfo => _directionInfo;
  CampusLocation? get destination => _destination;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get originLat => _originLat;
  double get originLng => _originLng;

  // ── Set origin (current location) ─────────────────────────────────────
  void setOrigin(double lat, double lng) {
    _originLat = lat;
    _originLng = lng;
    notifyListeners();
  }

  // ── Set destination and fetch route ───────────────────────────────────
  Future<void> navigateTo(CampusLocation location) async {
    _destination = location;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _directionInfo = await _apiService.getDirections(
        originLat: _originLat,
        originLng: _originLng,
        destLat: location.latitude,
        destLng: location.longitude,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Clear navigation ──────────────────────────────────────────────────
  void clearNavigation() {
    _directionInfo = null;
    _destination = null;
    _error = null;
    notifyListeners();
  }
}
