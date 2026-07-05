import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/lesson_model.dart';
import '../models/video_model.dart';
import '../utils/secure_storage.dart';
import '../config/api_config.dart';

/// Сервис для работы с уроками
/// Подключен к REST API с получением видео из MinIO
class LessonService {
  static String get baseUrl => ApiConfig.baseUrl;
  static const String lessonsEndpoint = '/lessons';

  // Флаг для использования заглушек
  static const bool useMockData = false;

  /// Получение списка избранных уроков
  /// GET /favorites
  Future<List<Lesson>> getFavorites() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/favorites'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.map((item) => Lesson.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load favorites: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading favorites: $e');
    }
  }

  /// Получение списка всех уроков
  Future<List<Lesson>> getLessons() async {
    if (useMockData) {
      // Заглушка - имитация задержки сети
      await Future.delayed(const Duration(milliseconds: 500));
      return _getMockLessons();
    }

    // Реальный запрос к бэкенду
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl$lessonsEndpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data.map((item) => Lesson.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to load lessons: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading lessons: $e');
    }
  }

  /// Получение списка видео для урока
  /// GET /lessons/{lessonId}/videos
  Future<List<Video>> getVideos(String lessonId) async {
    if (useMockData) {
      // Заглушка - возвращаем тестовые видео
      await Future.delayed(const Duration(milliseconds: 500));
      return _getMockVideos(lessonId);
    }

    // Реальный запрос к бэкенду
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl$lessonsEndpoint/$lessonId/videos'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        final videos = data.map((item) => Video.fromJson(item as Map<String, dynamic>)).toList();
        // Сортируем по sortOrder
        videos.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        return videos;
      } else {
        throw Exception('Failed to load videos: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading videos: $e');
    }
  }

  /// Переключение избранного для урока
  /// POST /favorites/{lessonId}/toggle
  Future<FavoriteToggleResult> toggleFavorite(String lessonId) async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/favorites/$lessonId/toggle'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final isFavorite = data['isFavorite'] as bool;
        final message = data['message'] as String? ?? '';
        
        return FavoriteToggleResult(
          isFavorite: isFavorite,
          message: message,
        );
      } else {
        throw Exception('Failed to toggle favorite: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error toggling favorite: $e');
    }
  }

  /// Получение детальной информации об уроке
  Future<Lesson> getLessonById(String lessonId) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      final lessons = _getMockLessons();
      return lessons.firstWhere(
        (lesson) => lesson.id == lessonId,
        orElse: () => throw Exception('Lesson not found'),
      );
    }

    // Реальный запрос к бэкенду
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('$baseUrl$lessonsEndpoint/$lessonId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return Lesson.fromJson(data);
      } else {
        throw Exception('Failed to load lesson: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading lesson: $e');
    }
  }

  // Заглушки с тестовыми данными
  List<Lesson> _getMockLessons() {
    return [
      Lesson(
        id: '1',
        title: 'Full Body HIIT Workout',
        description: '30-minute high-intensity interval training for all muscle groups. Perfect for burning calories and building endurance.',
        thumbnailUrl: 'https://images.unsplash.com/photo-1517838277536-f5f3be3f2f1c?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
        isPublic: true,
        totalDuration: 1800,
        videoCount: 1,
        isFavorite: false,
        favoriteCount: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Lesson(
        id: '2',
        title: 'Yoga for Beginners',
        description: 'Gentle yoga flow to improve flexibility and mindfulness. Suitable for all levels.',
        thumbnailUrl: 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
        isPublic: true,
        totalDuration: 2400,
        videoCount: 1,
        isFavorite: false,
        favoriteCount: 0,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  List<Video> _getMockVideos(String lessonId) {
    // Тестовые видео из публичного хранилища
    return [
      Video(
        id: '${lessonId}_video_1',
        title: 'Main Workout Video',
        description: 'Complete workout session',
        videoUrl: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
        duration: 1800,
        sortOrder: 0,
        createdAt: DateTime.now(),
      ),
    ];
  }
}

/// Результат переключения избранного
class FavoriteToggleResult {
  final bool isFavorite;
  final String message;

  FavoriteToggleResult({
    required this.isFavorite,
    required this.message,
  });
}
