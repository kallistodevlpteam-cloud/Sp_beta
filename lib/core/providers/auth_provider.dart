import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../network/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService(ApiClient());
  
  User? _user;
  bool _isLoading = false;
  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _profileData;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get accessToken => _accessToken;
  Map<String, dynamic>? get profileData => _profileData;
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

  // Complete Signup Lifecycle (Register + Identity Onboarding)
  Future<Map<String, dynamic>> registerAndOnboard(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Step 1: Base Registration
      final regResult = await _authService.register(data);
      if (!regResult['success']) {
        _isLoading = false;
        notifyListeners();
        return regResult;
      }

      final regData = regResult['data'];
      final String spId = regData['serviceProvider']?['id'] ?? '';
      final String token = regData['token'] ?? '';
      
      // Save token immediately so subsequent onboard calls can use it (via interceptor)
      _accessToken = token;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', token);

      // Step 2: Identity Onboarding
      final role = data['role'];
      final onboardingData = Map<String, dynamic>.from(data);
      onboardingData['serviceProviderId'] = spId;

      Map<String, dynamic> onboardResult;
      if (role == 'sp_organisation') {
        onboardResult = await _authService.onboardFirmIdentity(onboardingData);
      } else if (role == 'sp_professional') {
        onboardResult = await _authService.onboardProfessionalIdentity(onboardingData);
      } else {
        onboardResult = await _authService.onboardContractorIdentity(onboardingData);
      }

      if (onboardResult['success']) {
        // Success! Finalize user model
        _user = User.fromJson(regData['user'] ?? {
          'id': regData['serviceProvider']?['userId'] ?? '',
          'email': data['email'],
          'role': role.toString().toUpperCase(),
          'isProfileComplete': true,
        });
      }

      _isLoading = false;
      notifyListeners();
      return onboardResult;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'error': e.toString()};
    }
  }

  // Fetch full profile from server
  Future<void> fetchProfile() async {
    _isLoading = true;
    notifyListeners();
    
    final result = await _authService.getProfile();
    if (result['success']) {
      print('DEBUG: Profile Data Received: ${result['data']}');
      _profileData = result['data'];
    } else {
      print('DEBUG: Profile Fetch Failed: ${result['error']}');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    
    final result = await _authService.updateProfile(data);
    if (result['success']) {
      _profileData = result['data'];
    }
    
    _isLoading = false;
    notifyListeners();
    return result;
  }

  // Logout Method

}
