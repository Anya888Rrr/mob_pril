class Video {
  final String id;
  final String title;
  final String description;
  final String videoUrl;
  final int duration; // в секундах
  final int sortOrder;
  final DateTime createdAt;

  Video({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.duration,
    required this.sortOrder,
    required this.createdAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    // Поддержка как snake_case, так и camelCase
    final videoUrl = json['videoUrl'] as String? ?? 
                     json['video_url'] as String? ?? 
                     '';
    final createdAt = json['createdAt'] as String? ?? 
                      json['created_at'] as String? ?? 
                      DateTime.now().toIso8601String();
    
    return Video(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      videoUrl: videoUrl,
      duration: json['duration'] as int,
      sortOrder: json['sortOrder'] as int? ?? json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(createdAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'duration': duration,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

