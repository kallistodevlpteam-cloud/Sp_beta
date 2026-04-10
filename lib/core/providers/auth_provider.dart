import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  bool _isLoading = false;
  String? _accessToken;
  String? _refreshToken;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get accessToken => _accessToken;
  bool get isAuthenticated => _accessToken != null;

  AuthProvider() {
    _loadAuthData();
  }

  // Auto-login: Check if token exists on startup
  Future<void> _loadAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('access_token');
    _refreshToken = prefs.getString('refresh_token');
    notifyListeners();
  }

  // Login Method - Aligned with your spec Section 2
  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(email, password);

    if (result['success']) {
      final data = result['data'];
      _accessToken = data['accessToken'];
      _refreshToken = data['refreshToken'];
      _user = User.fromJson(data['user'] ?? {});
      
      // Save tokens locally
      final prefs = await SharedPreferences.getInstance();
      if (_accessToken != null) {
        await prefs.setString('access_token', _accessToken!);
      }
      if (_refreshToken != null) {
        await prefs.setString('refresh_token', _refreshToken!);
      }
    }

    _isLoading = false;
    notifyListeners();
    return result;
  }

  // Logout Method
  Future<void> logout() async {
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    notifyListeners();
  }

  // Set mock user for frontend navigation testing
  void setMockUser(String role, String name) {
    _user = User(
      id: 'mock_123',
      email: role == 'FIRM' ? 'firm@kallisto.com' : 'user@kallisto.com',
      fullName: name,
      role: role,
      isProfileComplete: true,
    );
    notifyListeners();
  }
}
