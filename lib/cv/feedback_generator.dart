import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';


class FeedbackGenerator {
  final FlutterTts _tts = FlutterTts();

  // Настройки
  bool voiceEnabled = true;
  bool hapticEnabled = true;

  FeedbackGenerator() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('ru');
    await _tts.setSpeechRate(0.5);
    await _tts.setPitch(1.0);
  }

  /// Генерация обратной связи при ошибке
  Future<void> onError(String error, BuildContext context) async {
    // 1. Визуальная обратная связь (SnackBar)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 8),
            Expanded(child: Text(error)),
          ],
        ),
        backgroundColor: Colors.red.shade900,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    // 2. Голосовая обратная связь
    if (voiceEnabled) {
      await _tts.speak(error);
    }

    // 3. Вибрация
    if (hapticEnabled) {
      HapticFeedback.heavyImpact();
    }
  }

  /// Обратная связь при правильном выполнении
  Future<void> onCorrectRep(int repCount, BuildContext context) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Text('Повторение $repCount ✅ Отлично!'),
          ],
        ),
        backgroundColor: Colors.green.shade800,
        duration: const Duration(milliseconds: 800),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (voiceEnabled && repCount % 5 == 0) {
      await _tts.speak('Отлично! Уже $repCount повторений');
    }
  }

  /// Итоговая обратная связь после тренировки
  Future<void> onWorkoutComplete(dynamic analysis, BuildContext context) async {
    final successRate = analysis.successRate;
    final message = successRate >= 80
        ? 'Поздравляю! ${successRate.toStringAsFixed(0)}% правильных повторений. Отличная работа!'
        : 'Хорошая тренировка! ${successRate.toStringAsFixed(0)}% правильных повторений. В следующий раз будет лучше!';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue.shade800,
        duration: const Duration(seconds: 4),
      ),
    );

    if (voiceEnabled) {
      await _tts.speak(message);
    }
  }

  /// Текстовое описание ошибки для отображения на экране
  static String getErrorText(String error) {
    switch (error) {
    // Приседания
      case 'Колени выходят за носки':
        return '❌ Колени вперед! Отодвинь таз назад';
      case 'Спина округлена, держите корпус прямо':
        return '🦴 Выпрями спину! Грудью вперед';
      case 'Недостаточная глубина приседа':
        return '📉 Приседай глубже до 90°';
      case 'Слишком глубокий присед':
        return '⚠️ Не приседай так глубоко';

    // Отжимания
      case 'Опускайтесь глубже':
        return '📉 Опускайся ниже';
      case 'Держите тело прямой линией':
        return '📏 Держи тело прямо (прогиб в спине)';

    // Румынская тяга
      case 'Наклон слишком глубокий':
        return '⚠️ Наклоняйся не так глубоко';
      case 'Недостаточный наклон':
        return '📉 Наклоняйся ниже';
      case 'Спина не прямая, округление':
        return '🦴 Держи спину прямой';

      default:
        return error;
    }
  }

  void dispose() {
    _tts.stop();
  }
}