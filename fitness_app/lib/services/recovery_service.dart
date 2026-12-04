import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sleep_data.dart';
import '../models/recovery_index.dart';
import '../models/workout_session.dart';
import 'session_service.dart';

class RecoveryService {
  static const String _sleepDataKey = 'sleep_data';
  static const String _recoveryIndexKey = 'recovery_index';

  // Save sleep data
  static Future<void> saveSleepData(SleepData sleepData) async {
    try {
      print('RecoveryService: Saving sleep data for ${sleepData.date}');
      
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        throw Exception('Failed to get SharedPreferences instance');
      }
      
      final sleepDataList = await getSleepData();
      
      // Remove existing data for the same date
      sleepDataList.removeWhere((data) => 
          data.date.year == sleepData.date.year &&
          data.date.month == sleepData.date.month &&
          data.date.day == sleepData.date.day);
      
      sleepDataList.add(sleepData);
      
      // Sort by date (newest first)
      sleepDataList.sort((a, b) => b.date.compareTo(a.date));
      
      final sleepDataJson = sleepDataList.map((s) => s.toJson()).toList();
      final jsonString = jsonEncode(sleepDataJson);
      
      final success = await prefs.setString(_sleepDataKey, jsonString);
      
      if (!success) {
        throw Exception('Failed to save sleep data to SharedPreferences');
      }
      
      print('RecoveryService: Sleep data saved successfully');
    } catch (e) {
      print('RecoveryService: Error saving sleep data: $e');
      rethrow;
    }
  }

  // Get all sleep data
  static Future<List<SleepData>> getSleepData() async {
    try {
      print('RecoveryService: Getting sleep data');
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        print('RecoveryService: Failed to get SharedPreferences instance for reading');
        return [];
      }
      
      final sleepDataString = prefs.getString(_sleepDataKey);
      
      if (sleepDataString == null) {
        print('RecoveryService: No sleep data found, returning empty list');
        return [];
      }
      
      try {
        final sleepDataJson = jsonDecode(sleepDataString) as List;
        print('RecoveryService: Decoded ${sleepDataJson.length} sleep data entries from JSON');
        
        final sleepData = sleepDataJson.map((json) => SleepData.fromJson(json)).toList();
        print('RecoveryService: Successfully parsed ${sleepData.length} sleep data entries');
        
        return sleepData;
      } catch (parseError) {
        print('RecoveryService: Error parsing sleep data JSON: $parseError');
        return [];
      }
    } catch (e) {
      print('RecoveryService: Error getting sleep data: $e');
      return [];
    }
  }

  // Get sleep data for a specific date
  static Future<SleepData?> getSleepDataForDate(DateTime date) async {
    try {
      final sleepDataList = await getSleepData();
      
      for (final sleepData in sleepDataList) {
        if (sleepData.date.year == date.year &&
            sleepData.date.month == date.month &&
            sleepData.date.day == date.day) {
          return sleepData;
        }
      }
      
      return null;
    } catch (e) {
      print('RecoveryService: Error getting sleep data for date: $e');
      return null;
    }
  }

  // Calculate comprehensive recovery index
  static Future<RecoveryIndex> calculateRecoveryIndex({
    SleepData? sleepData,
    WorkoutSession? previousWorkout,
    double? stressLevel, // 1-10 scale
  }) async {
    try {
      print('RecoveryService: Calculating recovery index');
      
      // Get sleep data for today if not provided
      if (sleepData == null) {
        sleepData = await getSleepDataForDate(DateTime.now());
      }
      
      // Get previous workout if not provided
      if (previousWorkout == null) {
        final sessions = await SessionService.getWorkoutSessions();
        if (sessions.isNotEmpty) {
          sessions.sort((a, b) => b.date.compareTo(a.date));
          previousWorkout = sessions.first;
        }
      }
      
      // Calculate individual scores
      final sleepScore = _calculateSleepScore(sleepData);
      final workoutRecoveryScore = _calculateWorkoutRecoveryScore(previousWorkout);
      final stressScore = _calculateStressScore(stressLevel ?? 5.0);
      
      // Calculate overall score with weighted average
      final overallScore = (sleepScore * 0.4 + workoutRecoveryScore * 0.4 + stressScore * 0.2);
      
      // Generate recommendation and tips
      final recommendation = _generateRecommendation(overallScore, sleepScore, workoutRecoveryScore, stressScore);
      final recoveryTips = _generateRecoveryTips(overallScore, sleepScore, workoutRecoveryScore, stressScore);
      
      // Create detailed scores map
      final detailedScores = {
        'sleep_duration': sleepData?.sleepHours ?? 0.0,
        'sleep_quality': sleepData?.sleepQuality.toDouble() ?? 0.0,
        'sleep_efficiency': sleepData?.sleepEfficiency ?? 0.0,
        'workout_intensity': previousWorkout?.caloriesBurned.toDouble() ?? 0.0,
        'workout_duration': previousWorkout?.durationMinutes.toDouble() ?? 0.0,
        'stress_level': stressLevel ?? 5.0,
      };
      
      final recoveryIndex = RecoveryIndex(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        overallScore: overallScore,
        sleepScore: sleepScore,
        workoutRecoveryScore: workoutRecoveryScore,
        stressScore: stressScore,
        sleepData: sleepData,
        previousWorkout: previousWorkout,
        recommendation: recommendation,
        recoveryTips: recoveryTips,
        detailedScores: detailedScores,
      );
      
      // Save the recovery index
      await saveRecoveryIndex(recoveryIndex);
      
      print('RecoveryService: Recovery index calculated: ${overallScore.toStringAsFixed(1)}%');
      return recoveryIndex;
    } catch (e) {
      print('RecoveryService: Error calculating recovery index: $e');
      rethrow;
    }
  }

  // Calculate sleep score (0-100)
  static double _calculateSleepScore(SleepData? sleepData) {
    if (sleepData == null) return 0.0;
    
    double score = 0.0;
    
    // Sleep duration score (40% weight)
    final durationScore = _getSleepDurationScore(sleepData.sleepHours);
    score += durationScore * 0.4;
    
    // Sleep quality score (30% weight)
    final qualityScore = (sleepData.sleepQuality / 10.0) * 100;
    score += qualityScore * 0.3;
    
    // Sleep efficiency score (20% weight)
    final efficiencyScore = sleepData.sleepEfficiency * 100;
    score += efficiencyScore * 0.2;
    
    // Sleep stage balance score (10% weight)
    final stageScore = _getSleepStageScore(sleepData);
    score += stageScore * 0.1;
    
    return score.clamp(0.0, 100.0);
  }

  // Get sleep duration score
  static double _getSleepDurationScore(double sleepHours) {
    if (sleepHours >= 7.0 && sleepHours <= 9.0) {
      return 100.0; // Optimal
    } else if (sleepHours >= 6.0 && sleepHours < 7.0) {
      return 80.0; // Good
    } else if (sleepHours >= 5.0 && sleepHours < 6.0) {
      return 60.0; // Moderate
    } else if (sleepHours >= 4.0 && sleepHours < 5.0) {
      return 40.0; // Poor
    } else if (sleepHours > 9.0) {
      return 70.0; // Oversleeping
    } else {
      return 20.0; // Very poor
    }
  }

  // Get sleep stage score
  static double _getSleepStageScore(SleepData sleepData) {
    final totalSleepMinutes = sleepData.deepSleepMinutes + sleepData.remSleepMinutes + sleepData.lightSleepMinutes;
    if (totalSleepMinutes == 0) return 0.0;
    
    final deepSleepRatio = sleepData.deepSleepMinutes / totalSleepMinutes;
    final remSleepRatio = sleepData.remSleepMinutes / totalSleepMinutes;
    final lightSleepRatio = sleepData.lightSleepMinutes / totalSleepMinutes;
    
    // Ideal ratios: Deep 20%, REM 20%, Light 60%
    final deepScore = (1.0 - (deepSleepRatio - 0.2).abs() * 5) * 100;
    final remScore = (1.0 - (remSleepRatio - 0.2).abs() * 5) * 100;
    final lightScore = (1.0 - (lightSleepRatio - 0.6).abs() * 2) * 100;
    
    return (deepScore + remScore + lightScore) / 3.0;
  }

  // Calculate workout recovery score (0-100)
  static double _calculateWorkoutRecoveryScore(WorkoutSession? workout) {
    if (workout == null) return 100.0; // No workout = full recovery
    
    // Calculate recovery time needed based on workout intensity
    final intensity = workout.caloriesBurned / workout.durationMinutes; // calories per minute
    final hoursSinceWorkout = DateTime.now().difference(workout.date).inHours;
    
    // Recovery time calculation (in hours)
    double recoveryTimeNeeded = 24.0; // Base recovery time
    
    if (intensity > 8.0) {
      recoveryTimeNeeded = 48.0; // High intensity
    } else if (intensity > 6.0) {
      recoveryTimeNeeded = 36.0; // Medium-high intensity
    } else if (intensity > 4.0) {
      recoveryTimeNeeded = 24.0; // Medium intensity
    } else {
      recoveryTimeNeeded = 12.0; // Low intensity
    }
    
    // Calculate recovery percentage
    final recoveryPercentage = (hoursSinceWorkout / recoveryTimeNeeded).clamp(0.0, 1.0);
    
    // Factor in workout duration and calories
    final durationFactor = (workout.durationMinutes / 60.0).clamp(0.5, 2.0);
    final caloriesFactor = (workout.caloriesBurned / 300.0).clamp(0.5, 2.0);
    
    final adjustedRecovery = recoveryPercentage * durationFactor * caloriesFactor;
    
    return (adjustedRecovery * 100).clamp(0.0, 100.0);
  }

  // Calculate stress score (0-100)
  static double _calculateStressScore(double stressLevel) {
    // Convert stress level (1-10) to score (0-100)
    // Lower stress = higher score
    return (10.0 - stressLevel) * 10.0;
  }

  // Generate recommendation based on scores
  static String _generateRecommendation(double overallScore, double sleepScore, double workoutRecoveryScore, double stressScore) {
    if (overallScore >= 80) {
      return 'Excellent recovery! Your body is well-rested and ready for intense workouts.';
    } else if (overallScore >= 60) {
      return 'Good recovery. You can handle moderate to high intensity workouts today.';
    } else if (overallScore >= 40) {
      return 'Moderate recovery. Focus on light to moderate intensity workouts.';
    } else if (overallScore >= 20) {
      return 'Poor recovery. Consider light workouts or active recovery today.';
    } else {
      return 'Critical recovery. Take a rest day and prioritize sleep and nutrition.';
    }
  }

  // Generate recovery tips based on scores
  static List<String> _generateRecoveryTips(double overallScore, double sleepScore, double workoutRecoveryScore, double stressScore) {
    final tips = <String>[];
    
    if (sleepScore < 60) {
      tips.add('Improve sleep quality by maintaining a consistent bedtime routine');
      tips.add('Avoid screens 1 hour before bed and keep your bedroom cool and dark');
    }
    
    if (workoutRecoveryScore < 60) {
      tips.add('Allow more time between intense workouts for proper recovery');
      tips.add('Include active recovery activities like walking or light stretching');
    }
    
    if (stressScore < 60) {
      tips.add('Practice stress management techniques like meditation or deep breathing');
      tips.add('Consider reducing training intensity during high-stress periods');
    }
    
    if (overallScore < 40) {
      tips.add('Prioritize hydration and proper nutrition');
      tips.add('Consider taking a complete rest day');
      tips.add('Focus on sleep hygiene and stress reduction');
    }
    
    // Add general tips if no specific issues
    if (tips.isEmpty) {
      tips.add('Maintain your current routine - you\'re doing great!');
      tips.add('Continue to monitor your recovery metrics');
    }
    
    return tips;
  }

  // Save recovery index
  static Future<void> saveRecoveryIndex(RecoveryIndex recoveryIndex) async {
    try {
      print('RecoveryService: Saving recovery index for ${recoveryIndex.date}');
      
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        throw Exception('Failed to get SharedPreferences instance');
      }
      
      final recoveryIndexList = await getRecoveryIndexHistory();
      
      // Remove existing data for the same date
      recoveryIndexList.removeWhere((data) => 
          data.date.year == recoveryIndex.date.year &&
          data.date.month == recoveryIndex.date.month &&
          data.date.day == recoveryIndex.date.day);
      
      recoveryIndexList.add(recoveryIndex);
      
      // Sort by date (newest first)
      recoveryIndexList.sort((a, b) => b.date.compareTo(a.date));
      
      // Keep only last 30 days
      if (recoveryIndexList.length > 30) {
        recoveryIndexList.removeRange(30, recoveryIndexList.length);
      }
      
      final recoveryIndexJson = recoveryIndexList.map((r) => r.toJson()).toList();
      final jsonString = jsonEncode(recoveryIndexJson);
      
      final success = await prefs.setString(_recoveryIndexKey, jsonString);
      
      if (!success) {
        throw Exception('Failed to save recovery index to SharedPreferences');
      }
      
      print('RecoveryService: Recovery index saved successfully');
    } catch (e) {
      print('RecoveryService: Error saving recovery index: $e');
      rethrow;
    }
  }

  // Get recovery index history
  static Future<List<RecoveryIndex>> getRecoveryIndexHistory() async {
    try {
      print('RecoveryService: Getting recovery index history');
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        print('RecoveryService: Failed to get SharedPreferences instance for reading');
        return [];
      }
      
      final recoveryIndexString = prefs.getString(_recoveryIndexKey);
      
      if (recoveryIndexString == null) {
        print('RecoveryService: No recovery index found, returning empty list');
        return [];
      }
      
      try {
        final recoveryIndexJson = jsonDecode(recoveryIndexString) as List;
        print('RecoveryService: Decoded ${recoveryIndexJson.length} recovery index entries from JSON');
        
        final recoveryIndexList = recoveryIndexJson.map((json) => RecoveryIndex.fromJson(json)).toList();
        print('RecoveryService: Successfully parsed ${recoveryIndexList.length} recovery index entries');
        
        return recoveryIndexList;
      } catch (parseError) {
        print('RecoveryService: Error parsing recovery index JSON: $parseError');
        return [];
      }
    } catch (e) {
      print('RecoveryService: Error getting recovery index history: $e');
      return [];
    }
  }

  // Get average recovery score for the last N days
  static Future<double> getAverageRecoveryScore(int days) async {
    try {
      final recoveryHistory = await getRecoveryIndexHistory();
      if (recoveryHistory.isEmpty) return 0.0;
      
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      final recentRecovery = recoveryHistory.where((r) => r.date.isAfter(cutoffDate)).toList();
      
      if (recentRecovery.isEmpty) return 0.0;
      
      final totalScore = recentRecovery.fold(0.0, (sum, r) => sum + r.overallScore);
      return totalScore / recentRecovery.length;
    } catch (e) {
      print('RecoveryService: Error getting average recovery score: $e');
      return 0.0;
    }
  }
}

