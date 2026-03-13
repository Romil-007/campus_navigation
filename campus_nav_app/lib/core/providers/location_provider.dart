import 'package:flutter/material.dart';
import '../models/campus_location.dart';
import '../services/api_service.dart';

/// Provider that manages the list of campus locations.
class LocationProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<CampusLocation> _locations = [];
  List<CampusLocation> _searchResults = [];
  CampusLocation? _selectedLocation;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String? _currentCampusId;

  LocationProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  List<CampusLocation> get locations => _locations;
  List<CampusLocation> get searchResults => _searchResults;
  CampusLocation? get selectedLocation => _selectedLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get currentCampusId => _currentCampusId;

  /// Load locations, optionally filtered by campus.
  Future<void> loadLocations({String? campusId}) async {
    _isLoading = true;
    _error = null;
    _currentCampusId = campusId;
    notifyListeners();
    try {
      _locations = await _apiService.getLocations(campusId: campusId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search locations within the current campus scope.
  Future<void> search(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    try {
      _searchResults = await _apiService.searchLocations(query, campusId: _currentCampusId);
    } catch (e) {
      _searchResults = _locations
          .where((loc) =>
              loc.name.toLowerCase().contains(query.toLowerCase()) ||
              loc.category.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    notifyListeners();
  }

  void selectLocation(CampusLocation? location) {
    _selectedLocation = location;
    notifyListeners();
  }

  Future<void> addLocation(Map<String, dynamic> data, String token) async {
    try {
      final newLoc = await _apiService.createLocation(data, token);
      _locations.add(newLoc);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateLocation(
      String id, Map<String, dynamic> updates, String token) async {
    try {
      final updated = await _apiService.updateLocation(id, updates, token);
      final index = _locations.indexWhere((l) => l.id == id);
      if (index != -1) {
        _locations[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteLocation(String id, String token) async {
    try {
      await _apiService.deleteLocation(id, token);
      _locations.removeWhere((l) => l.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
