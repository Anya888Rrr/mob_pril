class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? currentHeight; // в см
  final String? currentWeight; // в кг
  final String role;
  final String? avatarUrl;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.currentHeight,
    this.currentWeight,
    required this.role,
    this.avatarUrl,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) {
    final createdAtStr = json['createdAt'] as String?;
    
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      currentHeight: json['currentHeight']?.toString(),
      currentWeight: json['currentWeight']?.toString(),
      role: json['role'] as String? ?? 'USER',
      avatarUrl: json['avatar_url'] as String? ?? json['avatarUrl'] as String?,
      createdAt: createdAtStr != null ? DateTime.tryParse(createdAtStr) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'currentHeight': currentHeight,
      'currentWeight': currentWeight,
      'role': role,
      'avatar_url': avatarUrl,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
