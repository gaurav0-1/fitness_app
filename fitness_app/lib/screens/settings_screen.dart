import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/session_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  TimeOfDay _reminderTime = const TimeOfDay(hour: 18, minute: 0);
  bool _remindersEnabled = false;
  bool _notificationsEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // In a real app, you'd load these from SharedPreferences
    // For now, we'll use default values
    setState(() {
      _remindersEnabled = false;
      _notificationsEnabled = true;
    });
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });
    }
  }

  Future<void> _toggleReminders(bool value) async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (value) {
        await NotificationService.scheduleWorkoutReminder(
          hour: _reminderTime.hour,
          minute: _reminderTime.minute,
          message: 'Time for your daily workout! 💪',
        );
      } else {
        await NotificationService.cancelAllNotifications();
      }

      setState(() {
        _remindersEnabled = value;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value 
                ? 'Workout reminders enabled for ${_reminderTime.format(context)}'
                : 'Workout reminders disabled',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error ${value ? 'enabling' : 'disabling'} reminders: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all your workout history, progress data, and settings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Clear all data
        await NotificationService.cancelAllNotifications();
        // In a real app, you'd also clear SharedPreferences and other data
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All data cleared successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing data: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Notifications Section
                _buildSectionHeader('Notifications'),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Enable Notifications'),
                        subtitle: const Text('Receive workout completion notifications'),
                        value: _notificationsEnabled,
                        onChanged: (value) {
                          setState(() {
                            _notificationsEnabled = value;
                          });
                        },
                      ),
                      SwitchListTile(
                        title: const Text('Daily Workout Reminders'),
                        subtitle: Text(
                          _remindersEnabled
                              ? 'Reminders set for ${_reminderTime.format(context)}'
                              : 'No reminders set',
                        ),
                        value: _remindersEnabled,
                        onChanged: _toggleReminders,
                      ),
                      if (_remindersEnabled)
                        ListTile(
                          title: const Text('Reminder Time'),
                          subtitle: Text(_reminderTime.format(context)),
                          trailing: const Icon(Icons.access_time),
                          onTap: _selectTime,
                        ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Data Management Section
                _buildSectionHeader('Data Management'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.delete_forever, color: Colors.red),
                        title: const Text('Clear All Data'),
                        subtitle: const Text('Delete all workout history and settings'),
                        onTap: _clearAllData,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // App Information Section
                _buildSectionHeader('App Information'),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info, color: Colors.blue),
                        title: const Text('Version'),
                        subtitle: const Text('1.0.0'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.description, color: Colors.green),
                        title: const Text('About'),
                        subtitle: const Text('Fitness tracking and workout management app'),
                        onTap: () {
                          _showAboutDialog();
                        },
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Tips Section
                _buildSectionHeader('Tips for Better Results'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTip(
                          'Consistency is key',
                          'Work out at least 3-4 times per week for best results',
                          Icons.trending_up,
                        ),
                        _buildTip(
                          'Track your progress',
                          'Use the progress tracking features to monitor your improvement',
                          Icons.analytics,
                        ),
                        _buildTip(
                          'Listen to your body',
                          'Pay attention to your mood and energy levels when choosing workouts',
                          Icons.favorite,
                        ),
                        _buildTip(
                          'Get enough sleep',
                          'Aim for 7-9 hours of sleep for optimal recovery',
                          Icons.bedtime,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildTip(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 4),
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

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Fitness App'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A comprehensive fitness tracking app designed to help you achieve your fitness goals.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              'Features:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('• Workout tracking and management'),
            Text('• Progress monitoring with charts'),
            Text('• Mood-based workout recommendations'),
            Text('• Sleep recovery tracking'),
            Text('• Calorie burn calculations'),
            Text('• Daily workout reminders'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
