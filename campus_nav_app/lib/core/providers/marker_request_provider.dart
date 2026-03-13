import 'package:flutter/material.dart';
import '../models/marker_request.dart';
import '../services/api_service.dart';

/// Provider that manages marker access requests.
class MarkerRequestProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<MarkerRequest> _requests = [];
  bool _isLoading = false;
  String? _error;
  String? _successMessage;

  MarkerRequestProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  List<MarkerRequest> get requests => _requests;
  List<MarkerRequest> get pendingRequests =>
      _requests.where((r) => r.isPending).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  Future<void> loadRequests(String token, {String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _requests = await _apiService.getMarkerRequests(token, status: status);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitRequest(String campusId, String message, String token) async {
    _isLoading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();
    try {
      await _apiService.submitMarkerRequest(campusId, message, token);
      _successMessage = 'Request submitted! An admin will review it.';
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

  Future<bool> approveRequest(String requestId, String token, {String? note}) async {
    try {
      await _apiService.approveMarkerRequest(requestId, token, adminNote: note);
      _requests = _requests.map((r) {
        if (r.id == requestId) {
          return MarkerRequest(
            id: r.id, userId: r.userId, userName: r.userName,
            userEmail: r.userEmail, campusId: r.campusId,
            campusName: r.campusName, status: 'approved',
            message: r.message, adminNote: note ?? '', createdAt: r.createdAt,
          );
        }
        return r;
      }).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectRequest(String requestId, String token, {String? note}) async {
    try {
      await _apiService.rejectMarkerRequest(requestId, token, adminNote: note);
      _requests = _requests.map((r) {
        if (r.id == requestId) {
          return MarkerRequest(
            id: r.id, userId: r.userId, userName: r.userName,
            userEmail: r.userEmail, campusId: r.campusId,
            campusName: r.campusName, status: 'rejected',
            message: r.message, adminNote: note ?? '', createdAt: r.createdAt,
          );
        }
        return r;
      }).toList();
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }
}
