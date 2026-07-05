import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import '../cv/exercise_model.dart';
import 'training/instruction_screen.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String lessonId;
  final String videoUrl;
  final String? lessonTitle;

  const VideoPlayerScreen({
    super.key,
    required this.lessonId,
    required this.videoUrl,
    this.lessonTitle,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  String? _error;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  Future<void> _loadVideo() async {
    if (_isDisposed) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      if (_isDisposed) return;
      await _disposeControllers();
      if (_isDisposed) return;
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _videoPlayerController!.initialize();
      if (_isDisposed || !mounted) {
        await _disposeControllers();
        return;
      }
      if (mounted && !_isDisposed) {
        setState(() {
          _chewieController = ChewieController(
            videoPlayerController: _videoPlayerController!,
            autoPlay: true,
            looping: false,
            aspectRatio: 16 / 9,
            allowFullScreen: true,
            allowMuting: true,
            allowPlaybackSpeedChanging: true,
            errorBuilder: (context, errorMessage) {
              return _buildErrorContent(errorMessage);
            },
          );
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!_isDisposed && mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString();
        });
      }
      await _disposeControllers();
    }
  }

  Future<void> _disposeControllers() async {
    try {
      if (_videoPlayerController != null) {
        try {
          await _videoPlayerController!.pause();
        } catch (_) {}
      }
      if (_chewieController != null) {
        try {
          _chewieController!.dispose();
        } catch (_) {}
        _chewieController = null;
      }
      if (_videoPlayerController != null) {
        try {
          await _videoPlayerController!.dispose();
        } catch (_) {}
        _videoPlayerController = null;
      }
    } catch (_) {}
  }

  Future<void> _retryVideo() async {
    if (_isDisposed) return;
    await _disposeControllers();
    if (!_isDisposed) {
      _loadVideo();
    }
  }

  ExerciseType _getExerciseType() {
    final title = widget.lessonTitle?.toLowerCase() ?? '';
    if (title.contains('присед') || title.contains('squat')) {
      return ExerciseType.squat;
    }
    if (title.contains('отжим') || title.contains('pushup')) {
      return ExerciseType.pushup;
    }
    if (title.contains('тяг') || title.contains('румын')) {
      return ExerciseType.romanianDeadlift;
    }
    return ExerciseType.squat;
  }

  String _getWorkoutName() {
    return widget.lessonTitle ?? 'Тренировка';
  }

  void _startAiWorkout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InstructionScreen(
          exerciseType: _getExerciseType(),
          workoutName: _getWorkoutName(),
          videoUrl: widget.videoUrl,
        ),
      ),
    );
  }

  Widget _buildErrorContent(String errorMessage) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
              const SizedBox(height: 16),
              const Text(
                'Video playback error',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(errorMessage, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _retryVideo,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              // ✅ ЗЕЛЁНАЯ КНОПКА ТОЖЕ ДОЛЖНА БЫТЬ ДАЖЕ ПРИ ОШИБКЕ ВИДЕО!
              _buildAnalyzeButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyzeButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      child: ElevatedButton.icon(
        onPressed: _startAiWorkout,
        icon: const Icon(Icons.camera, size: 28),
        label: const Text(
          'Запустить анализ движений',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Session'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_error != null) {
      return _buildErrorContent(_error!);
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_chewieController == null) {
      return const Center(child: Text('No video available'));
    }

    return Column(
      children: [
        // ✅ ЗЕЛЁНАЯ КНОПКА СВЕРХУ
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade800, Colors.green.shade600],
            ),
          ),
          child: ElevatedButton.icon(
            onPressed: _startAiWorkout,
            icon: const Icon(Icons.camera, size: 28),
            label: const Text(
              'Запустить анализ движений',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.green.shade800,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: Chewie(controller: _chewieController!),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _isDisposed = true;
    _chewieController?.dispose();
    _videoPlayerController?.dispose();
    super.dispose();
  }
}