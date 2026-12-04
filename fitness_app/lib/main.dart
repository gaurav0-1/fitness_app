import 'package:flutter/material.dart';
import 'screens/main_navigation_screen.dart';
import 'services/workout_service.dart';
import 'services/notification_service.dart';

void main() async {
  // Initialize Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize notification service
  try {
    await NotificationService.initialize();
    print('Main: NotificationService initialized successfully');
  } catch (e) {
    print('Main: Error initializing NotificationService: $e');
  }
  
  // Test workout service
  print('=== TESTING WORKOUT SERVICE ===');
  final workouts = WorkoutService.getWorkouts();
  print('Main: Total workouts: ${workouts.length}');
  if (workouts.isNotEmpty) {
    final firstWorkout = workouts.first;
    print('Main: First workout: ${firstWorkout.name}');
    print('Main: First workout exercises: ${firstWorkout.exercises.length}');
    for (final exercise in firstWorkout.exercises) {
      print('Main: Exercise: ${exercise.name} - ${exercise.sets} sets × ${exercise.reps} reps');
    }
  }
  print('=== END TEST ===');
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}