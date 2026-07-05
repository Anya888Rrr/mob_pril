# Инструкция по подключению к реальному бэкенду

## Переключение с заглушек на реальный API

### 1. Авторизация (AuthService)

В файле `lib/services/auth_service.dart`:

1. Измените флаг `useMockData` на `false`:
```dart
static const bool useMockData = false;
```

2. Укажите реальный URL вашего бэкенда:
```dart
static const String baseUrl = 'https://your-backend.com/api/auth';
```

3. Убедитесь, что ваш бэкенд возвращает данные в следующем формате:

**POST /api/auth/login:**
```json
{
  "access_token": "jwt_token_here",
  "user": {
    "id": "user_id",
    "email": "user@example.com",
    "name": "User Name",
    "avatar_url": "https://..."
  }
}
```

**POST /api/auth/register:**
```json
{
  "access_token": "jwt_token_here",
  "user": {
    "id": "user_id",
    "email": "user@example.com",
    "name": "User Name",
    "avatar_url": null
  }
}
```

### 2. Уроки (LessonService)

В файле `lib/services/lesson_service.dart`:

1. Измените флаг `useMockData` на `false`:
```dart
static const bool useMockData = false;
```

2. Укажите реальный URL вашего бэкенда:
```dart
static const String baseUrl = 'https://your-backend.com/api';
```

3. Убедитесь, что ваш бэкенд возвращает данные в следующем формате:

**GET /api/lessons:**
```json
[
  {
    "id": "lesson_id",
    "title": "Lesson Title",
    "description": "Lesson Description",
    "thumbnail_url": "https://minio.example.com/thumbnails/lesson.jpg",
    "video_url": "https://minio.example.com/videos/lesson.mp4",
    "duration": 1800,
    "created_at": "2025-01-15T10:00:00Z"
  }
]
```

**GET /api/lessons/{lessonId}/video:**
```json
{
  "video_url": "https://minio.example.com/videos/lesson.mp4"
}
```

### 3. MinIO Integration

Видео файлы должны храниться в MinIO и возвращаться как presigned URLs или публичные URLs.

Пример получения presigned URL из MinIO:
```dart
// В вашем бэкенде
final presignedUrl = await minioClient.presignedGetObject(
  bucketName: 'videos',
  objectName: 'lesson.mp4',
  expires: Duration(hours: 1),
);
```

### 4. JWT Token

Токен автоматически сохраняется в SecureStorage и добавляется в заголовки всех запросов:
```dart
headers: {
  'Authorization': 'Bearer $token',
  'Content-Type': 'application/json',
}
```

### 5. Обработка ошибок

Приложение обрабатывает следующие ошибки:
- Ошибки сети
- Ошибки авторизации (401)
- Ошибки сервера (500)
- Ошибки валидации (400)

Все ошибки отображаются пользователю через SnackBar.

## Тестирование

После переключения на реальный бэкенд:

1. Проверьте авторизацию (логин/регистрация)
2. Проверьте загрузку списка уроков
3. Проверьте воспроизведение видео из MinIO
4. Проверьте обработку ошибок при отсутствии сети

