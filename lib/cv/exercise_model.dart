// Типы упражнений
enum ExerciseType {
  squat,        // приседания
  romanianDeadlift, // румынская тяга
  pushup,       // отжимания
}

// Результат анализа одного повторения
class RepAnalysis {
  final int repNumber;
  final double kneeAngle;      // угол в колене (для приседаний/тяги)
  final double hipAngle;       // угол в тазе
  final double elbowAngle;     // угол в локте (для отжиманий)
  final double backAngle;      // угол наклона спины
  final List<String> errors;
  final bool isCorrect;
  final DateTime timestamp;

  RepAnalysis({
    required this.repNumber,
    required this.kneeAngle,
    required this.hipAngle,
    required this.elbowAngle,
    required this.backAngle,
    required this.errors,
    required this.isCorrect,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'repNumber': repNumber,
    'kneeAngle': kneeAngle,
    'hipAngle': hipAngle,
    'elbowAngle': elbowAngle,
    'backAngle': backAngle,
    'errors': errors,
    'isCorrect': isCorrect,
    'timestamp': timestamp.toIso8601String(),
  };
}

// Результат всей тренировки
class WorkoutAnalysis {
  final ExerciseType exerciseType;
  final int totalReps;
  final int correctReps;
  final double averageScore;
  final List<RepAnalysis> reps;
  final DateTime startTime;
  final DateTime endTime;

  WorkoutAnalysis({
    required this.exerciseType,
    required this.totalReps,
    required this.correctReps,
    required this.averageScore,
    required this.reps,
    required this.startTime,
    required this.endTime,
  });

  double get successRate => totalReps > 0 ? correctReps / totalReps * 100 : 0;

  Map<String, dynamic> toJson() => {
    'exerciseType': exerciseType.name,
    'totalReps': totalReps,
    'correctReps': correctReps,
    'averageScore': averageScore,
    'successRate': successRate,
    'reps': reps.map((r) => r.toJson()).toList(),
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
  };
}