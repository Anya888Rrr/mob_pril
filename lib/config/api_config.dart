import '../utils/secure_storage.dart';

class ApiConfig {
  // Production URL по умолчанию
  static const String prodUrl = 'https://api.anelfer.me/api';

  // Development URL
  static const String devUrl = 'http://localhost:8000/api';

  // Ключ для хранения выбранного URL
  static const String _apiUrlKey = 'api_url';
  static const String _apiEnvKey = 'api_env';
  static const String _debugModeKey = 'debug_mode';
  
  // Кэш для синхронного доступа
  static String? _cachedUrl;
  static String? _cachedEnv;
  static bool? _cachedDebugMode;
  static bool _initialized = false;

  /// Инициализация (вызывать при старте приложения)
  static Future<void> initialize() async {
    if (!_initialized) {
      _cachedUrl = await SecureStorage.read(_apiUrlKey);
      _cachedEnv = await SecureStorage.read(_apiEnvKey);
      final debugModeStr = await SecureStorage.read(_debugModeKey);
      _cachedDebugMode = debugModeStr == 'true';
      
      // Если URL не установлен, старый IP адрес, или URL без /api для prod - сбрасываем на prod
      bool needsReset = false;
      
      if (_cachedUrl == null || _cachedUrl!.isEmpty) {
        needsReset = true;
      } else if (_cachedUrl!.contains('172.71.172.148') || _cachedUrl!.contains('172.')) {
        needsReset = true;
      } else if (_cachedEnv == 'prod' && _cachedUrl!.contains('api.anelfer.me') && !_cachedUrl!.endsWith('/api')) {
        // Если prod URL без /api, обновляем
        needsReset = true;
      } else if (_cachedEnv == 'prod' && !_cachedUrl!.contains('api.anelfer.me')) {
        needsReset = true;
      }
      
      if (needsReset) {
        _cachedUrl = prodUrl;
        _cachedEnv = 'prod';
        await SecureStorage.write(_apiUrlKey, prodUrl);
        await SecureStorage.write(_apiEnvKey, 'prod');
      }
      _initialized = true;
    }
  }
  
  /// Получить состояние debug режима
  static bool get debugMode {
    return _cachedDebugMode ?? false;
  }
  
  /// Установить состояние debug режима
  static Future<void> setDebugMode(bool enabled) async {
    await SecureStorage.write(_debugModeKey, enabled.toString());
    _cachedDebugMode = enabled;
  }

  /// Получить текущий базовый URL (синхронно, использует кэш)
  static String get baseUrl {
    if (!_initialized) {
      // Если не инициализирован, возвращаем prod по умолчанию
      return prodUrl;
    }
    return _cachedUrl ?? prodUrl;
  }

  /// Получить текущий базовый URL (асинхронно, обновляет кэш)
  static Future<String> get baseUrlAsync async {
    await initialize();
    return _cachedUrl ?? prodUrl;
  }

  /// Получить текущее окружение (dev/prod/custom)
  static String get environment {
    return _cachedEnv ?? 'prod';
  }

  /// Получить текущее окружение (асинхронно)
  static Future<String> get environmentAsync async {
    await initialize();
    return _cachedEnv ?? 'prod';
  }

  /// Установить URL для API
  static Future<void> setBaseUrl(String url, String env) async {
    await SecureStorage.write(_apiUrlKey, url);
    await SecureStorage.write(_apiEnvKey, env);
    _cachedUrl = url;
    _cachedEnv = env;
  }

  /// Установить dev окружение
  static Future<void> setDev() async {
    await setBaseUrl(devUrl, 'dev');
  }

  /// Установить prod окружение
  static Future<void> setProd() async {
    await setBaseUrl(prodUrl, 'prod');
  }

  /// Установить кастомный URL
  static Future<void> setCustomUrl(String url) async {
    await setBaseUrl(url, 'custom');
  }

  /// Сбросить настройки (вернуть к prod)
  static Future<void> reset() async {
    await setProd();
  }
}
