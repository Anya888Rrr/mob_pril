import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lesson_model.dart';
import '../models/video_model.dart';
import '../services/lesson_service.dart';
import 'video_player_screen.dart';
import 'training/recognition_module_screen.dart';
import '../l10n/app_localizations.dart';

class LessonDetailScreen extends StatefulWidget {
  final String lessonId;

  const LessonDetailScreen({
    super.key,
    required this.lessonId,
  });

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  final LessonService _lessonService = LessonService();
  late Future<Lesson> _lessonFuture;
  late Future<List<Video>> _videosFuture;

  // Флаг, пройден ли модуль распознавания (только для отображения статуса)
  bool _isRecognitionCompleted = false;

  @override
  void initState() {
    super.initState();
    _lessonFuture = _lessonService.getLessonById(widget.lessonId);
    _videosFuture = _lessonService.getVideos(widget.lessonId);
    _checkRecognitionModuleStatus();
  }

  // Проверка статуса прохождения модуля
  Future<void> _checkRecognitionModuleStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isCompleted = prefs.getBool('recognition_${widget.lessonId}') ?? false;
      if (mounted) {
        setState(() {
          _isRecognitionCompleted = isCompleted;
        });
      }
    } catch (e) {
      debugPrint('Ошибка загрузки статуса: $e');
    }
  }

  // Сохраняем факт прохождения модуля
  Future<void> _markRecognitionCompleted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('recognition_${widget.lessonId}', true);
      if (mounted) {
        setState(() {
          _isRecognitionCompleted = true;
        });
      }
    } catch (e) {
      debugPrint('Ошибка сохранения статуса: $e');
    }
  }

  void _refreshData() {
    setState(() {
      _lessonFuture = _lessonService.getLessonById(widget.lessonId);
      _videosFuture = _lessonService.getVideos(widget.lessonId);
    });
  }

  void _openVideo(Video video) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoPlayerScreen(
          lessonId: widget.lessonId,
          videoUrl: video.videoUrl,
          lessonTitle: video.title,
        ),
      ),
    );
  }

  void _openRecognitionModule() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecognitionModuleScreen(
          lessonId: widget.lessonId,
          lessonTitle: 'Обучение технике',
          onCompleted: _markRecognitionCompleted,
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _toggleFavorite(Lesson lesson) async {
    try {
      final result = await _lessonService.toggleFavorite(widget.lessonId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          duration: const Duration(seconds: 2),
        ),
      );
      _refreshData();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.lessonDetails),
        backgroundColor: Colors.black,
        actions: [
          FutureBuilder<Lesson>(
            future: _lessonFuture,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final lesson = snapshot.data!;
                return IconButton(
                  icon: Icon(
                    lesson.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: lesson.isFavorite ? Colors.red : null,
                  ),
                  onPressed: () => _toggleFavorite(lesson),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: FutureBuilder<Lesson>(
        future: _lessonFuture,
        builder: (context, lessonSnapshot) {
          if (lessonSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (lessonSnapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading lesson',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _refreshData,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final lesson = lessonSnapshot.data!;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildLessonHeader(lesson),

                if (lesson.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      lesson.description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                const SizedBox(height: 8),
                const Divider(height: 1),

                // Модуль распознавания (ВСЕГДА ВИДИМ)
                _buildRecognitionCard(),

                const SizedBox(height: 8),

                _buildVideosSection(l10n),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLessonHeader(Lesson lesson) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(
            child: Image.network(
              lesson.thumbnailUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                FutureBuilder<List<Video>>(
                  future: _videosFuture,
                  builder: (context, videosSnapshot) {
                    final videoCount = videosSnapshot.hasData
                        ? videosSnapshot.data!.length
                        : lesson.videoCount;
                    return Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (lesson.totalDuration > 0)
                          _buildCompactChip(
                            icon: Icons.access_time,
                            label: _formatDuration(lesson.totalDuration),
                          ),
                        if (videoCount > 0)
                          _buildCompactChip(
                            icon: Icons.video_library,
                            label: '$videoCount',
                          ),
                        if (lesson.favoriteCount > 0)
                          _buildCompactChip(
                            icon: Icons.favorite,
                            label: '${lesson.favoriteCount}',
                            color: Colors.red,
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Карточка модуля распознавания (ВСЕГДА ВИДИМА, меняет цвет и текст)
  Widget _buildRecognitionCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isRecognitionCompleted
                ? [Colors.green.shade700, Colors.green.shade500]  // зелёный (пройдено)
                : [Colors.orange.shade700, Colors.orange.shade500], // оранжевый (не пройдено)
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _openRecognitionModule,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _isRecognitionCompleted ? Icons.check_circle : Icons.school,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isRecognitionCompleted ? '✅ Обучение пройдено' : '📚 Обучение технике',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isRecognitionCompleted
                              ? 'Вы уже изучили технику упражнений. Можете повторить при необходимости.'
                              : 'Изучите правильную технику отжиманий, приседаний и румынской тяги. Пройдите практический анализ на камеру.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideosSection(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.videos,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Video>>(
            future: _videosFuture,
            builder: (context, videosSnapshot) {
              if (videosSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (videosSnapshot.hasError) {
                return const Center(child: Text('Error loading videos'));
              }
              final videos = videosSnapshot.data ?? [];
              if (videos.isEmpty) {
                return const Center(child: Text('No videos'));
              }
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: videos.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _buildVideoCard(videos[index]),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(Video video) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _openVideo(video),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.play_circle_outline, size: 40, color: Colors.blue.shade700),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (video.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        video.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(_formatDuration(video.duration)),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactChip({
    required IconData icon,
    required String label,
    Color? color,
  }) {
    final chipColor = color == Colors.red ? Colors.red : Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: chipColor.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: chipColor.shade700),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: chipColor.shade700, fontSize: 11),
          ),
        ],
      ),
    );
  }
}