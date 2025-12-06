import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated =>
      _user != null; // Ideally we should check token validity

  // Check valid token on startup
  Future<void> tryAutoLogin() async {
    final token = await _apiService.getToken();
    if (token != null) {
      // Ideally we would verify the token with an API call like /user or /me.
      // Since we don't have that guaranteed in the API list, we'll assume valid if token exists
      // AND we have to set some dummy user or handle it.
      // For improved UX, we might clear token if requests return 401 later.
      _user = User(id: 0, name: 'User', email: '');
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _apiService.login(email, password);
      // login also sets the token in shared prefs
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String name, String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _apiService.register(name, email, password);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.logout();
      _user = null;
    } catch (e) {
      // Even if API logout fails, we clear local state
      _user = null;
      await _apiService.removeToken();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
