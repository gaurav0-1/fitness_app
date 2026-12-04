class MoodWorkout {
  final String mood;
  final String workoutType;
  final String intensity;
  final String description;
  final List<String> recommendedMuscleGroups;

  MoodWorkout({
    required this.mood,
    required this.workoutType,
    required this.intensity,
    required this.description,
    required this.recommendedMuscleGroups,
  });

  static List<MoodWorkout> getMoodWorkouts() {
    return [
      MoodWorkout(
        mood: 'tired',
        workoutType: 'Light Cardio & Stretching',
        intensity: 'Low',
        description: 'Gentle exercises to boost energy without overexertion',
        recommendedMuscleGroups: ['Full Body', 'Core'],
      ),
      MoodWorkout(
        mood: 'angry',
        workoutType: 'High Intensity & Strength',
        intensity: 'High',
        description: 'Intense workouts to channel energy and release tension',
        recommendedMuscleGroups: ['Arms', 'Chest', 'Back'],
      ),
      MoodWorkout(
        mood: 'bored',
        workoutType: 'Variety & Fun',
        intensity: 'Medium',
        description: 'Mixed workouts to keep things interesting and engaging',
        recommendedMuscleGroups: ['Legs', 'Shoulders', 'Abs'],
      ),
      MoodWorkout(
        mood: 'stressed',
        workoutType: 'Mindful Movement',
        intensity: 'Low-Medium',
        description: 'Focus on breathing and controlled movements',
        recommendedMuscleGroups: ['Core', 'Back'],
      ),
      MoodWorkout(
        mood: 'energetic',
        workoutType: 'Full Body Power',
        intensity: 'High',
        description: 'Take advantage of high energy for maximum gains',
        recommendedMuscleGroups: ['Full Body', 'Legs', 'Arms'],
      ),
    ];
  }
}
