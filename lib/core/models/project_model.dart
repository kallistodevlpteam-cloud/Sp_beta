class Project {
  final String id;
  final String title;
  final String description;
  final double budget;
  final String status;
  final String location;
  final double progress;
  final List<String> imageUrls;
  final String? boqFileUrl;
  final String? boqFileName;
  final String? ganttFileUrl;
  final String? ganttFileName;
  final double? latitude;
  final double? longitude;
  final DateTime? dueDate;
  final String ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Backward-compat getter — first image or null
  String? get imageUrl => imageUrls.isNotEmpty ? imageUrls.first : null;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.budget,
    required this.status,
    required this.location,
    this.latitude,
    this.longitude,
    this.progress = 0.0,
    this.imageUrls = const [],
    this.boqFileUrl,
    this.boqFileName,
    this.ganttFileUrl,
    this.ganttFileName,
    this.dueDate,
    required this.ownerId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    // Support both legacy `imageUrl` (String) and new `imageUrls` (List)
    List<String> urls = [];
    if (json['imageUrls'] is List) {
      urls = List<String>.from(json['imageUrls']);
    } else if (json['imageUrl'] is String && (json['imageUrl'] as String).isNotEmpty) {
      urls = [json['imageUrl'] as String];
    }
    return Project(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      budget: (json['budget'] ?? 0).toDouble(),
      status: json['status'] ?? 'planning',
      location: json['location'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      progress: (json['progress'] ?? 0.0).toDouble(),
      imageUrls: urls,
      boqFileUrl: json['boqFileUrl'],
      boqFileName: json['boqFileName'],
      ganttFileUrl: json['ganttFileUrl'],
      ganttFileName: json['ganttFileName'],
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
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'progress': progress,
      'imageUrls': imageUrls,
      'imageUrl': imageUrls.isNotEmpty ? imageUrls.first : null,
      if (boqFileUrl != null) 'boqFileUrl': boqFileUrl,
      if (boqFileName != null) 'boqFileName': boqFileName,
      if (ganttFileUrl != null) 'ganttFileUrl': ganttFileUrl,
      if (ganttFileName != null) 'ganttFileName': ganttFileName,
      'dueDate': dueDate?.toIso8601String(),
      'ownerId': ownerId,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
