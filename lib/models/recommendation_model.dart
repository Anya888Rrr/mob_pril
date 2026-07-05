class Recommendation {
  final String id;
  final String clientId;
  final String title;
  final String content;
  final DateTime createdAt;

  Recommendation({
    required this.id,
    required this.clientId,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    final createdAtStr = json['createdAt'] as String? ?? 
                        json['created_at'] as String?;
    
    return Recommendation(
      id: json['id'] as String,
      clientId: json['clientId'] as String? ?? json['client_id'] as String? ?? '',
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: createdAtStr != null 
          ? DateTime.parse(createdAtStr) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clientId': clientId,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

