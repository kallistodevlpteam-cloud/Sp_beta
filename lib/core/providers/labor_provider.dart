import 'dart:async';
import 'package:flutter/material.dart';
import '../../features/home/screens/labors_screen.dart';
import '../firebase/firestore_service.dart';

class LaborProvider with ChangeNotifier {
  List<Labor> _labors = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<Labor>>? _subscription;

  List<Labor> get labors => _labors;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Call this once Firebase Auth is ready (pass uid or call from main)
  void startListening() {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = FirestoreService.laborsStream().listen(
      (list) {
        _labors = list;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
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

  Future<bool> addLabor(Labor labor, {double? lat, double? lng}) async {
    try {
      await FirestoreService.addLabor(labor, lat: lat, lng: lng);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateLabor(Labor labor, {double? lat, double? lng}) async {
    try {
      await FirestoreService.updateLabor(labor.id, labor, lat: lat, lng: lng);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteLabor(String id) async {
    try {
      await FirestoreService.deleteLabor(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
