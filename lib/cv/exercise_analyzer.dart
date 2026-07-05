import 'package:google_ml_kit/google_ml_kit.dart';
import 'exercise_model.dart';
import 'angle_calculator.dart';

/// Основной класс для анализа упражнений
/// Отвечает за:
/// - подсчет повторений
/// - проверку техники по эталонным значениям
/// - определение ошибок
class ExerciseAnalyzer {
  // Текущий тип упражнения (приседания, тяга, отжимания)
  ExerciseType _currentExercise = ExerciseType.squat;

  // Счетчик выполненных повторений
  int _currentRep = 0;

  // Фаза движения: true = движение вниз, false = движение вверх
  bool _isGoingDown = true;

  // История всех повторений для итоговой статистики
  final List<RepAnalysis> _repsHistory = [];

  // Ошибки текущего повторения
  final Set<String> _currentRepErrors = {};

  // Правильность текущего повторения
  bool _isCurrentRepCorrect = true;

  // ============================================================
  // ЭТАЛОННЫЕ ЗНАЧЕНИЯ ДЛЯ ПРОВЕРКИ ТЕХНИКИ
  // ============================================================
  static const Map<ExerciseType, Map<String, double>> thresholds = {
    ExerciseType.squat: {
      'angle_min': 70,
      'angle_max': 100,
      'back_angle_max': 15,
    },
    ExerciseType.romanianDeadlift: {
      'angle_min': 70,
      'angle_max': 90,
      'back_angle_max': 10,
    },
    ExerciseType.pushup: {
      'angle_min': 90,
      'angle_max': 160,
      'back_angle_max': 10,
    },
  };

  ExerciseAnalyzer({ExerciseType exercise = ExerciseType.squat}) {
    _currentExercise = exercise;
  }

  // ============================================================
  // ОСНОВНОЙ МЕТОД: АНАЛИЗ ОДНОГО КАДРА
  // ============================================================
  (bool, RepAnalysis?) analyzeFrame(Pose pose) {
    // 1. Получаем углы из позы
    final angles = _calculateAngles(pose);

    // 2. Проверяем технику и находим ошибки
    final errors = _detectErrors(angles);

    // Накопление ошибок для текущего повторения
    for (final error in errors) {
      _currentRepErrors.add(error);
      if (error.isNotEmpty) {
        _isCurrentRepCorrect = false;
      }
    }

    // 3. Обновляем счетчик повторений
    final repCompleted = _updateCounter(angles);

    // 4. Если повторение завершено — сохраняем результат
    if (repCompleted) {
      final analysis = RepAnalysis(
        repNumber: _currentRep,
        kneeAngle: angles.kneeAngle,
        hipAngle: angles.hipAngle,
        elbowAngle: angles.elbowAngle,
        backAngle: angles.backAngle,
        errors: _currentRepErrors.toList(),
        isCorrect: _isCurrentRepCorrect,
        timestamp: DateTime.now(),
      );
      _repsHistory.add(analysis);

      // Сброс для следующего повторения
      _currentRepErrors.clear();
      _isCurrentRepCorrect = true;

      return (true, analysis);
    }
    return (false, null);
  }

  // ============================================================
  // РАСЧЕТ УГЛОВ ИЗ ПОЗЫ
  // ============================================================
  _AnglesResult _calculateAngles(Pose pose) {
    // Определяем, какая сторона тела лучше видна в кадре
    int leftCount = 0;
    int rightCount = 0;

    if (pose.landmarks[PoseLandmarkType.leftKnee] != null) leftCount++;
    if (pose.landmarks[PoseLandmarkType.rightKnee] != null) rightCount++;
    if (pose.landmarks[PoseLandmarkType.leftShoulder] != null) leftCount++;
    if (pose.landmarks[PoseLandmarkType.rightShoulder] != null) rightCount++;
    if (pose.landmarks[PoseLandmarkType.leftElbow] != null) leftCount++;
    if (pose.landmarks[PoseLandmarkType.rightElbow] != null) rightCount++;

    // Используем сторону с большим количеством видимых точек
    final bool isLeft = leftCount >= rightCount;

    // Возвращаем все необходимые углы
    return _AnglesResult(
      kneeAngle: AngleCalculator.getKneeAngle(pose, isLeft),
      hipAngle: AngleCalculator.getHipAngle(pose, isLeft),
      elbowAngle: AngleCalculator.getElbowAngle(pose, isLeft),
      backAngle: AngleCalculator.getBackAngle(pose),
      kneePastToes: AngleCalculator.isKneePastToes(pose, isLeft),
      backRounded: AngleCalculator.isBackRounded(pose),
    );
  }

