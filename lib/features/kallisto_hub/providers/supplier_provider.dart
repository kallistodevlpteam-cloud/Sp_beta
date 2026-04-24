import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/models/supplier_model.dart';
import '../../../core/firebase/firestore_service.dart';

enum SupplierStatus { initial, loading, loaded, submitting, error }

class SupplierProvider extends ChangeNotifier {
  List<Supplier> _suppliers = [];
  SupplierStatus _status = SupplierStatus.initial;
  String? _errorMessage;
  StreamSubscription<List<Supplier>>? _subscription;

  // ─── Public Getters ────────────────────────────────────────────────
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  SupplierStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == SupplierStatus.loading;
  bool get isSubmitting => _status == SupplierStatus.submitting;

  /// Start listening to the global suppliers collection in Firestore.
  /// Call after Firebase is initialised.
  void startListening() {
    _status = SupplierStatus.loading;
    notifyListeners();
    _subscription?.cancel();
    _subscription = FirestoreService.suppliersStream().listen(
      (list) {
        _suppliers = list;
        _status = SupplierStatus.loaded;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _status = SupplierStatus.error;
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }

  // ─── Fetch (one-shot, kept for back-compat) ────────────────────────
  Future<void> fetchSuppliers() async {
    // The stream already handles this — just ensure listening is started.
    if (_status == SupplierStatus.initial) startListening();
  }

  // ─── Actions ───────────────────────────────────────────────────────

  /// Submit a new supplier directly to Firestore.
  Future<bool> addSupplier(Map<String, dynamic> payload) async {
    _status = SupplierStatus.submitting;
    _errorMessage = null;
    notifyListeners();

    try {
      await FirestoreService.addSupplier(payload);
      // Stream listener will automatically update _suppliers list.
      _status = SupplierStatus.loaded;
      notifyListeners();
      return true;
    } catch (e) {
      _status = SupplierStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a supplier from Firestore.
  Future<bool> deleteSupplier(String id) async {
    try {
      await FirestoreService.deleteSupplier(id);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
