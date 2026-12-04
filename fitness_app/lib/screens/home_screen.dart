import 'package:flutter/material.dart';
import '../models/workout.dart';
import '../models/recovery_index.dart';
import '../services/workout_service.dart';
import '../services/recovery_service.dart';
import 'detail_screen.dart';
import 'debug_screen.dart';
import 'sleep_recovery_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Workout> workouts = WorkoutService.getWorkouts();
  RecoveryIndex? latestRecovery;
  bool isLoadingRecovery = true;

  @override
  void initState() {
    super.initState();
    _loadLatestRecovery();
  }

  Future<void> _loadLatestRecovery() async {
    try {
      final recoveryHistory = await RecoveryService.getRecoveryIndexHistory();
      if (recoveryHistory.isNotEmpty) {
        setState(() {
          latestRecovery = recoveryHistory.first;
          isLoadingRecovery = false;
        });
      } else {
        setState(() {
          isLoadingRecovery = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoadingRecovery = false;
      });
    }
  }

  Color _getRecoveryColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    if (score >= 20) return Colors.red;
    return Colors.red.shade800;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DebugScreen(),
                ),
              );
            },
            tooltip: 'Debug Workout Service',
          ),
        ],
      ),
      body: Column(
        children: [
          // Recovery Index Summary
          if (latestRecovery != null) ...[
            Container(
              margin: const EdgeInsets.all(16),
              child: Card(
                color: _getRecoveryColor(latestRecovery!.overallScore).withOpacity(0.1),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SleepRecoveryScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getRecoveryColor(latestRecovery!.overallScore),
                          ),
                          child: Center(
                            child: Text(
                              '${latestRecovery!.overallScore.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Recovery Index',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              Text(
                                latestRecovery!.recoveryStatusDescription,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _getRecoveryColor(latestRecovery!.overallScore),
                                ),
                              ),
                              Text(
                                'Tap to view details',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey.shade400,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ] else if (isLoadingRecovery) ...[
            Container(
              margin: const EdgeInsets.all(16),
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
            ),
          ] else ...[
            Container(
              margin: const EdgeInsets.all(16),
              child: Card(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SleepRecoveryScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                          child: const Icon(
                            Icons.bedtime,
                            color: Colors.grey,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Recovery Index',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                ),
                              ),
                              Text(
                                'No data available',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Tap to calculate your recovery',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.grey.shade400,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          
          // Workouts List
          Expanded(
            child: ListView.builder(
              itemCount: workouts.length,
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(workout.name),
                    subtitle: Text('${workout.muscle} • ${workout.exercises.length} exercises'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      print('HomeScreen: Tapped on workout: ${workout.name}');
                      print('HomeScreen: Workout has ${workout.exercises.length} exercises');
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
        ],
      ),
    );
  }
}
