import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  // Login Method - Aligned with your spec Section 2
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Register Method with Base Registration Endpoint
  Future<Map<String, dynamic>> register(Map<String, dynamic> signupData) async {
    try {
      final response = await _apiClient.dio.post(ApiEndpoints.register, data: signupData);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Identity Onboarding — Firm (Organisation)
  Future<Map<String, dynamic>> onboardFirmIdentity(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(ApiEndpoints.onboardOrgIdentity, data: data);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Identity Onboarding — Individual (Professional)
  Future<Map<String, dynamic>> onboardProfessionalIdentity(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(ApiEndpoints.onboardProfIdentity, data: data);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Identity Onboarding — Labour (Contractor)
  Future<Map<String, dynamic>> onboardContractorIdentity(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.post(ApiEndpoints.onboardContractorIdentity, data: data);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get Me
  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.getMe);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
  // Get Profile
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.profile);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
  // Update Profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.dio.put(ApiEndpoints.profile, data: data);
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}
