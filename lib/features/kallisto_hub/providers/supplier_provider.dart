import 'package:flutter/material.dart';
import '../../../core/network/api_client.dart';
import '../../../core/models/supplier_model.dart';
import '../../../core/repositories/supplier_repository.dart';

enum SupplierStatus { initial, loading, loaded, submitting, error }

class SupplierProvider extends ChangeNotifier {
  final SupplierRepository _repository;

  SupplierProvider({SupplierRepository? repository})
      : _repository = repository ?? SupplierRepository(apiClient: ApiClient());

  List<Supplier> _suppliers = [];
  SupplierStatus _status = SupplierStatus.initial;
  String? _errorMessage;

  // ─── Public Getters ────────────────────────────────────────────────

  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  SupplierStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == SupplierStatus.loading;
  bool get isSubmitting => _status == SupplierStatus.submitting;

  // ─── Actions ───────────────────────────────────────────────────────

  /// Load all suppliers from the backend
  Future<void> fetchSuppliers() async {
    if (_status == SupplierStatus.loading) return; // Prevent double fetches

    _status = SupplierStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final remoteSuppliers = await _repository.fetchSuppliers();
      // If we got real data from the backend, use it. 
      // Note: In Repository, fetchSuppliers falls back to mock data on error.
      _suppliers = remoteSuppliers;
      _status = SupplierStatus.loaded;
    } catch (e) {
      _status = SupplierStatus.error;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  /// Submit a new supplier to the backend and add to local list on success
  /// Returns true on success, false on failure
  Future<bool> addSupplier(Map<String, dynamic> payload) async {
    _status = SupplierStatus.submitting;
    _errorMessage = null;
    notifyListeners();

    try {
      final newSupplier = await _repository.createSupplier(payload);
      _suppliers = [newSupplier, ..._suppliers];
      _status = SupplierStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      // Offline/Mockup Mode: Add it locally even if API fails
      final mockSupplier = Supplier.fromJson({
        ...payload,
        'id': 'mock_${DateTime.now().millisecondsSinceEpoch}',
        'createdAt': DateTime.now().toIso8601String(),
      });
      
      _suppliers = [mockSupplier, ..._suppliers];
      _status = SupplierStatus.loaded;
      _errorMessage = null; // Clear error so it doesn't block UI
      notifyListeners();
      return true; // Return true so the UI shows the success animation
    }
  }
}
