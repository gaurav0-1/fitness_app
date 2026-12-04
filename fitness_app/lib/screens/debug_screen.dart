import 'package:flutter/material.dart';
import '../services/workout_service.dart';
import '../models/workout.dart';

class DebugScreen extends StatelessWidget {
  const DebugScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final workouts = WorkoutService.getWorkouts();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug - Workout Service'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Workouts: ${workouts.length}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            
            ...workouts.map((workout) => Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Muscle: ${workout.muscle}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      'Description: ${workout.desc}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Exercises (${workout.exercises.length}):',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...workout.exercises.map((exercise) => Padding(
                      padding: const EdgeInsets.only(left: 16, bottom: 4),
                      child: Text(
                        '• ${exercise.name}: ${exercise.sets} sets × ${exercise.reps} reps',
                        style: const TextStyle(fontSize: 14),
                      ),
                    )).toList(),
                  ],
                ),
              ),
            )).toList(),
          ],
        ),
      ),
    );
  }
}

