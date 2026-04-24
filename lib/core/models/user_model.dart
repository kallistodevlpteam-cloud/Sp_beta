class User {
  final String id;
  final String email;
  final String? fullName;
  final String role; // FIRM, INDIVIDUAL, LABOUR_CONTRACTOR
  final bool isProfileComplete;
  final String? avatarUrl;

  User({
    required this.id,
    required this.email,
    this.fullName,
    required this.role,
    required this.isProfileComplete,
    this.avatarUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'],
      role: json['role'] ?? 'INDIVIDUAL',
      isProfileComplete: json['isProfileComplete'] ?? false,
      avatarUrl: json['avatarUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'role': role,
      'isProfileComplete': isProfileComplete,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    };
  }
}
