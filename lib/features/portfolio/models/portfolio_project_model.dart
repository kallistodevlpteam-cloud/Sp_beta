class PortfolioProject {
  final String id;
  final String title;
  final String description;
  final String type;
  final String location;
  final String client;
  final String budget;
  final String completionYear;
  final List<String> tags;
  final String imageUrl;
  final bool isPremium;

  final String? startDate;
  final String? endDate;

  PortfolioProject({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.location,
    required this.client,
    required this.budget,
    required this.completionYear,
    required this.tags,
    required this.imageUrl,
    this.startDate,
    this.endDate,
    this.isPremium = false,
  });

  factory PortfolioProject.fromJson(Map<String, dynamic> json) {
    return PortfolioProject(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      location: json['location'] ?? '',
      client: json['client'] ?? '',
      budget: json['budget'] ?? '',
      completionYear: json['completionYear'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      imageUrl: json['imageUrl'] ?? '',
      isPremium: json['isPremium'] ?? false,
      startDate: json['startDate'],
      endDate: json['endDate'],
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'type': type,
        'location': location,
        'client': client,
        'budget': budget,
        'completionYear': completionYear,
        'tags': tags,
        'imageUrl': imageUrl,
        'isPremium': isPremium,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      };
}
