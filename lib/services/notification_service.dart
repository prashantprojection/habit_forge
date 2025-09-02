import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/habit_provider.dart'; // Import HabitProvider

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final Ref _ref;
  NotificationService(this._ref);

  Future<void> init() async {
    tzdata.initializeTimeZones();
    final AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('ic_notification');

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      // Removed iOS settings as per plan
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onDidReceiveBackgroundNotificationResponse,
    );
  }

  // New callback for handling notification responses
  void _onDidReceiveNotificationResponse(NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    final String? actionId = notificationResponse.actionId;

    if (actionId == 'mark_complete') {
      print('Mark as Complete action tapped for payload: $payload');
      if (payload != null) {
        // Mark habit as complete
        _ref.read(habitNotifierProvider.notifier).toggleHabit(payload, false); // false because we want to mark it complete
      }
    } else if (actionId == 'snooze') {
      print('Snooze action tapped for payload: $payload');
      if (payload != null) {
        // Reschedule notification for 1 hour later
        final habit = _ref.read(habitNotifierProvider).habits.firstWhere((h) => h.id == payload);
        final now = tz.TZDateTime.now(tz.local);
        final scheduledTime = now.add(const Duration(hours: 1));
        await scheduleDailyNotification(
          id: int.parse(payload.hashCode.toString().substring(0, 9)), // Use a consistent ID
          title: habit.name,
          body: 'Reminder: ${habit.name}',
          notificationTime: TimeOfDay(hour: scheduledTime.hour, minute: scheduledTime.minute),
          payload: payload,
        );
      }
    } else {
      print('Notification tapped: $payload');
      // TODO: Handle general notification tap (e.g., navigate to app)
      // For now, just print for simplicity.
    }
  }

  // New callback for handling background notification responses
  @pragma('vm:entry-point')
  static void _onDidReceiveBackgroundNotificationResponse(NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    final String? actionId = notificationResponse.actionId;

    // This part needs to be able to access the HabitNotifier without a BuildContext
    // This is more complex and usually involves a separate isolate or a global service locator.
    // For now, we'll just print and acknowledge the limitation.
    if (actionId == 'mark_complete') {
      print('Background: Mark as Complete action tapped for payload: $payload');
      // TODO: Implement background habit completion (requires more advanced setup)
    } else if (actionId == 'snooze') {
      // print('Background: Snooze action tapped for payload: $payload');
      // TODO: Implement background notification rescheduling (requires more advanced setup)
    } else {
      // print('Background: Notification tapped: $payload');
    }
  }

  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay notificationTime,
    String? payload, // Added payload
  }) async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    bool canScheduleExact = false;
    if (androidImplementation != null) {
      canScheduleExact = await androidImplementation.canScheduleExactNotifications() ?? false; // Corrected call
    }

    if (!canScheduleExact) {
      print('Cannot schedule exact alarms. Exact alarms permission not granted.');
      // Optionally, schedule an inexact alarm or inform the user
      // For now, we'll just return to prevent crash.
      return;
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfDaily(notificationTime),
      NotificationDetails( // Removed const
        android: AndroidNotificationDetails(
          'daily_habit_notification',
          'Daily Habit Reminders',
          channelDescription: 'Reminders to complete your daily habits',
          importance: Importance.high,
          priority: Priority.high,
          actions: <AndroidNotificationAction>[ // Added actions
            AndroidNotificationAction(
              'mark_complete',
              'Mark as Complete',
              showsUserInterface: false, // Keep app in background
            ),
            AndroidNotificationAction(
              'snooze',
              'Snooze for 1 Hour',
              showsUserInterface: false, // Keep app in background
            ),
          ],
        ),
        // Removed iOS settings
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload, // Pass payload
    );
  }

  tz.TZDateTime _nextInstanceOfDaily(TimeOfDay notificationTime) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      notificationTime.hour,
      notificationTime.minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<List<PendingNotificationRequest>> getPendingNotificationsForHabit(String habitId) async {
    final List<PendingNotificationRequest> pendingRequests = await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    return pendingRequests.where((request) => request.payload == habitId).toList();
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}
