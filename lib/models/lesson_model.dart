class Lesson {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final bool isPublic;
  final int totalDuration; // общая длительность всех видео в секундах
  final int videoCount; // количество видео в уроке
  final bool isFavorite;
  final int favoriteCount;
  final DateTime createdAt;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.isPublic,
    required this.totalDuration,
    required this.videoCount,
    required this.isFavorite,
    required this.favoriteCount,
    required this.createdAt,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    // Поддержка как snake_case, так и camelCase
    final thumbnailUrl = json['thumbnailUrl'] as String? ?? 
                         json['thumbnail_url'] as String? ?? 
                         '';
    final createdAt = json['createdAt'] as String? ?? 
                      json['created_at'] as String? ?? 
                      DateTime.now().toIso8601String();
    
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnailUrl: thumbnailUrl,
      isPublic: json['isPublic'] as bool? ?? json['is_public'] as bool? ?? false,
      totalDuration: json['totalDuration'] as int? ?? json['total_duration'] as int? ?? 0,
      videoCount: json['videoCount'] as int? ?? json['video_count'] as int? ?? 0,
      isFavorite: json['isFavorite'] as bool? ?? json['is_favorite'] as bool? ?? false,
      favoriteCount: json['favoriteCount'] as int? ?? json['favorite_count'] as int? ?? 0,
      createdAt: DateTime.parse(createdAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'isPublic': isPublic,
      'totalDuration': totalDuration,
      'videoCount': videoCount,
      'isFavorite': isFavorite,
      'favoriteCount': favoriteCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
