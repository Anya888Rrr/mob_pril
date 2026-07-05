import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';

class PoseDetectorHelper {
  final PoseDetector _detector;
  bool _isProcessing = false;

  PoseDetectorHelper() : _detector = GoogleMlKit.vision.poseDetector();

  /// Детекция позы на изображении с камеры
  Future<Pose?> detectFromCamera(CameraImage image, CameraDescription camera) async {
    if (_isProcessing) return null;
    _isProcessing = true;

    try {
      final inputImage = _convertCameraImage(image, camera);
      if (inputImage == null) return null;

      final poses = await _detector.processImage(inputImage);
      return poses.isEmpty ? null : poses.first;
    } catch (e) {
      debugPrint('Ошибка детекции позы: $e');
      return null;
    } finally {
      _isProcessing = false;
    }
  }

  InputImage? _convertCameraImage(CameraImage image, CameraDescription camera) {
    try {
      // Конвертируем CameraImage в байты
      final bytes = _concatenatePlanes(image.planes);

      // Определяем формат изображения
      InputImageFormat format;
      switch (image.format.group) {
        case ImageFormatGroup.yuv420:
          format = InputImageFormat.nv21;
          break;
        case ImageFormatGroup.nv21:
          format = InputImageFormat.nv21;
          break;
        default:
          format = InputImageFormat.nv21;
      }

      final metadata = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: _getRotationAngle(camera),
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      );

      return InputImage.fromBytes(bytes: bytes, metadata: metadata);
    } catch (e) {
      debugPrint('Ошибка конвертации: $e');
      return null;
    }
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final totalBytes = planes.fold<int>(0, (sum, plane) => sum + plane.bytes.length);
    final bytes = Uint8List(totalBytes);
    int offset = 0;
    for (final plane in planes) {
      bytes.setRange(offset, offset + plane.bytes.length, plane.bytes);
      offset += plane.bytes.length;
    }
    return bytes;
  }

  InputImageRotation _getRotationAngle(CameraDescription camera) {
    switch (camera.sensorOrientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  /// Отрисовка скелета на Canvas
  static void drawSkeleton(Canvas canvas, Size size, Pose pose, {List<int>? errorPoints}) {
    final paintGreen = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintRed = Paint()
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

    for (final connection in connections) {
      final start = pose.landmarks[connection.$1];
      final end = pose.landmarks[connection.$2];
      if (start == null || end == null) continue;

      final startPoint = Offset(start.x * size.width, start.y * size.height);
      final endPoint = Offset(end.x * size.width, end.y * size.height);

      final isError = errorPoints?.contains(connection.$1.index) == true ||
          errorPoints?.contains(connection.$2.index) == true;

      canvas.drawLine(startPoint, endPoint, isError ? paintRed : paintGreen);
    }

    for (final entry in pose.landmarks.entries) {
      final landmark = entry.value;
      if (landmark == null) continue;

      final point = Offset(landmark.x * size.width, landmark.y * size.height);
      canvas.drawCircle(point, 6, pointPaint);

      if (errorPoints?.contains(entry.key.index) == true) {
        canvas.drawCircle(point, 9, Paint()..color = Colors.red..style = PaintingStyle.stroke);
      }
    }
  }

  void dispose() {
    _detector.close();
  }
}