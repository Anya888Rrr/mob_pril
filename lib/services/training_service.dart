import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/trainer_model.dart';
import '../models/client_recommendation_model.dart';
import '../utils/secure_storage.dart';
import '../config/api_config.dart';

/// Сервис для работы пользователя с тренерами и рекомендациями
class TrainingService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Получение списка тренеров пользователя
  /// GET /my-training/trainers
  Future<List<Trainer>> getTrainers() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/my-training/trainers'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.map((item) => Trainer.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load trainers: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading trainers: $e');
    }
  }

  /// Получение списка рекомендаций пользователя
  /// GET /my-training/recommendations
  Future<List<ClientRecommendation>> getRecommendations() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/my-training/recommendations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.map((item) => ClientRecommendation.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load recommendations: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading recommendations: $e');
    }
  }

  /// Получение количества непрочитанных рекомендаций
  /// GET /my-training/recommendations/unread-count
  Future<int> getUnreadCount() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/my-training/recommendations/unread-count'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        // API возвращает объект, но нам нужен общий счетчик
        // Предполагаем, что есть поле "count" или суммируем все значения
        if (data.containsKey('count')) {
          return data['count'] as int? ?? 0;
        }
        // Если нет поля count, суммируем все числовые значения
        int total = 0;
        data.forEach((key, value) {
          if (value is int) {
            total += value;
          }
        });
        return total;
      } else {
        throw Exception('Failed to load unread count: ${response.statusCode}');
      }
    } catch (e) {
      // В случае ошибки возвращаем 0
      return 0;
    }
  }

  /// Отметить рекомендацию как прочитанную
  /// POST /my-training/recommendations/{recommendation_id}/read
  Future<void> markAsRead(String recommendationId) async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/my-training/recommendations/$recommendationId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to mark as read: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error marking recommendation as read: $e');
    }
  }
}

