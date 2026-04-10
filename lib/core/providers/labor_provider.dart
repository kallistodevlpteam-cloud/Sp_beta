import 'package:flutter/material.dart';
import '../../features/home/screens/labors_screen.dart';

class LaborProvider with ChangeNotifier {
  List<Labor> _labors = [];
  bool _isLoading = false;

  List<Labor> get labors => _labors;
  bool get isLoading => _isLoading;

  // Initial Mock Data (Replace with API call later)
  void initializeMockData() {
    _labors = List.generate(
      10,
      (i) => Labor(
        id: 'S500${i + 1}',
        name: 'John Smith',
        phone: '+91 9867878789',
        location: 'Kazhakootam',
        altPhone: '+91 9876543210',
        radius: '15 km radius',
        skills: ['Carpentry', 'Construction'],
        rate: '₹150/day',
        joinedYear: '2018',
        imageUrl: '',
      ),
    );
    notifyListeners();
  }

  Future<void> fetchLabors() async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Connect to Node.js GET /labors
      await Future.delayed(const Duration(seconds: 1)); // Simulate network
    } catch (e) {
      debugPrint('Error fetching labors: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addLabor(Labor labor) async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Connect to Node.js POST /labors
      _labors.insert(0, labor);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding labor: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateLabor(Labor updatedLabor) async {
    try {
      // TODO: Connect to Node.js PUT /labors/:id
      final index = _labors.indexWhere((l) => l.id == updatedLabor.id);
      if (index != -1) {
        _labors[index] = updatedLabor;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error updating labor: $e');
      return false;
    }
  }

  Future<bool> deleteLabor(String id) async {
    try {
      // TODO: Connect to Node.js DELETE /labors/:id
      _labors.removeWhere((l) => l.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting labor: $e');
      return false;
    }
  }
}