  // ============================================================
  // ПРОВЕРКА ТЕХНИКИ ПО ЭТАЛОННЫМ ЗНАЧЕНИЯМ
  // ============================================================
  List<String> _detectErrors(_AnglesResult angles) {
    final errors = <String>[];
    final thr = thresholds[_currentExercise]!;

    switch (_currentExercise) {
      case ExerciseType.squat:
        if (angles.kneeAngle < thr['angle_min']!) {
          errors.add('Слишком глубокий присед');
        } else if (angles.kneeAngle > thr['angle_max']!) {
          errors.add('Недостаточная глубина приседа');
        }
        if (angles.backAngle.abs() > thr['back_angle_max']!) {
          errors.add('Спина округлена, держите корпус прямо');
        }
        if (angles.kneePastToes) {
          errors.add('Колени выходят за носки');
        }
        break;

      case ExerciseType.romanianDeadlift:
        if (angles.hipAngle < thr['angle_min']!) {
          errors.add('Наклон слишком глубокий');
        } else if (angles.hipAngle > thr['angle_max']!) {
          errors.add('Недостаточный наклон');
        }
        if (angles.backAngle.abs() > thr['back_angle_max']!) {
          errors.add('Спина не прямая, округление');
        }
        if (angles.kneePastToes) {
          errors.add('Колени выходят за носки');
        }
        break;

      case ExerciseType.pushup:
        if (angles.elbowAngle < thr['angle_min']!) {
          errors.add('Опускайтесь глубже');
        }
        if (angles.backAngle.abs() > thr['back_angle_max']!) {
          errors.add('Держите тело прямой линией');
        }
        break;
    }
    return errors;
  }

  // ============================================================
  // ПОДСЧЕТ ПОВТОРЕНИЙ
  // ============================================================
  bool _updateCounter(_AnglesResult angles) {
    bool repCompleted = false;

    double currentAngle;
    const upThreshold = 160.0;
    const downThreshold = 90.0;

    switch (_currentExercise) {
      case ExerciseType.squat:
      case ExerciseType.romanianDeadlift:
        currentAngle = angles.kneeAngle;
        break;
      case ExerciseType.pushup:
        currentAngle = angles.elbowAngle;
        break;
    }

    if (_isGoingDown && currentAngle < downThreshold) {
      _isGoingDown = false;
    } else if (!_isGoingDown && currentAngle > upThreshold) {
      _isGoingDown = true;
      _currentRep++;
      repCompleted = true;
    }
    return repCompleted;
  }

  // ============================================================
  // ПОЛУЧЕНИЕ ИТОГОВОГО РЕЗУЛЬТАТА ТРЕНИРОВКИ
  // ============================================================
  WorkoutAnalysis getResult(DateTime startTime, DateTime endTime) {
    final correctReps = _repsHistory.where((r) => r.isCorrect).length;

    double avgScore = 0;
    if (_repsHistory.isNotEmpty) {
      double sum = 0;
      for (final rep in _repsHistory) {
        sum += rep.isCorrect ? 100 : 50;
      }
      avgScore = sum / _repsHistory.length;
    }

    return WorkoutAnalysis(
      exerciseType: _currentExercise,
      totalReps: _currentRep,
      correctReps: correctReps,
      averageScore: avgScore,
      reps: _repsHistory,
      startTime: startTime,
      endTime: endTime,
    );
  }

  // ============================================================
  // СБРОС СОСТОЯНИЯ ДЛЯ НОВОЙ ТРЕНИРОВКИ
  // ============================================================
  void reset() {
    _currentRep = 0;
    _isGoingDown = true;
    _repsHistory.clear();
    _currentRepErrors.clear();
    _isCurrentRepCorrect = true;
  }
}

// ============================================================
// ВСПОМОГАТЕЛЬНЫЙ КЛАСС ДЛЯ ХРАНЕНИЯ УГЛОВ
// ============================================================
class _AnglesResult {
  final double kneeAngle;
  final double hipAngle;
  final double elbowAngle;
  final double backAngle;
  final bool kneePastToes;
  final bool backRounded;

  _AnglesResult({
    required this.kneeAngle,
    required this.hipAngle,
    required this.elbowAngle,
    required this.backAngle,
    required this.kneePastToes,
    required this.backRounded,
  });
}