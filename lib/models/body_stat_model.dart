class BodyStatRecord {
  final String id;
  final double weight;
  final double height;
  final String? note;
  final DateTime recordedAt;
  final DateTime createdAt;

  BodyStatRecord({
    required this.id,
    required this.weight,
    required this.height,
    this.note,
    required this.recordedAt,
    required this.createdAt,
  });

  factory BodyStatRecord.fromJson(Map<String, dynamic> json) {
    final recordedAtStr = json['recordedAt'] as String? ?? 
                          json['recorded_at'] as String?;
    final createdAtStr = json['createdAt'] as String? ?? 
                          json['created_at'] as String?;
    
    return BodyStatRecord(
      id: json['id'] as String,
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
      height: (json['height'] as num?)?.toDouble() ?? 0.0,
      note: json['note'] as String?,
      recordedAt: recordedAtStr != null 
          ? DateTime.parse(recordedAtStr) 
          : DateTime.now(),
      createdAt: createdAtStr != null 
          ? DateTime.parse(createdAtStr) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weight': weight,
      'height': height,
      'note': note,
      'recordedAt': recordedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class BodyStatsResponse {
  final List<BodyStatRecord> records;
  final int totalRecords;
  final double? latestWeight;
  final double? latestHeight;
  final double? weightChange;
  final double? heightChange;

  BodyStatsResponse({
    required this.records,
    required this.totalRecords,
    this.latestWeight,
    this.latestHeight,
    this.weightChange,
    this.heightChange,
  });

  factory BodyStatsResponse.fromJson(Map<String, dynamic> json) {
    final recordsList = json['records'] as List<dynamic>? ?? [];
    
    return BodyStatsResponse(
      records: recordsList
          .map((item) => BodyStatRecord.fromJson(item as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt)),
      totalRecords: json['totalRecords'] as int? ?? json['total_records'] as int? ?? 0,
      latestWeight: json['latestWeight'] != null 
          ? (json['latestWeight'] as num).toDouble() 
          : null,
      latestHeight: json['latestHeight'] != null 
          ? (json['latestHeight'] as num).toDouble() 
          : null,
      weightChange: json['weightChange'] != null 
          ? (json['weightChange'] as num).toDouble() 
          : null,
      heightChange: json['heightChange'] != null 
          ? (json['heightChange'] as num).toDouble() 
          : null,
    );
  }
}

