import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../services/recovery_service.dart';
import '../models/workout_session.dart';
import '../models/sleep_data.dart';
import '../models/recovery_index.dart';

class SleepRecoveryScreen extends StatefulWidget {
  const SleepRecoveryScreen({Key? key}) : super(key: key);

  @override
  State<SleepRecoveryScreen> createState() => _SleepRecoveryScreenState();
}

class _SleepRecoveryScreenState extends State<SleepRecoveryScreen> {
  final TextEditingController _sleepHoursController = TextEditingController();
  final TextEditingController _sleepQualityController = TextEditingController();
  final TextEditingController _stressLevelController = TextEditingController();
  final TextEditingController _bedTimeController = TextEditingController();
  final TextEditingController _wakeTimeController = TextEditingController();
  
  RecoveryIndex? currentRecoveryIndex;
  WorkoutSession? lastWorkout;
  bool hasCalculated = false;
  bool isLoading = false;
  List<WorkoutSession> recentSessions = [];
  List<RecoveryIndex> recoveryHistory = [];

  @override
  void initState() {
    super.initState();
    _loadRecentSessions();
    _loadRecoveryHistory();
    _setDefaultValues();
  }

  @override
  void dispose() {
    _sleepHoursController.dispose();
    _sleepQualityController.dispose();
    _stressLevelController.dispose();
    _bedTimeController.dispose();
    _wakeTimeController.dispose();
    super.dispose();
  }

  void _setDefaultValues() {
    _sleepQualityController.text = '7';
    _stressLevelController.text = '5';
    _bedTimeController.text = '22';
    _wakeTimeController.text = '6';
  }

  Future<void> _loadRecentSessions() async {
    final sessions = await SessionService.getWorkoutSessions();
    if (sessions.isNotEmpty) {
      sessions.sort((a, b) => b.date.compareTo(a.date));
      setState(() {
        recentSessions = sessions.take(3).toList();
        lastWorkout = sessions.first;
      });
    }
  }

  Future<void> _loadRecoveryHistory() async {
    final history = await RecoveryService.getRecoveryIndexHistory();
    setState(() {
      recoveryHistory = history.take(7).toList(); // Last 7 days
    });
  }

