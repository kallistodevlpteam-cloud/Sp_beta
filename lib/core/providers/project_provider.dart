import 'dart:async';
import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../firebase/firestore_service.dart';

class ProjectProvider with ChangeNotifier {
  List<Project> _projects = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<Project>>? _subscription;

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Call this once after Firebase Auth uid is available.
  void startListening() {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = FirestoreService.projectsStream().listen(
      (list) {
        _projects = list;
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

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Add a new project — writes directly to Firestore.
  Future<bool> addProject(Map<String, dynamic> data) async {
    try {
      await FirestoreService.addProject(data);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update an existing project in Firestore.
  Future<bool> updateProject(String id, Map<String, dynamic> data) async {
    try {
      await FirestoreService.updateProject(id, data);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a project from Firestore.
  Future<bool> deleteProject(String id) async {
    try {
      await FirestoreService.deleteProject(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
