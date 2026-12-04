import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout_session.dart';
import '../models/workout.dart';
import '../models/exercise.dart';

class SessionService {
  static const String _sessionsKey = 'workout_sessions';
  static const String _lastWorkoutDateKey = 'last_workout_date';

  // Save workout session
  static Future<void> saveWorkoutSession(WorkoutSession session) async {
    try {
      // Validate session data
      if (session.workoutName.isEmpty || session.muscleGroup.isEmpty) {
        throw Exception('Invalid session data: workout name or muscle group is empty');
      }
      
      print('SessionService: Saving workout session: ${session.workoutName}');
      print('SessionService: Session details: ${session.muscleGroup}, ${session.durationMinutes}min, ${session.caloriesBurned}cal');
      
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        throw Exception('Failed to get SharedPreferences instance');
      }
      print('SessionService: SharedPreferences instance obtained');
      
      final sessions = await getWorkoutSessions();
      print('SessionService: Current sessions count: ${sessions.length}');
      
      sessions.add(session);
      print('SessionService: Added new session, total now: ${sessions.length}');
      
      final sessionsJson = sessions.map((s) => s.toJson()).toList();
      final jsonString = jsonEncode(sessionsJson);
      print('SessionService: JSON string length: ${jsonString.length}');
      
      final success1 = await prefs.setString(_sessionsKey, jsonString);
      final success2 = await prefs.setString(_lastWorkoutDateKey, session.date.toIso8601String());
      
      if (!success1 || !success2) {
        throw Exception('Failed to save session data to SharedPreferences');
      }
      
      print('SessionService: Session saved successfully');
    } catch (e) {
      print('SessionService: Error saving workout session: $e');
      print('SessionService: Error stack trace: ${StackTrace.current}');
      rethrow; // Re-throw to let the UI handle it
    }
  }

  // Get all workout sessions
  static Future<List<WorkoutSession>> getWorkoutSessions() async {
    try {
      print('SessionService: Getting workout sessions');
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        print('SessionService: Failed to get SharedPreferences instance for reading');
        return [];
      }
      print('SessionService: SharedPreferences instance obtained for reading');
      
      final sessionsString = prefs.getString(_sessionsKey);
      
      if (sessionsString == null) {
        print('SessionService: No sessions found, returning empty list');
        return [];
      }
      
      print('SessionService: Raw sessions string length: ${sessionsString.length}');
      print('SessionService: Raw sessions string preview: ${sessionsString.substring(0, sessionsString.length > 100 ? 100 : sessionsString.length)}...');
      
      try {
        final sessionsJson = jsonDecode(sessionsString) as List;
        print('SessionService: Decoded ${sessionsJson.length} sessions from JSON');
        
        final sessions = sessionsJson.map((json) => WorkoutSession.fromJson(json)).toList();
        print('SessionService: Successfully parsed ${sessions.length} workout sessions');
        
        return sessions;
      } catch (parseError) {
        print('SessionService: Error parsing sessions JSON: $parseError');
        print('SessionService: Raw string that failed to parse: $sessionsString');
        return [];
      }
    } catch (e) {
      print('SessionService: Error getting workout sessions: $e');
      print('SessionService: Error stack trace: ${StackTrace.current}');
      return [];
    }
  }

  // Calculate calories burned based on workout and duration
  static int calculateCaloriesBurned(Workout workout, int durationMinutes, double weightKg) {
    print('SessionService: Calculating calories for ${workout.muscle} workout');
    print('SessionService: Duration: $durationMinutes minutes, Weight: $weightKg kg');
    
    // Base calories per minute for different muscle groups
    final Map<String, double> caloriesPerMinute = {
      'Arms': 4.5,
      'Chest': 5.0,
      'Back': 5.5,
      'Shoulders': 4.8,
      'Legs': 6.0,
      'Abs': 4.0,
    };

    final baseCalories = caloriesPerMinute[workout.muscle] ?? 4.5;
    print('SessionService: Base calories per minute for ${workout.muscle}: $baseCalories');
    
    final adjustedCalories = baseCalories * (weightKg / 70.0); // Normalize to 70kg person
    print('SessionService: Adjusted calories per minute: $adjustedCalories');
    
    final totalCalories = (adjustedCalories * durationMinutes).round();
    print('SessionService: Total calories calculated: $totalCalories');
    
    return totalCalories;
  }

  // Get progress data for charts
  static Future<List<Map<String, dynamic>>> getProgressData() async {
    try {
      final sessions = await getWorkoutSessions();
      final progressData = <Map<String, dynamic>>[];
      
      for (final session in sessions) {
        progressData.add({
          'date': session.date,
          'caloriesBurned': session.caloriesBurned,
          'duration': session.durationMinutes,
          'muscleGroup': session.muscleGroup,
        });
      }
      
      // Sort by date
      progressData.sort((a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime));
      return progressData;
    } catch (e) {
      print('SessionService: Error getting progress data: $e');
      return [];
    }
  }

  // Calculate sleep recovery index
  static double calculateRecoveryIndex(double sleepHours, WorkoutSession? lastWorkout) {
    try {
      if (lastWorkout == null) return 0.0;
      
      // Base recovery score based on sleep hours
      double sleepScore = 0.0;
      if (sleepHours >= 7.0 && sleepHours <= 9.0) {
        sleepScore = 100.0; // Optimal sleep
      } else if (sleepHours >= 6.0 && sleepHours < 7.0) {
        sleepScore = 80.0; // Good sleep
      } else if (sleepHours >= 5.0 && sleepHours < 6.0) {
        sleepScore = 60.0; // Moderate sleep
      } else if (sleepHours < 5.0) {
        sleepScore = 30.0; // Poor sleep
      } else {
        sleepScore = 70.0; // Oversleeping
      }
      
      // Factor in workout intensity from previous day
      double workoutFactor = 1.0;
      if (lastWorkout.caloriesBurned > 300) {
        workoutFactor = 0.8; // High intensity workout needs more recovery
      } else if (lastWorkout.caloriesBurned > 200) {
        workoutFactor = 0.9; // Medium intensity
      }
      
      return (sleepScore * workoutFactor).clamp(0.0, 100.0);
    } catch (e) {
      print('SessionService: Error calculating recovery index: $e');
      return 0.0;
    }
  }

  // Get workout streak
  static Future<int> getWorkoutStreak() async {
    try {
      final sessions = await getWorkoutSessions();
      if (sessions.isEmpty) return 0;
      
      sessions.sort((a, b) => b.date.compareTo(a.date)); // Sort by date descending
      
      int streak = 0;
      DateTime currentDate = DateTime.now();
      
      for (int i = 0; i < sessions.length; i++) {
        final sessionDate = sessions[i].date;
        final daysDifference = currentDate.difference(sessionDate).inDays;
        
        if (daysDifference == streak) {
          streak++;
        } else {
          break;
        }
      }
      
      return streak;
    } catch (e) {
      print('SessionService: Error getting workout streak: $e');
      return 0;
    }
  }

  // Check if workout is due today
  static Future<bool> isWorkoutDueToday() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs == null) {
        print('SessionService: Failed to get SharedPreferences instance for checking workout due date');
        return true; // Default to true if we can't check
      }
      
      final lastWorkoutString = prefs.getString(_lastWorkoutDateKey);
      
      if (lastWorkoutString == null) return true;
      
      final lastWorkoutDate = DateTime.parse(lastWorkoutString);
      final today = DateTime.now();
      
      return today.difference(lastWorkoutDate).inDays >= 1;
    } catch (e) {
      print('SessionService: Error checking if workout is due today: $e');
      return true; // Default to true if we can't check
    }
  }
}
