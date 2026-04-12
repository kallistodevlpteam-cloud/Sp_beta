import '../models/supplier_model.dart';
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class SupplierRepository {
  final ApiClient _apiClient;

  SupplierRepository({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Fetch all suppliers — falls back to mock data if the backend is unavailable
  Future<List<Supplier>> fetchSuppliers() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.suppliers);
      return (response.data as List).map((e) => Supplier.fromJson(e)).toList();
    } catch (_) {
      // Backend not available — return mock data for development
      return _mockSuppliers();
    }
  }

  /// Create a new supplier on the backend
  Future<Supplier> createSupplier(Map<String, dynamic> payload) async {
    try {
      return await _apiClient.createSupplier(payload);
    } catch (e) {
      throw _mapError(e);
    }
  }

  /// ── Mock Data ────────────────────────────────────────────────────────
  List<Supplier> _mockSuppliers() {
    return [
      Supplier(
        id: '1', supplierType: 'Distributor', brandName: 'Ramco Cement',
        contactNumber: '9876543210', email: 'ramco@gmail.com',
        registrationNumber: 'REG12345', tradeLicense: 'TL-90876',
        representativeName: 'Arjun Kumar', officeAddress: 'TC 12/345, Main Road, Trivandrum',
        mainZone: 'Trivandrum', subZones: ['Attingal'],
        products: [SupplierProduct(type: 'Cement', grade: '53', subType: 'OPC', price: 420)],
      ),
      Supplier(
        id: '2', supplierType: 'Distributor', brandName: 'Tata Tiscon',
        contactNumber: '9876541234', email: 'tatasteel@gmail.com',
        registrationNumber: 'REG23456', tradeLicense: 'TL-12345',
        representativeName: 'Ravi Menon', officeAddress: 'MG Road, Kochi',
        mainZone: 'Trivandrum', subZones: ['Attingal', 'Kazhakootam'],
        products: [SupplierProduct(type: 'Iron', grade: 'FE500', subType: '12mm', price: 65)],
      ),
      Supplier(
        id: '3', supplierType: 'Shop', brandName: 'Thriveni Sands',
        contactNumber: '9988776655', email: 'thriveni@gmail.com',
        registrationNumber: 'REG34567', tradeLicense: 'TL-34567',
        representativeName: 'Suresh Babu', officeAddress: 'NH 66, Kollam',
        mainZone: 'Trivandrum', subZones: ['Neyyatinkara', 'Kazhakootam'],
        products: [SupplierProduct(type: 'Aggregates', subType: 'M-sand', price: 1200)],
      ),
      Supplier(
        id: '4', supplierType: 'Distributor', brandName: 'Ultratech Cement',
        contactNumber: '9871234560', email: 'ultratech@gmail.com',
        registrationNumber: 'REG45678', tradeLicense: 'TL-45678',
        representativeName: 'Deepak Nair', officeAddress: 'Palayam, Trivandrum',
        mainZone: 'Kochi', subZones: ['Ernakulam', 'Kakkanad', 'Aluva'],
        products: [SupplierProduct(type: 'Cement', grade: '43', subType: 'PPC', price: 400)],
      ),
      Supplier(
        id: '5', supplierType: 'Shop', brandName: 'JSW Steel',
        contactNumber: '9980011223', email: 'jsw@gmail.com',
        registrationNumber: 'REG56789', tradeLicense: 'TL-56789',
        representativeName: 'Anand Kumar', officeAddress: 'Kaloor, Kochi',
        mainZone: 'Kochi', subZones: ['Kakkanad'],
        products: [SupplierProduct(type: 'Iron', grade: 'FE550', subType: '16mm', price: 72)],
      ),
    ];
  }

  /// Converts raw exceptions into user-friendly messages
  String _mapError(Object e) {
    if (e.toString().contains('DioException') ||
        e.toString().contains('SocketException')) {
      return 'Unable to connect to server. Please check your connection.';
    }
    if (e.toString().contains('401')) {
      return 'Session expired. Please log in again.';
    }
    if (e.toString().contains('403')) {
      return 'You do not have permission to perform this action.';
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
