class WorkoutSession {
  final String id;
  final String workoutName;
  final String muscleGroup;
  final DateTime date;
  final int durationMinutes;
  final int caloriesBurned;
  final String mood;
  final double sleepHours;

  WorkoutSession({
    required this.id,
    required this.workoutName,
    required this.muscleGroup,
    required this.date,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.mood,
    required this.sleepHours,
  }) : assert(id.isNotEmpty, 'ID cannot be empty'),
       assert(workoutName.isNotEmpty, 'Workout name cannot be empty'),
       assert(muscleGroup.isNotEmpty, 'Muscle group cannot be empty'),
       assert(durationMinutes > 0, 'Duration must be positive'),
       assert(caloriesBurned >= 0, 'Calories burned cannot be negative'),
       assert(mood.isNotEmpty, 'Mood cannot be empty'),
       assert(sleepHours >= 0, 'Sleep hours cannot be negative');

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    try {
      // Validate required fields
      final id = json['id']?.toString();
      final workoutName = json['workoutName']?.toString();
      final muscleGroup = json['muscleGroup']?.toString();
      
      if (id == null || id.isEmpty) {
        throw Exception('Missing or empty ID field');
      }
      if (workoutName == null || workoutName.isEmpty) {
        throw Exception('Missing or empty workoutName field');
      }
      if (muscleGroup == null || muscleGroup.isEmpty) {
        throw Exception('Missing or empty muscleGroup field');
      }
      
      return WorkoutSession(
        id: id,
        workoutName: workoutName,
        muscleGroup: muscleGroup,
        date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
        durationMinutes: (json['durationMinutes'] is int) ? json['durationMinutes'] : int.tryParse(json['durationMinutes']?.toString() ?? '0') ?? 0,
        caloriesBurned: (json['caloriesBurned'] is int) ? json['caloriesBurned'] : int.tryParse(json['caloriesBurned']?.toString() ?? '0') ?? 0,
        mood: json['mood']?.toString() ?? 'energetic',
        sleepHours: (json['sleepHours'] is double) ? json['sleepHours'] : double.tryParse(json['sleepHours']?.toString() ?? '7.0') ?? 7.0,
      );
    } catch (e) {
      print('WorkoutSession.fromJson: Error parsing JSON: $e');
      print('WorkoutSession.fromJson: JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workoutName': workoutName,
      'muscleGroup': muscleGroup,
      'date': date.toIso8601String(),
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'mood': mood,
      'sleepHours': sleepHours,
    };
  }
}
