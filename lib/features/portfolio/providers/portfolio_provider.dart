import 'dart:async';
import 'package:flutter/material.dart';
import '../models/portfolio_project_model.dart';
import '../../../core/firebase/firestore_service.dart';

class PortfolioProvider with ChangeNotifier {
  List<PortfolioProject> _projects = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription<List<PortfolioProject>>? _subscription;

  List<PortfolioProject> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Call this once after Firebase Auth uid is available.
  void startListening() {
    _isLoading = true;
    notifyListeners();
    _subscription?.cancel();
    _subscription = FirestoreService.portfolioStream().listen(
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

  /// Add a portfolio project — writes to Firestore.
  Future<bool> addProject(PortfolioProject project) async {
    try {
      await FirestoreService.addPortfolioProject(project);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update an existing portfolio project in Firestore.
  Future<bool> updateProject(PortfolioProject project) async {
    try {
      await FirestoreService.updatePortfolioProject(project.id, project);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Remove a portfolio project from Firestore.
  Future<bool> removeProject(String id) async {
    try {
      await FirestoreService.deletePortfolioProject(id);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
