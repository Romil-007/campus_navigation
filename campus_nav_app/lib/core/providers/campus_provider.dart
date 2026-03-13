import 'package:flutter/material.dart';
import '../models/campus.dart';
import '../services/api_service.dart';

/// Provider that manages campus search and selection.
class CampusProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Campus> _campuses = [];
  List<Campus> _searchResults = [];
  Campus? _selectedCampus;
  bool _isLoading = false;
  String? _error;

  CampusProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  List<Campus> get campuses => _campuses;
  List<Campus> get searchResults => _searchResults;
  Campus? get selectedCampus => _selectedCampus;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasCampusSelected => _selectedCampus != null;

  /// Load all campuses.
  Future<void> loadCampuses() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _campuses = await _apiService.getCampuses();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Search campuses by name/address.
  Future<void> searchCampuses(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    try {
      _searchResults = await _apiService.searchCampuses(query);
    } catch (e) {
      // Fallback to local filter
      _searchResults = _campuses
          .where((c) =>
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.shortName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  /// Select a campus — triggers map navigation.
  void selectCampus(Campus campus) {
    _selectedCampus = campus;
    _searchResults = [];
    notifyListeners();
  }

  /// Deselect campus (go back to global view).
  void clearCampus() {
    _selectedCampus = null;
    notifyListeners();
  }
}
