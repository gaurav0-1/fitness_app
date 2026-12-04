import 'package:flutter/material.dart';
import '../models/mood_workout.dart';
import '../services/workout_service.dart';
import '../models/workout.dart';
import 'detail_screen.dart';

class MoodWorkoutScreen extends StatefulWidget {
  const MoodWorkoutScreen({Key? key}) : super(key: key);

  @override
  State<MoodWorkoutScreen> createState() => _MoodWorkoutScreenState();
}

class _MoodWorkoutScreenState extends State<MoodWorkoutScreen> {
  String? selectedMood;
  List<Workout> recommendedWorkouts = [];

  final List<Map<String, dynamic>> moods = [
    {'name': 'tired', 'icon': '😴', 'color': Colors.blue},
    {'name': 'angry', 'icon': '😠', 'color': Colors.red},
    {'name': 'bored', 'icon': '😐', 'color': Colors.orange},
    {'name': 'stressed', 'icon': '😰', 'color': Colors.purple},
    {'name': 'energetic', 'icon': '💪', 'color': Colors.green},
  ];

  void _selectMood(String mood) {
    setState(() {
      selectedMood = mood;
      _getRecommendedWorkouts(mood);
    });
  }

  void _getRecommendedWorkouts(String mood) {
    final moodWorkout = MoodWorkout.getMoodWorkouts()
        .firstWhere((mw) => mw.mood == mood);
    
    final muscleGroups = moodWorkout.recommendedMuscleGroups;
    recommendedWorkouts = [];
    
    for (final muscle in muscleGroups) {
      if (muscle == 'Full Body') {
        recommendedWorkouts.addAll(WorkoutService.getWorkouts());
      } else {
        recommendedWorkouts.addAll(WorkoutService.getWorkoutsByMuscle(muscle));
      }
    }
    
    // Remove duplicates
    recommendedWorkouts = recommendedWorkouts.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood-Based Workouts'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: const Text(
              'How are you feeling today?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
          
          // Mood Selection
          Container(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: moods.length,
              itemBuilder: (context, index) {
                final mood = moods[index];
                final isSelected = selectedMood == mood['name'];
                
                return GestureDetector(
                  onTap: () => _selectMood(mood['name']),
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? mood['color'] : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                      border: isSelected 
                          ? Border.all(color: mood['color'], width: 3)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          mood['icon'],
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          mood['name'].toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Mood Description
          if (selectedMood != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: Colors.deepPurple.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Recommended for ${selectedMood!} mood:',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        MoodWorkout.getMoodWorkouts()
                            .firstWhere((mw) => mw.mood == selectedMood)
                            .description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Recommended Workouts
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: recommendedWorkouts.length,
                itemBuilder: (context, index) {
                  final workout = recommendedWorkouts[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.deepPurple.shade100,
                        child: Text(
                          workout.muscle[0],
                          style: const TextStyle(
                            color: Colors.deepPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(workout.name),
                      subtitle: Text('${workout.muscle} • ${workout.exercises.length} exercises'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DetailScreen(workoutName: workout.name),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ] else ...[
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.fitness_center,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Select your mood to get\npersonalized workout recommendations',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
