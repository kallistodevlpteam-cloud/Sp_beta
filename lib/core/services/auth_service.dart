import '../network/api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  // Login Method - Aligned with your spec Section 2
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post('/auth/v1/login', data: {
        'email': email,
        'password': password,
      });
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Register Method - Aligned with your spec Section 2
  Future<Map<String, dynamic>> register(String email, String password, String role) async {
    try {
      final response = await _apiClient.dio.post('/auth/v1/register', data: {
        'email': email,
        'password': password,
        'role': role,
      });
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // Get Me - Aligned with your spec Section 2
  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await _apiClient.dio.get('/auth/v1/me');
      return {'success': true, 'data': response.data};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}
