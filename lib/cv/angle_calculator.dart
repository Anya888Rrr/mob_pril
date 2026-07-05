import 'dart:math';
import 'package:google_ml_kit/google_ml_kit.dart';

class AngleCalculator {

  /// Расчет угла между тремя точками
  static double calculateAngle(PoseLandmark a, PoseLandmark b, PoseLandmark c) {
    final baX = a.x - b.x;
    final baY = a.y - b.y;
    final bcX = c.x - b.x;
    final bcY = c.y - b.y;

    final dot = baX * bcX + baY * bcY;
    final magBA = sqrt(baX * baX + baY * baY);
    final magBC = sqrt(bcX * bcX + bcY * bcY);

    if (magBA == 0 || magBC == 0) {
      return 0;
    }

    final angleRad = acos(dot / (magBA * magBC));
    return angleRad * 180 / pi;
  }

  /// Угол в колене
  static double getKneeAngle(Pose pose, bool isLeft) {
    final hip = isLeft
        ? pose.landmarks[PoseLandmarkType.leftHip]
        : pose.landmarks[PoseLandmarkType.rightHip];
    final knee = isLeft
        ? pose.landmarks[PoseLandmarkType.leftKnee]
        : pose.landmarks[PoseLandmarkType.rightKnee];
    final ankle = isLeft
        ? pose.landmarks[PoseLandmarkType.leftAnkle]
        : pose.landmarks[PoseLandmarkType.rightAnkle];

    if (hip == null || knee == null || ankle == null) {
      return 0;
    }

    return calculateAngle(hip, knee, ankle);
  }

  /// Угол в тазобедренном суставе
  static double getHipAngle(Pose pose, bool isLeft) {
    final shoulder = isLeft
        ? pose.landmarks[PoseLandmarkType.leftShoulder]
        : pose.landmarks[PoseLandmarkType.rightShoulder];
    final hip = isLeft
        ? pose.landmarks[PoseLandmarkType.leftHip]
        : pose.landmarks[PoseLandmarkType.rightHip];
    final knee = isLeft
        ? pose.landmarks[PoseLandmarkType.leftKnee]
        : pose.landmarks[PoseLandmarkType.rightKnee];

    if (shoulder == null || hip == null || knee == null) {
      return 0;
    }

    return calculateAngle(shoulder, hip, knee);
  }

  /// Угол в локте
  static double getElbowAngle(Pose pose, bool isLeft) {
    final shoulder = isLeft
        ? pose.landmarks[PoseLandmarkType.leftShoulder]
        : pose.landmarks[PoseLandmarkType.rightShoulder];
    final elbow = isLeft
        ? pose.landmarks[PoseLandmarkType.leftElbow]
        : pose.landmarks[PoseLandmarkType.rightElbow];
    final wrist = isLeft
        ? pose.landmarks[PoseLandmarkType.leftWrist]
        : pose.landmarks[PoseLandmarkType.rightWrist];

    if (shoulder == null || elbow == null || wrist == null) {
      return 0;
    }

    return calculateAngle(shoulder, elbow, wrist);
  }

  /// Угол наклона спины
  static double getBackAngle(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
    final rightHip = pose.landmarks[PoseLandmarkType.rightHip];

    if (leftShoulder == null || rightShoulder == null ||
        leftHip == null || rightHip == null) {
      return 0;
    }

    final midShoulderX = (leftShoulder.x + rightShoulder.x) / 2;
    final midShoulderY = (leftShoulder.y + rightShoulder.y) / 2;
    final midHipX = (leftHip.x + rightHip.x) / 2;
    final midHipY = (leftHip.y + rightHip.y) / 2;

    final dx = midShoulderX - midHipX;
    final dy = midShoulderY - midHipY;

    final angleRad = atan2(dx, dy);
    return angleRad * 180 / pi;
  }

  /// Проверка: колени не выходят за носки
  static bool isKneePastToes(Pose pose, bool isLeft) {
    final knee = isLeft
        ? pose.landmarks[PoseLandmarkType.leftKnee]
        : pose.landmarks[PoseLandmarkType.rightKnee];
    final ankle = isLeft
        ? pose.landmarks[PoseLandmarkType.leftAnkle]
        : pose.landmarks[PoseLandmarkType.rightAnkle];

    if (knee == null || ankle == null) {
      return false;
    }

    return knee.x > ankle.x;
  }

  /// Проверка: спина прямая (не округлена)
  static bool isBackRounded(Pose pose) {
    final backAngle = getBackAngle(pose);
    // Если угол больше 15° от вертикали — спина округлена
    return backAngle.abs() > 15;
  }
}