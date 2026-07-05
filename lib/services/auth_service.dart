import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../utils/secure_storage.dart';
import '../config/api_config.dart';

/// Сервис для работы с авторизацией
/// Подключен к реальному REST API с JWT авторизацией
class AuthService {
  static String get baseUrl => '${ApiConfig.baseUrl}/auth';

  /// Вход в систему
  Future<AuthResult> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['token'] as String;
        final userData = data['user'] as Map<String, dynamic>;

        await SecureStorage.writeToken(token);
        final user = User.fromJson(userData);
        await SecureStorage.writeUserData(jsonEncode(user.toJson()));

        return AuthResult.success(user, token);
      } else {
        // Пытаемся извлечь сообщение об ошибке
        String errorMessage = 'Login failed';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          errorMessage = errorData['message'] as String? ?? 
                        errorData['error'] as String? ?? 
                        'Login failed';
        } catch (_) {
          // Если не удалось распарсить ошибку, используем статус код
          if (response.statusCode == 401) {
            errorMessage = 'Invalid email or password';
          } else if (response.statusCode == 404) {
            errorMessage = 'User not found';
          }
        }
        return AuthResult.failure(errorMessage);
      }
    } catch (e) {
      return AuthResult.failure('Network error: ${e.toString()}');
    }
  }

  /// Регистрация нового пользователя
  Future<AuthResult> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final token = data['token'] as String;
        final userData = data['user'] as Map<String, dynamic>;

        await SecureStorage.writeToken(token);
        final user = User.fromJson(userData);
        await SecureStorage.writeUserData(jsonEncode(user.toJson()));

        return AuthResult.success(user, token);
      } else {
        // Пытаемся извлечь сообщение об ошибке
        String errorMessage = 'Registration failed';
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          errorMessage = errorData['message'] as String? ?? 
                        errorData['error'] as String? ?? 
                        'Registration failed';
        } catch (_) {
          // Если не удалось распарсить ошибку, используем статус код
          if (response.statusCode == 400) {
            errorMessage = 'Invalid registration data';
          } else if (response.statusCode == 409) {
            errorMessage = 'User with this email already exists';
          }
        }
        return AuthResult.failure(errorMessage);
      }
    } catch (e) {
      return AuthResult.failure('Network error: ${e.toString()}');
    }
  }

  /// Выход из системы
  Future<void> logout() async {
    await SecureStorage.clearAll();
  }

  /// Проверка, авторизован ли пользователь
  Future<bool> isAuthenticated() async {
    final token = await SecureStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  /// Получение текущего пользователя из хранилища
  Future<User?> getCurrentUser() async {
    final userData = await SecureStorage.readUserData();
    if (userData != null) {
      try {
        final json = jsonDecode(userData) as Map<String, dynamic>;
        return User.fromJson(json);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  /// Получение данных текущего пользователя с сервера
  /// GET /users/me
  Future<User> getCurrentUserFromServer() async {
    try {
      final token = await SecureStorage.readToken();
      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/users/me'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final user = User.fromJson(data);
        
        // Обновляем данные в хранилище
        await SecureStorage.writeUserData(jsonEncode(user.toJson()));
        
        return user;
      } else {
        throw Exception('Failed to load user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading user: $e');
    }
  }
}

/// Результат операции авторизации
class AuthResult {
  final bool success;
  final User? user;
  final String? token;
  final String? error;

  AuthResult._({
    required this.success,
    this.user,
    this.token,
    this.error,
  });

  factory AuthResult.success(User user, String token) {
    return AuthResult._(
      success: true,
      user: user,
      token: token,
    );
  }

  factory AuthResult.failure(String error) {
    return AuthResult._(
      success: false,
      error: error,
    );
  }
}
