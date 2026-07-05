import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'exercise_model.dart';
import 'exercise_analyzer.dart';
import 'feedback_generator.dart';
import 'pose_detector.dart';

class WorkoutExecutionScreen extends StatefulWidget {
  final ExerciseType exerciseType;
  final String workoutName;
  final Function(WorkoutAnalysis)? onCompleted;

  const WorkoutExecutionScreen({
    super.key,
    required this.exerciseType,
    required this.workoutName,
    this.onCompleted,
  });

  @override
  State<WorkoutExecutionScreen> createState() => _WorkoutExecutionScreenState();
}

class _WorkoutExecutionScreenState extends State<WorkoutExecutionScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraReady = false;
  PoseDetectorHelper? _poseDetector;
  Pose? _currentPose;
  bool _isProcessing = false;
  late ExerciseAnalyzer _analyzer;
  late FeedbackGenerator _feedback;
  int _currentReps = 0;
  List<String> _currentErrors = [];
  bool _isWorkoutActive = true;
  DateTime? _workoutStartTime;
  int _frameSkip = 0;
  final int _processEveryNFrames = 3;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _poseDetector = PoseDetectorHelper();
    _analyzer = ExerciseAnalyzer(exercise: widget.exerciseType);
    _feedback = FeedbackGenerator();
    _workoutStartTime = DateTime.now();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();

      final frontCamera = _cameras!.firstWhere(
            (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.max,
        enableAudio: false,
      );

      await _cameraController!.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
      });

      _startImageStream();
    } catch (e) {
      debugPrint('Ошибка инициализации камеры: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка камеры')),
        );
      }
    }
  }

  void _startImageStream() {
    _cameraController!.startImageStream((CameraImage image) async {
      if (!_isWorkoutActive || !mounted) return;

      _frameSkip++;
      if (_frameSkip < _processEveryNFrames) return;
      _frameSkip = 0;

      if (_isProcessing) return;

      _isProcessing = true;

      try {
        final pose = await _poseDetector?.detectFromCamera(
          image,
          _cameraController!.description,
        );

        if (pose != null && mounted) {
          // Принудительное обновление позы на главном потоке
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentPose = pose;
              });
            }
          });

          final (repCompleted, analysis) = _analyzer.analyzeFrame(pose);

          if (repCompleted && analysis != null && mounted) {
            final currentTotal = _analyzer.getResult(_workoutStartTime!, DateTime.now()).totalReps;

            setState(() {
              _currentReps = currentTotal;
            });

            if (analysis.isCorrect) {
              _feedback.onCorrectRep(_currentReps, context);
              setState(() {
                _currentErrors = [];
              });
            } else if (analysis.errors.isNotEmpty) {
              _feedback.onError(
                FeedbackGenerator.getErrorText(analysis.errors.first),
                context,
              );
              setState(() {
                _currentErrors = analysis.errors;
              });
            }
          } else if (analysis != null && mounted) {
            // Обновляем ошибки если они изменились
            if (analysis.errors.isNotEmpty) {
              setState(() {
                _currentErrors = analysis.errors;
              });
            } else if (_currentErrors.isNotEmpty) {
              setState(() {
                _currentErrors = [];
              });
            }
          }
        } else if (mounted && _currentPose != null) {
          // Если поза потеряна, сбрасываем её
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentPose = null;
              });
            }
          });
        }
      } catch (e) {
        debugPrint('Ошибка обработки кадра: $e');
      } finally {
        _isProcessing = false;
      }
    });
  }

  Future<void> _finishWorkout() async {
    if (!mounted) return;

    _isWorkoutActive = false;
    await _cameraController?.stopImageStream();

    if (!mounted) return;

    final endTime = DateTime.now();
    final result = _analyzer.getResult(_workoutStartTime!, endTime);

    await _showReport(result);

    if (!mounted) return;

    await _feedback.onWorkoutComplete(result, context);

    if (widget.onCompleted != null) {
      widget.onCompleted!(result);
    }

    if (mounted) {
      Navigator.pop(context, result);
    }
  }

  Future<void> _showReport(WorkoutAnalysis result) async {
    if (!mounted) return;

    final Map<String, int> errorCount = {};
    for (final rep in result.reps) {
      for (final error in rep.errors) {
        errorCount[error] = (errorCount[error] ?? 0) + 1;
      }
    }

    final sortedErrors = errorCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              result.successRate >= 80 ? Icons.emoji_events : Icons.fitness_center,
              color: result.successRate >= 80 ? Colors.amber : Colors.grey,
            ),
            const SizedBox(width: 8),
            const Text('Результаты тренировки'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: result.successRate >= 80
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Flexible(child: _buildStatColumn('Повторений', result.totalReps.toString())),
                    Flexible(child: _buildStatColumn('Правильных', result.correctReps.toString())),
                    Flexible(child: _buildStatColumn('Точность', '${result.successRate.toStringAsFixed(0)}%')),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getRatingIcon(result.successRate),
                      color: _getRatingColor(result.successRate),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getRatingMessage(result.successRate),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),

              if (sortedErrors.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  '⚠️ Допущенные ошибки:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...sortedErrors.map((error) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(_getErrorText(error.key))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${error.value} раз(а)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.red.shade700,
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
              ],

              if (result.successRate == 100) ...[
                const SizedBox(height: 16),
                const Center(
                  child: Column(
                    children: [
                      Icon(Icons.check_circle, size: 48, color: Colors.green),
                      SizedBox(height: 8),
                      Text(
                        'Отлично! Все повторения выполнены правильно!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.green),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
        ),
      ],
    );
  }

  IconData _getRatingIcon(double successRate) {
    if (successRate >= 80) return Icons.sentiment_very_satisfied;
    if (successRate >= 50) return Icons.sentiment_satisfied;
    return Icons.sentiment_dissatisfied;
  }

  Color _getRatingColor(double successRate) {
    if (successRate >= 80) return Colors.green;
    if (successRate >= 50) return Colors.orange;
    return Colors.red;
  }

  String _getRatingMessage(double successRate) {
    if (successRate >= 90) {
      return 'Превосходно! Вы отлично владеете техникой!';
    } else if (successRate >= 80) {
      return 'Очень хорошо! Есть небольшие ошибки, но в целом отлично!';
    } else if (successRate >= 70) {
      return 'Хорошо! Обратите внимание на ошибки, указанные ниже.';
    } else if (successRate >= 50) {
      return 'Неплохо! Рекомендуем повторить упражнения.';
    } else {
      return 'Стоит повторить обучение. Обратите внимание на правильную технику.';
    }
  }

  String _getErrorText(String error) {
    switch (error) {
      case 'Колени выходят за носки':
        return '❌ Колени выходят за носки';
      case 'Спина округлена, держите корпус прямо':
        return '🦴 Спина округлена';
      case 'Недостаточная глубина приседа':
        return '📉 Присед недостаточно глубокий';
      case 'Слишком глубокий присед':
        return '⚠️ Слишком глубокий присед';
      case 'Опускайтесь глубже':
        return '📉 Опускайся ниже';
      case 'Держите тело прямой линией':
        return '📏 Держи тело прямо';
      default:
        return error;
    }
  }

  List<int> _getErrorPoints() {
    final errorPoints = <int>[];
    for (final error in _currentErrors) {
      if (error.contains('Колени') || error.contains('колени')) {
        errorPoints.addAll([25, 26]);
      }
      if (error.contains('Спина') || error.contains('спина')) {
        errorPoints.addAll([11, 12, 23, 24]);
      }
      if (error.contains('локте') || error.contains('глубже') || error.contains('Опускайтесь')) {
        errorPoints.addAll([13, 14]);
      }
    }
    return errorPoints;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workoutName),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.stop_circle, color: Colors.red),
            onPressed: _finishWorkout,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Камера
          if (_isCameraReady && _cameraController != null)
            Positioned.fill(
              child: SafeArea(
                child: CameraPreview(_cameraController!),
              ),
            ),

          // Скелет - ИСПРАВЛЕНА ОТРИСОВКА
          if (_currentPose != null && _isCameraReady)
            Positioned.fill(
              child: CustomPaint(
                painter: _PosePainter(
                  pose: _currentPose!,
                  errorPoints: _getErrorPoints(),
                ),
              ),
            ),

          // Панель счётчика
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ПОВТОРЕНИЯ',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '$_currentReps',
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Text(
                    'CV',
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),

          // Панель ошибок
          if (_currentErrors.isNotEmpty)
            Positioned(
              bottom: 80,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getErrorText(_currentErrors.first),
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Подсказка при отсутствии позы
          if (_currentPose == null && _isCameraReady)
            Positioned(
              bottom: 200,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  children: [
                    Text('📷 Не удаётся распознать позу', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Text('• Отойдите на 2 метра от телефона', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('• Телефон должен видеть всё тело', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('• Включите яркий свет', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('• Наденьте контрастную одежду', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _isWorkoutActive = false;
    _cameraController?.dispose();
    _poseDetector?.dispose();
    _feedback.dispose();
    super.dispose();
  }
}

// ============================================================
// КЛАСС ДЛЯ ОТРИСОВКИ СКЕЛЕТА
// ============================================================
class _PosePainter extends CustomPainter {
  final Pose pose;
  final List<int> errorPoints;

  _PosePainter({
    required this.pose,
    this.errorPoints = const [],
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Отладочный вывод
    print('🎨 Рисуем скелет. Размер экрана: $size');
    print('🎨 Количество точек: ${pose.landmarks.length}');

    // Проверяем ключевые точки
    final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee];
    final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee];
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];

    print('🎨 Левое колено: ${leftKnee != null ? "x=${leftKnee.x}, y=${leftKnee.y}" : "null"}');
    print('🎨 Левое плечо: ${leftShoulder != null ? "x=${leftShoulder.x}, y=${leftShoulder.y}" : "null"}');

    final paintNormal = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintError = Paint()
      ..color = Colors.red
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final pointPaint = Paint()
      ..color = Colors.yellow
      ..style = PaintingStyle.fill;

    const connections = [
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow),
      (PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist),
      (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow),
      (PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist),
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder),
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip),
      (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip),
      (PoseLandmarkType.leftHip, PoseLandmarkType.rightHip),
      (PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee),
      (PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle),
      (PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee),
      (PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle),
    ];

    // Рисуем соединения
    for (final connection in connections) {
      final start = pose.landmarks[connection.$1];
      final end = pose.landmarks[connection.$2];
      if (start == null || end == null) continue;

      final startPoint = Offset(start.x * size.width, start.y * size.height);
      final endPoint = Offset(end.x * size.width, end.y * size.height);

      final isError = errorPoints.contains(connection.$1.index) ||
          errorPoints.contains(connection.$2.index);

      canvas.drawLine(startPoint, endPoint, isError ? paintError : paintNormal);
    }

    // Рисуем точки
    for (final entry in pose.landmarks.entries) {
      final landmark = entry.value;
      if (landmark == null) continue;

      final point = Offset(landmark.x * size.width, landmark.y * size.height);

      // Проверяем, что точка в пределах экрана
      if (point.dx >= -100 && point.dx <= size.width + 100 &&
          point.dy >= -100 && point.dy <= size.height + 100) {
        canvas.drawCircle(point, 6, pointPaint);

        if (errorPoints.contains(entry.key.index)) {
          canvas.drawCircle(point, 10, Paint()
            ..color = Colors.red
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PosePainter oldDelegate) {
    return oldDelegate.pose != pose || oldDelegate.errorPoints != errorPoints;
  }
}