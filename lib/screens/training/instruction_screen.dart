import 'package:flutter/material.dart';
import '../../../../cv/exercise_model.dart';
import '../../../../cv/workout_execution_screen.dart';

class InstructionScreen extends StatelessWidget {
  final ExerciseType exerciseType;
  final String workoutName;
  final String videoUrl;

  const InstructionScreen({
    super.key,
    required this.exerciseType,
    required this.workoutName,
    required this.videoUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Подготовка к тренировке'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fitness_center, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            Text(
              'Упражнение: $workoutName',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'Инструкция по выполнению:',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WorkoutExecutionScreen(
                      exerciseType: exerciseType,
                      workoutName: workoutName,
                    ),
                  ),
                );
              },
              child: const Text('Начать тренировку'),
            ),
          ],
        ),
      ),
    );
  }
}