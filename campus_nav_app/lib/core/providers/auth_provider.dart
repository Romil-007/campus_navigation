import 'package:flutter/material.dart';
import '../models/admin_user.dart';
import '../services/api_service.dart';

/// Provider that manages authentication for admin and marker roles.
class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;

  AdminUser? _admin;
  bool _isLoading = false;
  String? _error;

  AuthProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  AdminUser? get admin => _admin;
  bool get isLoggedIn => _admin != null;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get token => _admin?.token ?? '';
  String get role => _admin?.role ?? '';
  bool get isAdmin => _admin?.isAdmin ?? false;
  bool get isMarker => _admin?.isMarker ?? false;
  bool get isUser => _admin?.isUser ?? false;
  String? get campusId => _admin?.campusId;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _admin = await _apiService.login(email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _admin = await _apiService.register(email, password, name);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _admin = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
