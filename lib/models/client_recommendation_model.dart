class ClientRecommendation {
  final String id;
  final String trainerId;
  final String trainerName;
  final String clientId;
  final String title;
  final String content;
  final bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;

  ClientRecommendation({
    required this.id,
    required this.trainerId,
    required this.trainerName,
    required this.clientId,
    required this.title,
    required this.content,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ClientRecommendation.fromJson(Map<String, dynamic> json) {
    final createdAtStr = json['createdAt'] as String? ?? 
                        json['created_at'] as String?;
    final updatedAtStr = json['updatedAt'] as String? ?? 
                        json['updated_at'] as String?;
    
    return ClientRecommendation(
      id: json['id'] as String,
      trainerId: json['trainerId'] as String? ?? json['trainer_id'] as String? ?? '',
      trainerName: json['trainerName'] as String? ?? json['trainer_name'] as String? ?? '',
      clientId: json['clientId'] as String? ?? json['client_id'] as String? ?? '',
      title: json['title'] as String,
      content: json['content'] as String,
      isRead: json['isRead'] as bool? ?? json['is_read'] as bool? ?? false,
      createdAt: createdAtStr != null 
          ? DateTime.parse(createdAtStr) 
          : DateTime.now(),
      updatedAt: updatedAtStr != null 
          ? DateTime.parse(updatedAtStr) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trainerId': trainerId,
      'trainerName': trainerName,
      'clientId': clientId,
      'title': title,
      'content': content,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

