import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    
    try {
      print('NotificationService: Initializing...');
      
      // Initialize timezone data
      tz.initializeTimeZones();
      print('NotificationService: Timezone data initialized');
      
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      await _notifications.initialize(initSettings);
      _initialized = true;
      print('NotificationService: Initialized successfully');
    } catch (e) {
      print('NotificationService: Error during initialization: $e');
      print('NotificationService: Stack trace: ${StackTrace.current}');
      // Don't rethrow - we want the app to continue even if notifications fail
    }
  }

  static Future<void> scheduleWorkoutReminder({
    required int hour,
    required int minute,
    required String message,
  }) async {
    try {
      if (!_initialized) {
        print('NotificationService: Service not initialized, attempting to initialize...');
        await initialize();
      }
      
      if (!_initialized) {
        print('NotificationService: Failed to initialize, skipping reminder scheduling');
        return;
      }
      
      const androidDetails = AndroidNotificationDetails(
        'workout_reminders',
        'Workout Reminders',
        channelDescription: 'Daily reminders to workout',
        importance: Importance.high,
        priority: Priority.high,
      );
      
      const iosDetails = DarwinNotificationDetails();
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      // Schedule daily reminder
      await _notifications.zonedSchedule(
        0,
        'Workout Reminder',
        message,
        _nextInstanceOf(hour, minute),
        details,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      
      print('NotificationService: Workout reminder scheduled successfully');
    } catch (e) {
      print('NotificationService: Error scheduling workout reminder: $e');
      print('NotificationService: Stack trace: ${StackTrace.current}');
      // Don't rethrow - we want the app to continue even if notifications fail
    }
  }

  static tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    try {
      final now = tz.TZDateTime.now(tz.local);
      tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
      
      return scheduledDate;
    } catch (e) {
      print('NotificationService: Error calculating next instance: $e');
      // Fallback to current time + 1 day
      final now = DateTime.now();
      return tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, hour, minute);
    }
  }

  static Future<void> cancelAllNotifications() async {
    try {
      if (!_initialized) {
        print('NotificationService: Service not initialized, nothing to cancel');
        return;
      }
      
      await _notifications.cancelAll();
      print('NotificationService: All notifications cancelled successfully');
    } catch (e) {
      print('NotificationService: Error cancelling notifications: $e');
      print('NotificationService: Stack trace: ${StackTrace.current}');
      // Don't rethrow - we want the app to continue even if this fails
    }
  }

  static Future<void> showWorkoutCompletionNotification({
    required String workoutName,
    required int caloriesBurned,
    required int durationMinutes,
  }) async {
    try {
      if (!_initialized) {
        print('NotificationService: Service not initialized, attempting to initialize...');
        await initialize();
      }
      
      if (!_initialized) {
        print('NotificationService: Failed to initialize, skipping notification');
        return;
      }
      
      const androidDetails = AndroidNotificationDetails(
        'workout_completion',
        'Workout Completion',
        channelDescription: 'Notifications when workout is completed',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      
      const iosDetails = DarwinNotificationDetails();
      
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      await _notifications.show(
        1,
        'Workout Complete! 💪',
        'Great job! You burned $caloriesBurned calories in ${durationMinutes}min',
        details,
      );
      
      print('NotificationService: Workout completion notification shown successfully');
    } catch (e) {
      print('NotificationService: Error showing workout completion notification: $e');
      print('NotificationService: Stack trace: ${StackTrace.current}');
      // Don't rethrow - we want the app to continue even if notifications fail
    }
  }
}
