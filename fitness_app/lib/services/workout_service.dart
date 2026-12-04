import '../models/workout.dart';
import '../models/exercise.dart';

class WorkoutService {
  static List<Workout> getWorkouts() {
    final workouts = [
      // Arms Workouts
      Workout(
        muscle: 'Arms',
        name: 'Bicep Blast',
        desc: 'Intense bicep workout for maximum gains.',
        exercises: [
          Exercise(name: 'Barbell Curls', sets: 4, reps: 12),
          Exercise(name: 'Hammer Curls', sets: 3, reps: 15),
          Exercise(name: 'Concentration Curls', sets: 3, reps: 12),
          Exercise(name: 'Preacher Curls', sets: 3, reps: 10),
        ],
      ),
      Workout(
        muscle: 'Arms',
        name: 'Tricep Torch',
        desc: 'Complete tricep workout for strong arms.',
        exercises: [
          Exercise(name: 'Tricep Dips', sets: 4, reps: 15),
          Exercise(name: 'Overhead Tricep Extension', sets: 3, reps: 12),
          Exercise(name: 'Tricep Pushdowns', sets: 3, reps: 15),
          Exercise(name: 'Diamond Push-ups', sets: 3, reps: 10),
        ],
      ),
      
      // Chest Workouts
      Workout(
        muscle: 'Chest',
        name: 'Chest Builder',
        desc: 'Workout for upper chest and triceps.',
        exercises: [
          Exercise(name: 'Push Ups', sets: 3, reps: 15),
          Exercise(name: 'Bench Press', sets: 4, reps: 10),
          Exercise(name: 'Incline Dumbbell Press', sets: 3, reps: 12),
          Exercise(name: 'Chest Fly', sets: 3, reps: 12),
        ],
      ),
      Workout(
        muscle: 'Chest',
        name: 'Upper Chest Focus',
        desc: 'Target your upper chest for definition.',
        exercises: [
          Exercise(name: 'Incline Bench Press', sets: 4, reps: 10),
          Exercise(name: 'Incline Dumbbell Fly', sets: 3, reps: 12),
          Exercise(name: 'Decline Push-ups', sets: 3, reps: 15),
          Exercise(name: 'Cable Crossover', sets: 3, reps: 12),
        ],
      ),
      
      // Back Workouts
      Workout(
        muscle: 'Back',
        name: 'Back Power',
        desc: 'Workout to strengthen your upper and lower back.',
        exercises: [
          Exercise(name: 'Deadlift', sets: 4, reps: 8),
          Exercise(name: 'Pull Ups', sets: 3, reps: 10),
          Exercise(name: 'Lat Pulldown', sets: 3, reps: 12),
          Exercise(name: 'Bent Over Rows', sets: 3, reps: 10),
        ],
      ),
      Workout(
        muscle: 'Back',
        name: 'Lat Builder',
        desc: 'Focus on building wide lats.',
        exercises: [
          Exercise(name: 'Wide Grip Pull-ups', sets: 3, reps: 8),
          Exercise(name: 'Lat Pulldown Wide Grip', sets: 4, reps: 12),
          Exercise(name: 'Single Arm Dumbbell Row', sets: 3, reps: 12),
          Exercise(name: 'T-Bar Row', sets: 3, reps: 10),
        ],
      ),
      
      // Shoulders Workouts
      Workout(
        muscle: 'Shoulders',
        name: 'Shoulder Sculptor',
        desc: 'Complete shoulder workout for all three heads.',
        exercises: [
          Exercise(name: 'Military Press', sets: 4, reps: 10),
          Exercise(name: 'Lateral Raises', sets: 3, reps: 15),
          Exercise(name: 'Front Raises', sets: 3, reps: 12),
          Exercise(name: 'Rear Delt Fly', sets: 3, reps: 15),
        ],
      ),
      Workout(
        muscle: 'Shoulders',
        name: 'Deltoid Destroyer',
        desc: 'Intense shoulder workout for mass.',
        exercises: [
          Exercise(name: 'Arnold Press', sets: 4, reps: 10),
          Exercise(name: 'Upright Rows', sets: 3, reps: 12),
          Exercise(name: 'Face Pulls', sets: 3, reps: 15),
          Exercise(name: 'Shrugs', sets: 3, reps: 20),
        ],
      ),
      
      // Legs Workouts
      Workout(
        muscle: 'Legs',
        name: 'Leg Day',
        desc: 'Workout to grow and strengthen your legs.',
        exercises: [
          Exercise(name: 'Squats', sets: 4, reps: 12),
          Exercise(name: 'Lunges', sets: 3, reps: 15),
          Exercise(name: 'Leg Press', sets: 3, reps: 10),
          Exercise(name: 'Calf Raises', sets: 3, reps: 20),
        ],
      ),
      Workout(
        muscle: 'Legs',
        name: 'Quad Crusher',
        desc: 'Focus on building powerful quads.',
        exercises: [
          Exercise(name: 'Front Squats', sets: 4, reps: 10),
          Exercise(name: 'Leg Extensions', sets: 3, reps: 15),
          Exercise(name: 'Walking Lunges', sets: 3, reps: 20),
          Exercise(name: 'Hack Squats', sets: 3, reps: 12),
        ],
      ),
      Workout(
        muscle: 'Legs',
        name: 'Hamstring Hammer',
        desc: 'Build strong and defined hamstrings.',
        exercises: [
          Exercise(name: 'Romanian Deadlift', sets: 4, reps: 10),
          Exercise(name: 'Leg Curls', sets: 3, reps: 15),
          Exercise(name: 'Good Mornings', sets: 3, reps: 12),
          Exercise(name: 'Glute Bridges', sets: 3, reps: 20),
        ],
      ),
      
      // Abs Workouts
      Workout(
        muscle: 'Abs',
        name: 'Core Crusher',
        desc: 'Workout for a solid core and visible abs.',
        exercises: [
          Exercise(name: 'Crunches', sets: 3, reps: 20),
          Exercise(name: 'Leg Raises', sets: 3, reps: 15),
          Exercise(name: 'Plank', sets: 3, reps: 60), // seconds
          Exercise(name: 'Russian Twists', sets: 3, reps: 20),
        ],
      ),
      Workout(
        muscle: 'Abs',
        name: 'Six Pack Builder',
        desc: 'Advanced ab workout for definition.',
        exercises: [
          Exercise(name: 'Hanging Leg Raises', sets: 3, reps: 12),
          Exercise(name: 'Cable Woodchoppers', sets: 3, reps: 15),
          Exercise(name: 'Ab Wheel Rollout', sets: 3, reps: 10),
          Exercise(name: 'Mountain Climbers', sets: 3, reps: 30),
        ],
      ),
    ];
    
    // Debug logging
    print('WorkoutService: Generated ${workouts.length} workouts');
    for (final workout in workouts) {
      print('WorkoutService: ${workout.name} has ${workout.exercises.length} exercises');
      
      // Validate workout data
      if (workout.name.isEmpty) {
        print('WorkoutService: WARNING - Workout has empty name!');
      }
      if (workout.muscle.isEmpty) {
        print('WorkoutService: WARNING - Workout ${workout.name} has empty muscle group!');
      }
      if (workout.exercises.isEmpty) {
        print('WorkoutService: WARNING - Workout ${workout.name} has no exercises!');
      }
      
      for (final exercise in workout.exercises) {
        print('WorkoutService: Exercise: ${exercise.name} - ${exercise.sets} sets × ${exercise.reps} reps');
        
        // Validate exercise data
        if (exercise.name.isEmpty) {
          print('WorkoutService: WARNING - Exercise has empty name in workout ${workout.name}!');
        }
        if (exercise.sets <= 0) {
          print('WorkoutService: WARNING - Exercise ${exercise.name} has invalid sets: ${exercise.sets}!');
        }
        if (exercise.reps <= 0) {
          print('WorkoutService: WARNING - Exercise ${exercise.name} has invalid reps: ${exercise.reps}!');
        }
      }
    }
    
    return workouts;
  }

  static List<Workout> getWorkoutsByMuscle(String muscle) {
    final workouts = getWorkouts().where((workout) => workout.muscle == muscle).toList();
    print('WorkoutService: Found ${workouts.length} workouts for muscle group: $muscle');
    return workouts;
  }

  static List<String> getMuscleGroups() {
    return ['Arms', 'Chest', 'Back', 'Shoulders', 'Legs', 'Abs'];
  }
}
