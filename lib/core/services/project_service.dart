import '../network/api_client.dart';
import '../network/api_endpoints.dart';
import '../models/project_model.dart';

class ProjectService {
  final ApiClient _apiClient;

  ProjectService(this._apiClient);

  Future<List<Project>> getProjects() async {
    try {
      final response = await _apiClient.dio.get(ApiEndpoints.projects);
      final List data = response.data is List
          ? response.data
          : (response.data['projects'] ?? response.data['data'] ?? []);
      return data.map((json) => Project.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Project> createProject(Map<String, dynamic> projectData) async {
    try {
      final response = await _apiClient.dio.post(ApiEndpoints.projects, data: projectData);
      final json = response.data is Map
          ? (response.data['project'] ?? response.data['data'] ?? response.data)
          : response.data;
      return Project.fromJson(json);
    } catch (e) {
      rethrow;
    }
  }
}
