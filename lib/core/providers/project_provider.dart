import 'package:flutter/material.dart';

class Project {
  final String id;
  final String title;
  final String location;
  final String budget;
  final String description;

  Project({
    required this.id,
    required this.title,
    required this.location,
    required this.budget,
    this.description = '',
  });
}

class ProjectProvider with ChangeNotifier {
  final List<Project> _projects = [
    Project(id: '1', title: 'Skyline Apartments', location: 'Kakkanad, Kochi', budget: '₹65,00,000'),
    Project(id: '2', title: 'Emerald Towers', location: 'Marine Drive, Kochi', budget: '₹1,20,00,00,000'),
    Project(id: '3', title: 'Green Valley Residency', location: 'Trivandrum', budget: '₹45,00,000'),
  ];

  List<Project> get projects => _projects;

  void addProject(Project project) {
    _projects.insert(0, project);
    notifyListeners();
  }
}
