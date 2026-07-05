import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/body_stat_model.dart';
import '../utils/secure_storage.dart';
import '../config/api_config.dart';

/// Сервис для работы со статистикой тела (вес, рост)
class BodyStatService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Получение статистики тела
  /// GET /body-stats
  Future<BodyStatsResponse> getBodyStats() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/body-stats'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return BodyStatsResponse.fromJson(data);
      } else {
        throw Exception('Failed to load body stats: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading body stats: $e');
    }
  }

  /// Добавление новой записи статистики
  /// POST /body-stats
  Future<BodyStatRecord> addBodyStat({
    required double weight,
    required double height,
    String? note,
    DateTime? recordedAt,
  }) async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/body-stats'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'weight': weight,
          'height': height,
          'note': note,
          'recordedAt': (recordedAt ?? DateTime.now()).toIso8601String(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return BodyStatRecord.fromJson(data);
      } else {
        throw Exception('Failed to add body stat: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding body stat: $e');
    }
  }
}

