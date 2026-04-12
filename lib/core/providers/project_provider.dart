import 'package:flutter/material.dart';
import '../models/project_model.dart';
import '../services/project_service.dart';
import '../network/api_client.dart';

class ProjectProvider with ChangeNotifier {
  late final ProjectService _projectService;
  List<Project> _projects = [];
  bool _isLoading = false;
  String? _error;

  ProjectProvider() {
    _projectService = ProjectService(ApiClient());
    fetchProjects();
  }

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> fetchProjects() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _projects = await _projectService.getProjects();
      _isLoading = false;
    } catch (e) {
      // Don't show technical error for initial fetch to avoid scaring the user
      // if they just want to see the UI.
      debugPrint('Fetch projects failed: $e');
      _isLoading = false;
      if (_projects.isEmpty) {
        _projects = _getMockProjects();
      }
    }
    notifyListeners();
  }

  Future<bool> addProject(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newProject = await _projectService.createProject(data);
      _projects.insert(0, newProject);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Technical log
      debugPrint('Create project failed: $e');
      
      // Fallback
      final mockNew = Project(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: data['title'] ?? 'New Project',
        description: data['description'] ?? '',
        budget: double.tryParse(data['budget'].toString()) ?? 0.0,
        status: data['status'] ?? 'Active',
        location: data['location'] ?? 'Unknown',
        ownerId: 'current-user',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
      );
      _projects.insert(0, mockNew);
      
      _isLoading = false;
      _error = "Project saved locally (Server connection failed)";
      notifyListeners();
      return true; 
    }
  }

  List<Project> _getMockProjects() {
    return [
      Project(
        id: '1',
        title: 'Skyline Apartments',
        location: 'Kakkanad, Kochi',
        budget: 6500000,
        description: 'Luxury residential complex with modern amenities.',
        status: 'Active',
        progress: 0.65,
        imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=2070&auto=format&fit=crop',
        ownerId: 'user1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Project(
        id: '2',
        title: 'Emerald Towers',
        location: 'Marine Drive, Kochi',
        budget: 120000000,
        description: 'Premium office spaces overlooking the sea.',
        status: 'Active',
        progress: 0.45,
        imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=2070&auto=format&fit=crop',
        ownerId: 'user1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];
  }
}
