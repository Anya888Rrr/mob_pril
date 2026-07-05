import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Токен авторизации
  static Future<void> writeToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  static Future<String?> readToken() async {
    return await _storage.read(key: 'auth_token');
  }
  
  // Универсальные методы для чтения/записи
  static Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }
  
  static Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // Данные пользователя
  static Future<void> writeUserData(String userData) async {
    await _storage.write(key: 'user_data', value: userData);
  }

  static Future<String?> readUserData() async {
    return await _storage.read(key: 'user_data');
  }

  static Future<void> deleteUserData() async {
    await _storage.delete(key: 'user_data');
  }

  // Очистка всех данных
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
