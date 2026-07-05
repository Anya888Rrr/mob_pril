import 'package:flutter/material.dart';
import '../models/lesson_model.dart';
import '../services/lesson_service.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'lesson_detail_screen.dart';
import 'favorites_screen.dart';
import 'statistics_screen.dart';
import 'trainer/clients_screen.dart';
import 'training/trainers_screen.dart';
import 'training/recommendations_screen.dart';
import '../services/training_service.dart';
import '../l10n/app_localizations.dart';
import 'dev/dev_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LessonService _lessonService = LessonService();
  final AuthService _authService = AuthService();
  final TrainingService _trainingService = TrainingService();
  late Future<List<Lesson>> _lessonsFuture;
  User? _currentUser;
  int _unreadRecommendationsCount = 0;
  int _aboutTapCount = 0;

  @override
  void initState() {
    super.initState();
    _lessonsFuture = _lessonService.getLessons();
    _loadUser();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    if (_currentUser?.role != 'TRAINER') {
      try {
        final count = await _trainingService.getUnreadCount();
        if (mounted) {
          setState(() {
            _unreadRecommendationsCount = count;
          });
        }
      } catch (e) {
        // Игнорируем ошибки при загрузке счетчика
      }
    }
  }

  Future<void> _loadUser() async {
    try {
      // Пытаемся загрузить с сервера
      final user = await _authService.getCurrentUserFromServer();
      if (mounted) {
        setState(() {
          _currentUser = user;
        });
        _loadUnreadCount();
      }
    } catch (e) {
      // Если не удалось, используем данные из хранилища
      final user = await _authService.getCurrentUser();
      if (mounted) {
        setState(() {
          _currentUser = user;
        });
        _loadUnreadCount();
      }
    }
  }

  String _getInitials() {
    if (_currentUser == null) return 'U';
    final firstName = _currentUser!.firstName;
    final lastName = _currentUser!.lastName;
    
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    } else if (firstName.isNotEmpty) {
      return firstName[0].toUpperCase();
    } else if (lastName.isNotEmpty) {
      return lastName[0].toUpperCase();
    } else if (_currentUser!.email.isNotEmpty) {
      return _currentUser!.email[0].toUpperCase();
    }
    final l10n = AppLocalizations.of(context)!;
    return l10n.translate('guest').substring(0, 1).toUpperCase();
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays < 1) {
      return 'today';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays != 1 ? 's' : ''} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks != 1 ? 's' : ''} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months != 1 ? 's' : ''} ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _refreshLessons() {
    setState(() {
      _lessonsFuture = _lessonService.getLessons();
    });
  }

  Future<void> _toggleFavorite(Lesson lesson) async {
    try {
      final result = await _lessonService.toggleFavorite(lesson.id);
      
      if (!mounted) return;

      // Показываем сообщение
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          duration: const Duration(seconds: 2),
        ),
      );

      // Обновляем список уроков
      _refreshLessons();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleLogout() async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.logout),
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshLessons,
            tooltip: l10n.refresh,
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: FutureBuilder<List<Lesson>>(
        future: _lessonsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.errorLoadingLessons,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _refreshLessons,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          final lessons = snapshot.data ?? [];

          if (lessons.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.noLessons,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              _refreshLessons();
              await _lessonsFuture;
            },
            child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
                return _buildLessonCard(lessons[index]);
            },
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawer() {
    final l10n = AppLocalizations.of(context)!;
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Header с информацией о пользователе
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withOpacity(0.8),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Colors.white,
                        backgroundImage: _currentUser?.avatarUrl != null
                            ? NetworkImage(_currentUser!.avatarUrl!)
                            : null,
                        child: _currentUser?.avatarUrl == null
                            ? Text(
                                _getInitials(),
                                style: TextStyle(
                                  fontSize: 28,
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                  Text(
                    _currentUser?.fullName ?? AppLocalizations.of(context)!.loading,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _currentUser?.email ?? '',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (_currentUser?.role != null) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _currentUser!.role,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_currentUser?.currentHeight != null || 
                      _currentUser?.currentWeight != null) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        if (_currentUser?.currentHeight != null)
                          Expanded(
                            child: _buildStatItem(
                              icon: Icons.height,
                              label: AppLocalizations.of(context)!.height,
                              value: '${_currentUser!.currentHeight} ${AppLocalizations.of(context)!.translate('cm')}',
                            ),
                          ),
                        if (_currentUser?.currentHeight != null &&
                            _currentUser?.currentWeight != null)
                          const SizedBox(width: 12),
                        if (_currentUser?.currentWeight != null)
                          Expanded(
                            child: _buildStatItem(
                              icon: Icons.monitor_weight,
                              label: AppLocalizations.of(context)!.weight,
                              value: '${_currentUser!.currentWeight} ${AppLocalizations.of(context)!.translate('kg')}',
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (_currentUser?.createdAt != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${AppLocalizations.of(context)!.joined} ${_formatDate(_currentUser!.createdAt!)}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Меню
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(l10n.profile),
                    onTap: () {
                      Navigator.pop(context);
                      _showProfileDialog();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.favorite),
                    title: Text(l10n.favorites),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FavoritesScreen(),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.analytics),
                    title: Text(l10n.statistics),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const StatisticsScreen(),
                        ),
                      );
                    },
                  ),
                  if (_currentUser?.role == 'TRAINER') ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.people),
                      title: Text(l10n.myClients),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ClientsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                  if (_currentUser?.role != 'TRAINER') ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.fitness_center),
                      title: Text(l10n.myTrainers),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TrainersScreen(),
                          ),
                        );
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.message),
                      title: Text(l10n.recommendations),
                      trailing: _unreadRecommendationsCount > 0
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$_unreadRecommendationsCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : null,
                      onTap: () async {
                        Navigator.pop(context);
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RecommendationsScreen(),
                          ),
                        );
                        if (result == true) {
                          _loadUnreadCount();
                        }
                      },
                    ),
                  ],
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: Text(l10n.settings),
                    onTap: () {
                      Navigator.pop(context);
                      _showSettingsDialog();
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.about),
                    onTap: () {
                      Navigator.pop(context);
                      _showAboutDialog();
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: Text(
                      l10n.logout,
                      style: const TextStyle(color: Colors.red),
                    ),
                    onTap: _handleLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profile),
        content: _currentUser != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.name}: ${_currentUser!.fullName}'),
                  const SizedBox(height: 8),
                  Text('${l10n.email}: ${_currentUser!.email}'),
                  const SizedBox(height: 8),
                  Text('${l10n.role}: ${_currentUser!.role}'),
                ],
              )
            : Text(l10n.loading),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settings),
        content: Text(l10n.translate('settingsComingSoon')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    final l10n = AppLocalizations.of(context)!;
    _aboutTapCount++;
    
    // Секретное меню разработчика: 7 нажатий на версию
    if (_aboutTapCount >= 7) {
      _aboutTapCount = 0;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const DevSettingsScreen(),
        ),
      );
      return;
    }
    
    // Сброс счетчика через 2 секунды
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        _aboutTapCount = 0;
      }
    });
    
    showAboutDialog(
      context: context,
      applicationName: l10n.appName,
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.fitness_center,
        size: 48,
      ),
      children: [
        Text(l10n.translate('yourPersonalFitness')),
      ],
    );
  }

  Widget _buildLessonCard(Lesson lesson) {
    final l10n = AppLocalizations.of(context)!;
    final durationText = lesson.totalDuration > 0
        ? '${lesson.totalDuration ~/ 60}:${(lesson.totalDuration % 60).toString().padLeft(2, '0')}'
        : l10n.translate('noDuration');
    final dateText = '${lesson.createdAt.day}/${lesson.createdAt.month}/${lesson.createdAt.year}';
    final videoCountText = '${lesson.videoCount} ${lesson.videoCount != 1 ? l10n.translate('videos') : l10n.translate('video')}';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LessonDetailScreen(lessonId: lesson.id),
          ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Image.network(
                lesson.thumbnailUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 120,
                  height: 120,
                  color: Colors.grey[300],
                  child: const Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                      lesson.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            lesson.isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: lesson.isFavorite ? Colors.red : Colors.grey,
                            size: 20,
                          ),
                          onPressed: () => _toggleFavorite(lesson),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: lesson.isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lesson.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (lesson.totalDuration > 0)
                          _buildInfoChip(
                            icon: Icons.access_time,
                            label: durationText,
                          ),
                        if (lesson.videoCount > 0)
                          _buildInfoChip(
                            icon: Icons.video_library,
                            label: videoCountText,
                          ),
                        _buildInfoChip(
                          icon: Icons.calendar_today,
                          label: dateText,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.blue.shade700,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
