class Project {
  final String id;
  final String title;
  final String description;
  final double budget;
  final String status;
  final String location;
  final double progress;
  final String? imageUrl;
  final DateTime? dueDate;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.budget,
    required this.status,
    required this.location,
    this.progress = 0.0,
    this.imageUrl,
    this.dueDate,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      budget: (json['budget'] ?? 0).toDouble(),
      status: json['status'] ?? 'planning',
      location: json['location'] ?? '',
      progress: (json['progress'] ?? 0.0).toDouble(),
      imageUrl: json['imageUrl'],
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      ownerId: json['ownerId'] ?? '',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'budget': budget,
      'status': status,
      'location': location,
      'progress': progress,
      'imageUrl': imageUrl,
      'dueDate': dueDate?.toIso8601String(),
      'ownerId': ownerId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
