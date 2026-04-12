import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/supplier_model.dart';

class ApiClient {
  // TODO: Replace with your actual backend URL when ready
  // e.g. 'http://localhost:5000/api' for local dev
  static const String baseUrl = 'http://localhost:5000/api';

  late Dio dio;

  ApiClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Attach auth token to every request automatically
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );
  }

  // ─── Supplier Endpoints ────────────────────────────────────────────

  /// GET /suppliers — Fetch all suppliers
  Future<List<Supplier>> getSuppliers() async {
    final response = await dio.get('/suppliers');
    final List data = response.data is List
        ? response.data
        : (response.data['suppliers'] ?? response.data['data'] ?? []);
    return data.map((json) => Supplier.fromJson(json)).toList();
  }

  /// POST /suppliers — Create a new supplier
  Future<Supplier> createSupplier(Map<String, dynamic> payload) async {
    final response = await dio.post('/suppliers', data: payload);
    final json = response.data is Map
        ? (response.data['supplier'] ?? response.data['data'] ?? response.data)
        : response.data;
    return Supplier.fromJson(json);
  }
}
