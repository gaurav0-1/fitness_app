import 'sleep_data.dart';
import 'workout_session.dart';

class RecoveryIndex {
  final String id;
  final DateTime date;
  final double overallScore; // 0-100
  final double sleepScore; // 0-100
  final double workoutRecoveryScore; // 0-100
  final double stressScore; // 0-100
  final SleepData? sleepData;
  final WorkoutSession? previousWorkout;
  final String recommendation;
  final List<String> recoveryTips;
  final Map<String, double> detailedScores;

  RecoveryIndex({
    required this.id,
    required this.date,
    required this.overallScore,
    required this.sleepScore,
    required this.workoutRecoveryScore,
    required this.stressScore,
    this.sleepData,
    this.previousWorkout,
    required this.recommendation,
    required this.recoveryTips,
    required this.detailedScores,
  }) : assert(id.isNotEmpty, 'ID cannot be empty'),
       assert(overallScore >= 0 && overallScore <= 100, 'Overall score must be between 0 and 100'),
       assert(sleepScore >= 0 && sleepScore <= 100, 'Sleep score must be between 0 and 100'),
       assert(workoutRecoveryScore >= 0 && workoutRecoveryScore <= 100, 'Workout recovery score must be between 0 and 100'),
       assert(stressScore >= 0 && stressScore <= 100, 'Stress score must be between 0 and 100');

  factory RecoveryIndex.fromJson(Map<String, dynamic> json) {
    try {
      return RecoveryIndex(
        id: json['id']?.toString() ?? '',
        date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        overallScore: (json['overallScore'] is double) 
            ? json['overallScore'] 
            : double.tryParse(json['overallScore']?.toString() ?? '0') ?? 0.0,
        sleepScore: (json['sleepScore'] is double) 
            ? json['sleepScore'] 
            : double.tryParse(json['sleepScore']?.toString() ?? '0') ?? 0.0,
        workoutRecoveryScore: (json['workoutRecoveryScore'] is double) 
            ? json['workoutRecoveryScore'] 
            : double.tryParse(json['workoutRecoveryScore']?.toString() ?? '0') ?? 0.0,
        stressScore: (json['stressScore'] is double) 
            ? json['stressScore'] 
            : double.tryParse(json['stressScore']?.toString() ?? '0') ?? 0.0,
        sleepData: json['sleepData'] != null ? SleepData.fromJson(json['sleepData']) : null,
        previousWorkout: json['previousWorkout'] != null ? WorkoutSession.fromJson(json['previousWorkout']) : null,
        recommendation: json['recommendation']?.toString() ?? '',
        recoveryTips: (json['recoveryTips'] as List?)?.map((e) => e.toString()).toList() ?? [],
        detailedScores: (json['detailedScores'] as Map<String, dynamic>?)?.map(
          (key, value) => MapEntry(key, (value is double) ? value : double.tryParse(value.toString()) ?? 0.0)
        ) ?? {},
      );
    } catch (e) {
      print('RecoveryIndex.fromJson: Error parsing recovery index JSON: $e');
      print('RecoveryIndex.fromJson: JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'overallScore': overallScore,
      'sleepScore': sleepScore,
      'workoutRecoveryScore': workoutRecoveryScore,
      'stressScore': stressScore,
      'sleepData': sleepData?.toJson(),
      'previousWorkout': previousWorkout?.toJson(),
      'recommendation': recommendation,
      'recoveryTips': recoveryTips,
      'detailedScores': detailedScores,
    };
  }

  // Get recovery status based on overall score
  RecoveryStatus get recoveryStatus {
    if (overallScore >= 80) return RecoveryStatus.excellent;
    if (overallScore >= 60) return RecoveryStatus.good;
    if (overallScore >= 40) return RecoveryStatus.moderate;
    if (overallScore >= 20) return RecoveryStatus.poor;
    return RecoveryStatus.critical;
  }

  // Get recovery status color
  String get recoveryStatusColor {
    switch (recoveryStatus) {
      case RecoveryStatus.excellent:
        return 'green';
      case RecoveryStatus.good:
        return 'blue';
      case RecoveryStatus.moderate:
        return 'orange';
      case RecoveryStatus.poor:
        return 'red';
      case RecoveryStatus.critical:
        return 'darkred';
    }
  }

  // Get recovery status description
  String get recoveryStatusDescription {
    switch (recoveryStatus) {
      case RecoveryStatus.excellent:
        return 'Excellent Recovery';
      case RecoveryStatus.good:
        return 'Good Recovery';
      case RecoveryStatus.moderate:
        return 'Moderate Recovery';
      case RecoveryStatus.poor:
        return 'Poor Recovery';
      case RecoveryStatus.critical:
        return 'Critical Recovery';
    }
  }

  // Get workout intensity recommendation
  String get workoutIntensityRecommendation {
    switch (recoveryStatus) {
      case RecoveryStatus.excellent:
        return 'High intensity workouts recommended';
      case RecoveryStatus.good:
        return 'Moderate to high intensity workouts';
      case RecoveryStatus.moderate:
        return 'Light to moderate intensity workouts';
      case RecoveryStatus.poor:
        return 'Light workouts or active recovery';
      case RecoveryStatus.critical:
        return 'Rest day or very light activity only';
    }
  }

  // Get sleep recommendation
  String get sleepRecommendation {
    if (sleepScore >= 80) {
      return 'Maintain your current sleep routine';
    } else if (sleepScore >= 60) {
      return 'Try to get 30 minutes more sleep tonight';
    } else if (sleepScore >= 40) {
      return 'Aim for 7-8 hours of quality sleep';
    } else {
      return 'Prioritize sleep - aim for 8+ hours with good sleep hygiene';
    }
  }
}

enum RecoveryStatus {
  excellent,
  good,
  moderate,
  poor,
  critical,
}

