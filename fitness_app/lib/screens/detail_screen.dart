import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../services/workout_service.dart';
import 'workout_completion_screen.dart';

class DetailScreen extends StatelessWidget {
  final String workoutName;

  const DetailScreen({super.key, required this.workoutName});

  @override
  Widget build(BuildContext context) {
    // Find the workout by name
    print('DetailScreen: Looking for workout with name: $workoutName');
    final allWorkouts = WorkoutService.getWorkouts();
    print('DetailScreen: Total workouts available: ${allWorkouts.length}');
    
    final workout = allWorkouts.firstWhere(
      (w) => w.name == workoutName,
      orElse: () {
        print('DetailScreen: ERROR - Workout not found: $workoutName');
        print('DetailScreen: Available workouts: ${allWorkouts.map((w) => w.name).toList()}');
        throw Exception('Workout not found: $workoutName');
      },
    );
    
    print('DetailScreen: Found workout: ${workout.name} with ${workout.exercises.length} exercises');

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.name),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Workout Header Card
            Card(
              color: Colors.deepPurple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      workout.muscle,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      workout.desc,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.fitness_center, color: Colors.deepPurple),
                        const SizedBox(width: 8),
                        Text(
                          '${workout.exercises.length} exercises',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Icon(Icons.repeat, color: Colors.deepPurple),
                        const SizedBox(width: 8),
                        Text(
                          '${workout.exercises.fold(0, (sum, ex) => sum + ex.sets)} total sets',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Exercises List
            Text(
              'Exercises',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            ...workout.exercises.map((exercise) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade100,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Icon(
                        Icons.fitness_center,
                        color: Colors.deepPurple,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${exercise.sets} sets × ${exercise.reps} reps',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${exercise.sets * exercise.reps}',
                        style: const TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )).toList(),
            
            const SizedBox(height: 32),
            
            // Start Workout Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  print('DetailScreen: Starting workout: ${workout.name}');
                  print('DetailScreen: Workout muscle: ${workout.muscle}');
                  print('DetailScreen: Workout exercises count: ${workout.exercises.length}');
                  
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WorkoutCompletionScreen(workout: workout),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Start Workout',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Tips Card
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb, color: Colors.green.shade700),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Make sure to warm up before starting and maintain proper form throughout each exercise.',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
