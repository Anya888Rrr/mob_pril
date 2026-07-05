import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/client_model.dart';
import '../models/recommendation_model.dart';
import '../utils/secure_storage.dart';
import '../config/api_config.dart';

/// Сервис для работы тренера с клиентами и рекомендациями
class TrainerService {
  static String get baseUrl => ApiConfig.baseUrl;

  /// Получение списка клиентов тренера
  /// GET /trainer/clients
  Future<List<Client>> getClients() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/trainer/clients'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.map((item) => Client.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load clients: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading clients: $e');
    }
  }

  /// Добавление клиента по email
  /// POST /trainer/clients
  Future<Client> addClient(String clientEmail) async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/trainer/clients'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'clientEmail': clientEmail,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return Client.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>?;
        final errorMessage = errorData?['message'] as String? ?? 
                           errorData?['error'] as String? ?? 
                           'Failed to add client: ${response.statusCode}';
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Error adding client: $e');
    }
  }

  /// Добавление рекомендации клиенту
  /// POST /trainer/recommendations
  Future<Recommendation> addRecommendation({
    required String clientId,
    required String title,
    required String content,
  }) async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/trainer/recommendations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'clientId': clientId,
          'title': title,
          'content': content,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return Recommendation.fromJson(data);
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>?;
        final errorMessage = errorData?['message'] as String? ?? 
                           errorData?['error'] as String? ?? 
                           'Failed to add recommendation: ${response.statusCode}';
        throw Exception(errorMessage);
      }
    } catch (e) {
      throw Exception('Error adding recommendation: $e');
    }
  }
}

