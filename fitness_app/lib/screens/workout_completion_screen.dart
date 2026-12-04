import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/workout.dart';
import '../models/workout_session.dart';
import '../services/session_service.dart';
import '../services/notification_service.dart';

class WorkoutCompletionScreen extends StatefulWidget {
  final Workout workout;
  
  const WorkoutCompletionScreen({
    Key? key,
    required this.workout,
  }) : super(key: key);

  @override
  State<WorkoutCompletionScreen> createState() => _WorkoutCompletionScreenState();
}

class _WorkoutCompletionScreenState extends State<WorkoutCompletionScreen> {
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  String selectedMood = 'energetic';
  bool isSaving = false;
  
  final List<Map<String, dynamic>> moods = [
    {'name': 'energetic', 'icon': '💪', 'color': Colors.green},
    {'name': 'tired', 'icon': '😴', 'color': Colors.blue},
    {'name': 'angry', 'icon': '😠', 'color': Colors.red},
    {'name': 'bored', 'icon': '😐', 'color': Colors.orange},
    {'name': 'stressed', 'icon': '😰', 'color': Colors.purple},
  ];

  @override
  void initState() {
    super.initState();
    _durationController.text = '45'; // Default duration
    _weightController.text = '70'; // Default weight in kg
  }

  @override
  void dispose() {
    _durationController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  int _calculateCaloriesBurned() {
    final duration = int.tryParse(_durationController.text) ?? 0;
    final weight = double.tryParse(_weightController.text) ?? 70.0;
    
    print('WorkoutCompletionScreen: Calculating calories for duration: $duration, weight: $weight');
    print('WorkoutCompletionScreen: Workout muscle group: ${widget.workout.muscle}');
    
    final calories = SessionService.calculateCaloriesBurned(
      widget.workout,
      duration,
      weight,
    );
    
    print('WorkoutCompletionScreen: Calculated calories: $calories');
    return calories;
  }

  Future<void> _completeWorkout() async {
    print('WorkoutCompletionScreen: Starting workout completion process');
    
    final duration = int.tryParse(_durationController.text);
    final weight = double.tryParse(_weightController.text);
    
    print('WorkoutCompletionScreen: Duration: $duration, Weight: $weight');
    
    if (duration == null || duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid workout duration'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (weight == null || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid weight'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    print('WorkoutCompletionScreen: Input validation passed');
    print('WorkoutCompletionScreen: Workout object: ${widget.workout.name} - ${widget.workout.muscle}');

    setState(() {
      isSaving = true;
    });

    try {
      final caloriesBurned = _calculateCaloriesBurned();
      
      // Validate workout data
      if (widget.workout.name.isEmpty || widget.workout.muscle.isEmpty) {
        throw Exception('Invalid workout data: workout name or muscle group is empty');
      }
      
      final session = WorkoutSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        workoutName: widget.workout.name,
        muscleGroup: widget.workout.muscle,
        date: DateTime.now(),
        durationMinutes: duration,
        caloriesBurned: caloriesBurned,
        mood: selectedMood,
        sleepHours: 7.0, // Default sleep hours, can be updated later
      );

      print('WorkoutCompletionScreen: Created session object: ${session.workoutName} - ${session.muscleGroup}');
      
      await SessionService.saveWorkoutSession(session);
      
      // Show completion notification
      try {
        await NotificationService.showWorkoutCompletionNotification(
          workoutName: widget.workout.name,
          caloriesBurned: caloriesBurned,
          durationMinutes: duration,
        );
        print('WorkoutCompletionScreen: Notification shown successfully');
      } catch (notificationError) {
        print('WorkoutCompletionScreen: Error showing notification: $notificationError');
        // Don't fail the workout completion if notification fails
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Workout completed! You burned $caloriesBurned calories!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context, true); // Return true to indicate completion
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving workout: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Validate workout object
    if (widget.workout.name.isEmpty || widget.workout.muscle.isEmpty) {
      print('WorkoutCompletionScreen: ERROR - Invalid workout object detected');
      print('WorkoutCompletionScreen: Workout name: "${widget.workout.name}"');
      print('WorkoutCompletionScreen: Workout muscle: "${widget.workout.muscle}"');
      
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Text(
            'Invalid workout data. Please go back and try again.',
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      );
    }
    
    final caloriesBurned = _calculateCaloriesBurned();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Workout'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Workout Summary Card
            Card(
              color: Colors.deepPurple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.workout.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.workout.muscle,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${widget.workout.exercises.length} exercises • ${widget.workout.exercises.fold(0, (sum, ex) => sum + ex.sets)} total sets',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Duration Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Workout Duration',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _durationController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Duration',
                              hintText: '45',
                              border: OutlineInputBorder(),
                              suffixText: 'minutes',
                            ),
                            onChanged: (value) {
                              setState(() {}); // Rebuild to update calories
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Weight Input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Weight',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Used to calculate calories burned more accurately',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _weightController,
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Weight',
                              hintText: '70',
                              border: OutlineInputBorder(),
                              suffixText: 'kg',
                            ),
                            onChanged: (value) {
                              setState(() {}); // Rebuild to update calories
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Mood Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'How do you feel after this workout?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: moods.map((mood) {
                        final isSelected = selectedMood == mood['name'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedMood = mood['name'];
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected ? mood['color'] : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(20),
                              border: isSelected 
                                  ? Border.all(color: mood['color'], width: 2)
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  mood['icon'],
                                  style: const TextStyle(fontSize: 20),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mood['name'].toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Calories Preview
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Estimated Calories Burned',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$caloriesBurned',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const Text(
                      'calories',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Based on ${_durationController.text} minutes of ${widget.workout.muscle.toLowerCase()} workout',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Complete Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isSaving ? null : _completeWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Complete Workout',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Tips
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
                        'Great job completing your workout! Remember to stay hydrated and eat a protein-rich meal within 30 minutes.',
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
