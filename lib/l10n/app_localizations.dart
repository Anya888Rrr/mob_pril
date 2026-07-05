import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Common
      'appName': 'NextLevel You',
      'loading': 'Loading...',
      'error': 'Error',
      'retry': 'Retry',
      'close': 'Close',
      'cancel': 'Cancel',
      'save': 'Save',
      'delete': 'Delete',
      'edit': 'Edit',
      'add': 'Add',
      'refresh': 'Refresh',
      'search': 'Search',
      'noData': 'No data available',
      
      // Auth
      'signIn': 'Sign In',
      'signUp': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'confirmPassword': 'Confirm Password',
      'firstName': 'First Name',
      'lastName': 'Last Name',
      'loginFailed': 'Login failed',
      'registrationFailed': 'Registration failed',
      'invalidEmail': 'Please enter a valid email address',
      'passwordTooShort': 'Password must be at least 6 characters',
      'passwordsDoNotMatch': 'Passwords do not match',
      
      // Home
      'lessons': 'Lessons',
      'noLessons': 'No lessons available',
      'errorLoadingLessons': 'Error loading lessons',
      
      // Profile
      'profile': 'Profile',
      'settings': 'Settings',
      'about': 'About',
      'logout': 'Logout',
      'logoutConfirm': 'Are you sure you want to logout?',
      'name': 'Name',
      'role': 'Role',
      'height': 'Height',
      'weight': 'Weight',
      'joined': 'Joined',
      
      // Favorites
      'favorites': 'Favorites',
      'noFavorites': 'No favorites yet',
      'addToFavorites': 'Add to favorites',
      'removeFromFavorites': 'Remove from favorites',
      'errorLoadingFavorites': 'Error loading favorites',
      
      // Statistics
      'statistics': 'Statistics',
      'noStatistics': 'No statistics yet',
      'addRecord': 'Add Record',
      'addBodyStats': 'Add Body Stats',
      'weightKg': 'Weight (kg)',
      'heightCm': 'Height (cm)',
      'note': 'Note (optional)',
      'date': 'Date',
      'latestWeight': 'Latest Weight',
      'latestHeight': 'Latest Height',
      'weightProgress': 'Weight Progress',
      'heightProgress': 'Height Progress',
      'recentRecords': 'Recent Records',
      'addAtLeast2Records': 'Add at least 2 records to see the chart',
      
      // Lesson Detail
      'lessonDetails': 'Lesson Details',
      'videos': 'Videos',
      'noVideos': 'No videos available',
      'videosWillAppear': 'Videos will appear here when uploaded',
      'errorLoadingVideos': 'Error loading videos',
      
      // Trainer
      'myClients': 'My Clients',
      'addClient': 'Add Client',
      'addNewClient': 'Add New Client',
      'clientEmail': 'Client Email',
      'enterClientEmail': 'Enter the email address of the client you want to add',
      'clientAdded': 'Client added successfully',
      'errorLoadingClients': 'Error loading clients',
      'noClients': 'No clients yet',
      'addClientsToStart': 'Add clients to start managing them',
      'addRecommendation': 'Add Recommendation',
      'sendRecommendation': 'Send Recommendation',
      'sendPersonalizedRecommendation': 'Send a personalized recommendation to your client',
      'title': 'Title',
      'content': 'Content',
      'recommendationSent': 'Recommendation sent successfully',
      
      // Training
      'myTrainers': 'My Trainers',
      'noTrainers': 'No trainers yet',
      'trainersWillAppear': 'Your trainers will appear here once they add you',
      'recommendations': 'Recommendations',
      'noRecommendations': 'No recommendations yet',
      'errorLoadingRecommendations': 'Error loading recommendations',
      'trainersWillSend': 'Your trainers will send recommendations here',
      'unread': 'Unread',
      'read': 'Read',
      'from': 'From',
      
      // Common actions
      'today': 'today',
      'daysAgo': 'days ago',
      'weeksAgo': 'weeks ago',
      'monthsAgo': 'months ago',
      
      // Additional
      'createAccount': 'Create Account',
      'signUpToGetStarted': 'Sign up to get started',
      'pleaseEnterFirstName': 'Please enter your first name',
      'pleaseEnterLastName': 'Please enter your last name',
      'pleaseEnterConfirmPassword': 'Please confirm your password',
      'workoutSession': 'Workout Session',
      'noVideoAvailable': 'No video available',
      'videoNotUploaded': 'The video for this lesson has not been uploaded yet. Please check back later.',
      'recordAdded': 'Record added successfully',
      'errorAddingRecord': 'Error adding record',
      'invalidWeightOrHeight': 'Invalid weight or height',
      'enterRecommendationTitle': 'Enter recommendation title',
      'enterRecommendationContent': 'Enter recommendation content',
      'pleaseEnterTitle': 'Please enter a title',
      'pleaseEnterContent': 'Please enter recommendation content',
      'pleaseEnterEmailAddress': 'Please enter an email address',
      'pleaseEnterValidEmail': 'Please enter a valid email address',
      'aboutApp': 'About',
      'yourPersonalFitness': 'Your personal fitness training app.',
      'guest': 'Guest',
      'loading': 'Loading...',
      'errorLoading': 'Error loading',
      'addMoreRecords': 'Add more records to see the progress',
      'noDataAvailable': 'No data available',
      'video': 'video',
      'videos': 'videos',
      'likes': 'likes',
      'favorite': 'Favorite',
      'joined': 'Joined',
      'cm': 'cm',
      'kg': 'kg',
      'day': 'day',
      'days': 'days',
      'week': 'week',
      'weeks': 'weeks',
      'month': 'month',
      'months': 'months',
      'ago': 'ago',
      'atLeast2Chars': 'At least 2 characters',
      'alreadyHaveAccount': 'Already have an account? ',
      'required': 'Required',
      'noDuration': 'No duration',
      'settingsComingSoon': 'Settings functionality will be implemented soon.',
      'addLessonsToFavorites': 'Add lessons to favorites to see them here',
      'errorLoadingStatistics': 'Error loading statistics',
      'addFirstRecordToStart': 'Add your first record to start tracking',
      'addAtLeast2Records': 'Add at least 2 records to see the chart',
    },
    'ru': {
      // Common
      'appName': 'NextLevel You',
      'loading': 'Загрузка...',
      'error': 'Ошибка',
      'retry': 'Повторить',
      'close': 'Закрыть',
      'cancel': 'Отмена',
      'save': 'Сохранить',
      'delete': 'Удалить',
      'edit': 'Редактировать',
      'add': 'Добавить',
      'refresh': 'Обновить',
      'search': 'Поиск',
      'noData': 'Нет данных',
      
      // Auth
      'signIn': 'Войти',
      'signUp': 'Регистрация',
      'email': 'Email',
      'password': 'Пароль',
      'confirmPassword': 'Подтвердите пароль',
      'firstName': 'Имя',
      'lastName': 'Фамилия',
      'loginFailed': 'Ошибка входа',
      'registrationFailed': 'Ошибка регистрации',
      'invalidEmail': 'Введите корректный email',
      'passwordTooShort': 'Пароль должен быть не менее 6 символов',
      'passwordsDoNotMatch': 'Пароли не совпадают',
      'pleaseEnterEmail': 'Введите ваш email',
      'pleaseEnterPassword': 'Введите ваш пароль',
      'toContinue': 'для продолжения',
      'noAccount': 'Нет аккаунта? ',
      
      // Home
      'lessons': 'Уроки',
      'noLessons': 'Нет доступных уроков',
      'errorLoadingLessons': 'Ошибка загрузки уроков',
      
      // Profile
      'profile': 'Профиль',
      'settings': 'Настройки',
      'about': 'О приложении',
      'logout': 'Выйти',
      'logoutConfirm': 'Вы уверены, что хотите выйти?',
      'name': 'Имя',
      'role': 'Роль',
      'height': 'Рост',
      'weight': 'Вес',
      'joined': 'Присоединился',
      
      // Favorites
      'favorites': 'Избранные',
      'noFavorites': 'Пока нет избранных',
      'addToFavorites': 'Добавить в избранное',
      'removeFromFavorites': 'Удалить из избранного',
      'errorLoadingFavorites': 'Ошибка загрузки избранного',
      
      // Statistics
      'statistics': 'Статистика',
      'noStatistics': 'Пока нет статистики',
      'addRecord': 'Добавить запись',
      'addBodyStats': 'Добавить данные',
      'weightKg': 'Вес (кг)',
      'heightCm': 'Рост (см)',
      'note': 'Заметка (необязательно)',
      'date': 'Дата',
      'latestWeight': 'Последний вес',
      'latestHeight': 'Последний рост',
      'weightProgress': 'Прогресс веса',
      'heightProgress': 'Прогресс роста',
      'recentRecords': 'Последние записи',
      'addAtLeast2Records': 'Добавьте минимум 2 записи для отображения графика',
      
      // Lesson Detail
      'lessonDetails': 'Детали урока',
      'videos': 'Видео',
      'noVideos': 'Нет доступных видео',
      'videosWillAppear': 'Видео появятся здесь после загрузки',
      'errorLoadingVideos': 'Ошибка загрузки видео',
      
      // Trainer
      'myClients': 'Мои клиенты',
      'addClient': 'Добавить клиента',
      'addNewClient': 'Добавить нового клиента',
      'clientEmail': 'Email клиента',
      'enterClientEmail': 'Введите email адрес клиента, которого хотите добавить',
      'clientAdded': 'Клиент успешно добавлен',
      'errorLoadingClients': 'Ошибка загрузки клиентов',
      'noClients': 'Пока нет клиентов',
      'addClientsToStart': 'Добавьте клиентов для начала работы',
      'addRecommendation': 'Добавить рекомендацию',
      'sendRecommendation': 'Отправить рекомендацию',
      'sendPersonalizedRecommendation': 'Отправьте персонализированную рекомендацию вашему клиенту',
      'title': 'Заголовок',
      'content': 'Содержание',
      'recommendationSent': 'Рекомендация успешно отправлена',
      
      // Training
      'myTrainers': 'Мои тренеры',
      'noTrainers': 'Пока нет тренеров',
      'trainersWillAppear': 'Ваши тренеры появятся здесь после того, как они добавят вас',
      'recommendations': 'Рекомендации',
      'noRecommendations': 'Пока нет рекомендаций',
      'errorLoadingRecommendations': 'Ошибка загрузки рекомендаций',
      'trainersWillSend': 'Ваши тренеры будут отправлять рекомендации сюда',
      'unread': 'Непрочитанные',
      'read': 'Прочитанные',
      'from': 'От',
      
      // Common actions
      'today': 'сегодня',
      'daysAgo': 'дней назад',
      'weeksAgo': 'недель назад',
      'monthsAgo': 'месяцев назад',
      
      // Additional
      'createAccount': 'Создать аккаунт',
      'signUpToGetStarted': 'Зарегистрируйтесь, чтобы начать',
      'pleaseEnterFirstName': 'Введите ваше имя',
      'pleaseEnterLastName': 'Введите вашу фамилию',
      'pleaseEnterConfirmPassword': 'Подтвердите ваш пароль',
      'workoutSession': 'Тренировка',
      'noVideoAvailable': 'Видео недоступно',
      'videoNotUploaded': 'Видео для этого урока еще не загружено. Пожалуйста, проверьте позже.',
      'recordAdded': 'Запись успешно добавлена',
      'errorAddingRecord': 'Ошибка при добавлении записи',
      'invalidWeightOrHeight': 'Неверный вес или рост',
      'enterRecommendationTitle': 'Введите заголовок рекомендации',
      'enterRecommendationContent': 'Введите содержание рекомендации',
      'pleaseEnterTitle': 'Введите заголовок',
      'pleaseEnterContent': 'Введите содержание рекомендации',
      'pleaseEnterEmailAddress': 'Введите email адрес',
      'pleaseEnterValidEmail': 'Введите корректный email адрес',
      'aboutApp': 'О приложении',
      'yourPersonalFitness': 'Ваше персональное приложение для фитнеса.',
      'guest': 'Гость',
      'loading': 'Загрузка...',
      'errorLoading': 'Ошибка загрузки',
      'addMoreRecords': 'Добавьте больше записей для отображения прогресса',
      'noDataAvailable': 'Нет данных',
      'video': 'видео',
      'videos': 'видео',
      'likes': 'лайков',
      'favorite': 'Избранное',
      'joined': 'Присоединился',
      'cm': 'см',
      'kg': 'кг',
      'day': 'день',
      'days': 'дней',
      'week': 'неделя',
      'weeks': 'недель',
      'month': 'месяц',
      'months': 'месяцев',
      'ago': 'назад',
      'atLeast2Chars': 'Минимум 2 символа',
      'alreadyHaveAccount': 'Уже есть аккаунт? ',
      'required': 'Обязательно',
      'noDuration': 'Нет длительности',
      'settingsComingSoon': 'Функционал настроек будет реализован в ближайшее время.',
      'addLessonsToFavorites': 'Добавьте уроки в избранное, чтобы увидеть их здесь',
      'errorLoadingStatistics': 'Ошибка загрузки статистики',
      'addFirstRecordToStart': 'Добавьте первую запись для начала отслеживания',
      'addAtLeast2Records': 'Добавьте минимум 2 записи для отображения графика',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? 
           _localizedValues['en']?[key] ?? 
           key;
  }

  // Getters for convenience
  String get appName => translate('appName');
  String get loading => translate('loading');
  String get error => translate('error');
  String get retry => translate('retry');
  String get close => translate('close');
  String get cancel => translate('cancel');
  String get save => translate('save');
  String get delete => translate('delete');
  String get edit => translate('edit');
  String get add => translate('add');
  String get refresh => translate('refresh');
  String get search => translate('search');
  String get noData => translate('noData');
  
  // Auth
  String get signIn => translate('signIn');
  String get signUp => translate('signUp');
  String get email => translate('email');
  String get password => translate('password');
  String get confirmPassword => translate('confirmPassword');
  String get firstName => translate('firstName');
  String get lastName => translate('lastName');
  String get loginFailed => translate('loginFailed');
  String get registrationFailed => translate('registrationFailed');
  String get invalidEmail => translate('invalidEmail');
  String get passwordTooShort => translate('passwordTooShort');
  String get passwordsDoNotMatch => translate('passwordsDoNotMatch');
  
  // Home
  String get lessons => translate('lessons');
  String get noLessons => translate('noLessons');
  String get errorLoadingLessons => translate('errorLoadingLessons');
  
  // Profile
  String get profile => translate('profile');
  String get settings => translate('settings');
  String get about => translate('about');
  String get logout => translate('logout');
  String get logoutConfirm => translate('logoutConfirm');
  String get name => translate('name');
  String get role => translate('role');
  String get height => translate('height');
  String get weight => translate('weight');
  String get joined => translate('joined');
  
  // Favorites
  String get favorites => translate('favorites');
  String get noFavorites => translate('noFavorites');
  String get addToFavorites => translate('addToFavorites');
  String get removeFromFavorites => translate('removeFromFavorites');
  String get errorLoadingFavorites => translate('errorLoadingFavorites');
  
  // Statistics
  String get statistics => translate('statistics');
  String get noStatistics => translate('noStatistics');
  String get addRecord => translate('addRecord');
  String get addBodyStats => translate('addBodyStats');
  String get weightKg => translate('weightKg');
  String get heightCm => translate('heightCm');
  String get note => translate('note');
  String get date => translate('date');
  String get latestWeight => translate('latestWeight');
  String get latestHeight => translate('latestHeight');
  String get weightProgress => translate('weightProgress');
  String get heightProgress => translate('heightProgress');
  String get recentRecords => translate('recentRecords');
  String get addAtLeast2Records => translate('addAtLeast2Records');
  
  // Lesson Detail
  String get lessonDetails => translate('lessonDetails');
  String get videos => translate('videos');
  String get noVideos => translate('noVideos');
  String get videosWillAppear => translate('videosWillAppear');
  String get errorLoadingVideos => translate('errorLoadingVideos');
  
  // Trainer
  String get myClients => translate('myClients');
  String get addClient => translate('addClient');
  String get addNewClient => translate('addNewClient');
  String get clientEmail => translate('clientEmail');
  String get enterClientEmail => translate('enterClientEmail');
  String get clientAdded => translate('clientAdded');
  String get errorLoadingClients => translate('errorLoadingClients');
  String get noClients => translate('noClients');
  String get addClientsToStart => translate('addClientsToStart');
  String get addRecommendation => translate('addRecommendation');
  String get sendRecommendation => translate('sendRecommendation');
  String get sendPersonalizedRecommendation => translate('sendPersonalizedRecommendation');
  String get title => translate('title');
  String get content => translate('content');
  String get recommendationSent => translate('recommendationSent');
  
  // Training
  String get myTrainers => translate('myTrainers');
  String get noTrainers => translate('noTrainers');
  String get trainersWillAppear => translate('trainersWillAppear');
  String get recommendations => translate('recommendations');
  String get noRecommendations => translate('noRecommendations');
  String get errorLoadingRecommendations => translate('errorLoadingRecommendations');
  String get trainersWillSend => translate('trainersWillSend');
  String get unread => translate('unread');
  String get read => translate('read');
  String get from => translate('from');
  
  // Common actions
  String get today => translate('today');
  String get daysAgo => translate('daysAgo');
  String get weeksAgo => translate('weeksAgo');
  String get monthsAgo => translate('monthsAgo');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ru'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