  Future<void> _calculateRecoveryIndex() async {
    final sleepHours = double.tryParse(_sleepHoursController.text);
    final sleepQuality = int.tryParse(_sleepQualityController.text);
    final stressLevel = double.tryParse(_stressLevelController.text);
    final bedTimeHour = int.tryParse(_bedTimeController.text);
    final wakeTimeHour = int.tryParse(_wakeTimeController.text);

    if (sleepHours == null || sleepHours < 0 || sleepHours > 24) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid sleep duration (0-24 hours)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (sleepQuality == null || sleepQuality < 1 || sleepQuality > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid sleep quality (1-10)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (stressLevel == null || stressLevel < 1 || stressLevel > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid stress level (1-10)'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Create sleep data
      final sleepData = SleepData(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: DateTime.now(),
        sleepHours: sleepHours,
        sleepQuality: sleepQuality,
        bedTimeHour: bedTimeHour ?? 22,
        wakeTimeHour: wakeTimeHour ?? 6,
        deepSleepMinutes: (sleepHours * 60 * 0.2).round(), // 20% deep sleep
        remSleepMinutes: (sleepHours * 60 * 0.2).round(), // 20% REM sleep
        lightSleepMinutes: (sleepHours * 60 * 0.6).round(), // 60% light sleep
      );

      // Save sleep data
      await RecoveryService.saveSleepData(sleepData);

      // Calculate comprehensive recovery index
      final recoveryIndex = await RecoveryService.calculateRecoveryIndex(
        sleepData: sleepData,
        previousWorkout: lastWorkout,
        stressLevel: stressLevel,
      );

      setState(() {
        currentRecoveryIndex = recoveryIndex;
        hasCalculated = true;
        isLoading = false;
      });

      // Reload recovery history
      await _loadRecoveryHistory();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error calculating recovery index: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
        title: const Text('Sleep Recovery Index'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sleep Input Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sleep & Recovery Data',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Sleep Hours
                    TextField(
                      controller: _sleepHoursController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Sleep Hours',
                        hintText: 'e.g., 7.5',
                        border: OutlineInputBorder(),
                        suffixText: 'hours',
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Sleep Quality
                    TextField(
                      controller: _sleepQualityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Sleep Quality (1-10)',
                        hintText: 'e.g., 8',
                        border: OutlineInputBorder(),
                        suffixText: 'rating',
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Stress Level
                    TextField(
                      controller: _stressLevelController,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Stress Level (1-10)',
                        hintText: 'e.g., 5',
                        border: OutlineInputBorder(),
                        suffixText: 'rating',
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Bed Time and Wake Time
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _bedTimeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Bed Time',
                              hintText: '22',
                              border: OutlineInputBorder(),
                              suffixText: 'hour',
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _wakeTimeController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Wake Time',
                              hintText: '6',
                              border: OutlineInputBorder(),
                              suffixText: 'hour',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Calculate Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _calculateRecoveryIndex,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Calculate Recovery Index'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Recovery Index Display
            if (hasCalculated && currentRecoveryIndex != null) ...[
              Card(
                color: _getRecoveryColor(currentRecoveryIndex!.overallScore).withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Recovery Index',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _getRecoveryColor(currentRecoveryIndex!.overallScore),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _getRecoveryColor(currentRecoveryIndex!.overallScore).withOpacity(0.2),
                          border: Border.all(
                            color: _getRecoveryColor(currentRecoveryIndex!.overallScore),
                            width: 4,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '${currentRecoveryIndex!.overallScore.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _getRecoveryColor(currentRecoveryIndex!.overallScore),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        currentRecoveryIndex!.recoveryStatusDescription,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _getRecoveryColor(currentRecoveryIndex!.overallScore),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentRecoveryIndex!.recommendation,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Detailed Scores
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Detailed Scores',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildScoreRow('Sleep Score', currentRecoveryIndex!.sleepScore, Icons.bedtime),
                      _buildScoreRow('Workout Recovery', currentRecoveryIndex!.workoutRecoveryScore, Icons.fitness_center),
                      _buildScoreRow('Stress Level', currentRecoveryIndex!.stressScore, Icons.psychology),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Recovery Tips
              if (currentRecoveryIndex!.recoveryTips.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recovery Tips',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...currentRecoveryIndex!.recoveryTips.map((tip) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.lightbulb, color: Colors.amber, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  tip,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              const SizedBox(height: 24),
            ],
            
            // Recovery History
            if (recoveryHistory.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recovery History (Last 7 Days)',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...recoveryHistory.map((recovery) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _getRecoveryColor(recovery.overallScore).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _getRecoveryColor(recovery.overallScore).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _getRecoveryColor(recovery.overallScore),
                              ),
                              child: Center(
                                child: Text(
                                  '${recovery.overallScore.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${recovery.date.day}/${recovery.date.month}/${recovery.date.year}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    recovery.recoveryStatusDescription,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.trending_up,
                              color: _getRecoveryColor(recovery.overallScore),
                              size: 20,
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
            
            // Sleep Guidelines
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sleep Guidelines for Optimal Recovery',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSleepGuideline(
                      '7-9 hours',
                      'Optimal for most adults',
                      Icons.check_circle,
                      Colors.green,
                    ),
                    _buildSleepGuideline(
                      '6-7 hours',
                      'Acceptable but not ideal',
                      Icons.info,
                      Colors.orange,
                    ),
                    _buildSleepGuideline(
                      '5-6 hours',
                      'May affect performance',
                      Icons.warning,
                      Colors.yellow,
                    ),
                    _buildSleepGuideline(
                      'Below 5 hours',
                      'Significantly impacts recovery',
                      Icons.error,
                      Colors.red,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Recent Workout Impact
            if (recentSessions.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Recent Workout Impact on Recovery',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...recentSessions.map((session) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.deepPurple.shade100,
                              child: Text(
                                session.muscleGroup[0],
                                style: const TextStyle(
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.workoutName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${session.caloriesBurned} calories • ${session.durationMinutes} min',
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: session.caloriesBurned > 300
                                    ? Colors.red.shade100
                                    : session.caloriesBurned > 200
                                        ? Colors.orange.shade100
                                        : Colors.green.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                session.caloriesBurned > 300
                                    ? 'High'
                                    : session.caloriesBurned > 200
                                        ? 'Medium'
                                        : 'Low',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: session.caloriesBurned > 300
                                      ? Colors.red.shade700
                                      : session.caloriesBurned > 200
                                          ? Colors.orange.shade700
                                          : Colors.green.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ],
            
            const SizedBox(height: 24),
            
            // Recovery Tips
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recovery Tips',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildRecoveryTip(
                      'Hydrate well',
                      'Drink plenty of water throughout the day',
                      Icons.water_drop,
                    ),
                    _buildRecoveryTip(
                      'Eat protein',
                      'Consume protein within 30 minutes after workout',
                      Icons.restaurant,
                    ),
                    _buildRecoveryTip(
                      'Stretch',
                      'Include stretching in your cool-down routine',
                      Icons.accessibility_new,
                    ),
                    _buildRecoveryTip(
                      'Rest days',
                      'Take at least 1-2 rest days per week',
                      Icons.bedtime,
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

  Widget _buildSleepGuideline(String hours, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hours,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryTip(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, double score, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.deepPurple, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getRecoveryColor(score).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getRecoveryColor(score).withOpacity(0.5),
              ),
            ),
            child: Text(
              '${score.toStringAsFixed(1)}%',
              style: TextStyle(
                color: _getRecoveryColor(score),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
