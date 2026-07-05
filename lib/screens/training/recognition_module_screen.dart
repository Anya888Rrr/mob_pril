// lib/screens/training/recognition_module_screen.dart

import 'package:flutter/material.dart';
import '../../cv/exercise_model.dart';
import '../../cv/workout_execution_screen.dart';
import '../video_player_screen.dart'; // для видеоплеера

class RecognitionModuleScreen extends StatelessWidget {
  final String lessonId;
  final String lessonTitle;
  final VoidCallback onCompleted; // колбэк после завершения обучения

  const RecognitionModuleScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
    required this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Обучение: $lessonTitle'),
        backgroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Инструкция
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Инструкция',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Перед началом тренировок необходимо освоить правильную технику '
                        'выполнения трёх основных упражнений. Изучите демо-видео, затем '
                        'выполните упражнение на камеру. Система проанализирует вашу '
                        'технику и укажет на ошибки.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Демо-видео (3 штуки)
            const Text(
              'Демо-видео упражнений',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildDemoVideoCard(
              context,
              'Отжимания',
              ExerciseType.pushup,
              'https://your-server.com/videos/pushup_demo.mp4', // замените на реальный URL
            ),
            const SizedBox(height: 12),
            _buildDemoVideoCard(
              context,
              'Приседания',
              ExerciseType.squat,
              'https://your-server.com/videos/squat_demo.mp4',
            ),
            const SizedBox(height: 12),
            _buildDemoVideoCard(
              context,
              'Румынская тяга',
              ExerciseType.romanianDeadlift,
              'https://your-server.com/videos/deadlift_demo.mp4',
            ),

            const SizedBox(height: 24),

            // Кнопка завершения обучения
            ElevatedButton.icon(
              onPressed: () {
                // Сохраняем факт прохождения и возвращаемся
                onCompleted();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.check_circle),
              label: const Text(
                'Завершить обучение',
                style: TextStyle(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoVideoCard(
      BuildContext context,
      String title,
      ExerciseType exerciseType,
      String videoUrl,
      ) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.play_circle, color: Colors.green, size: 40),
        title: Text(title),
        subtitle: const Text('Посмотреть демо-видео'),
        trailing: ElevatedButton(
          onPressed: () {
            _showVideoAndAnalysis(context, title, exerciseType, videoUrl);
          },
          child: const Text('Смотреть'),
        ),
      ),
    );
  }

  void _showVideoAndAnalysis(
      BuildContext context,
      String title,
      ExerciseType exerciseType,
      String videoUrl,
      ) {
    // Сначала показываем видео
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Демо-видео', style: TextStyle(fontSize: 18)),
              ),
              Expanded(
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: TextButton(
                      onPressed: () {
                        // Открыть полноэкранный видеоплеер
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VideoPlayerScreen(
                              lessonId: lessonId,
                              videoUrl: videoUrl,
                              lessonTitle: title,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Открыть видео',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _startAnalysis(context, title, exerciseType);
                },
                child: const Text('Попробовать самому'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startAnalysis(BuildContext context, String title, ExerciseType exerciseType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutExecutionScreen(
          exerciseType: exerciseType,
          workoutName: title,
        ),
      ),
    );
  }
}