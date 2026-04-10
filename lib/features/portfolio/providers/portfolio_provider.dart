import 'package:flutter/material.dart';
import '../models/portfolio_project_model.dart';

class PortfolioProvider with ChangeNotifier {
  final List<PortfolioProject> _projects = PortfolioProject.getMockProjects();

  List<PortfolioProject> get projects => _projects;

  void addProject(PortfolioProject project) {
    _projects.insert(0, project); // Add new project to the top
    notifyListeners();
  }

  void removeProject(String id) {
    _projects.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
