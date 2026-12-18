import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'dart:io' show Platform;
import 'dart:typed_data';
import 'dart:developer' as developer;

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final Ref _ref;
  static const String _channelId = 'habit_notifications';
  static const String _channelName = 'Habit Reminders';
  static const String _channelDescription = 'Daily reminders for your habits';
  
  NotificationService(this._ref);

  /// Log comprehensive timezone information for debugging
  void _logTimezoneInfo() {
    try {
      final deviceNow = DateTime.now();
      final tzNow = tz.TZDateTime.now(tz.local);
      
      developer.log('🌍 TIMEZONE INITIALIZATION INFO:');
      developer.log('   Device DateTime.now(): $deviceNow');
      developer.log('   Device timezone: ${deviceNow.timeZoneName}');
      developer.log('   Device offset: ${deviceNow.timeZoneOffset}');
      developer.log('   tz.TZDateTime.now(tz.local): $tzNow');
      developer.log('   tz.local location: ${tz.local}');
      developer.log('   Device vs tz.local match: ${deviceNow.toLocal().isAtSameMomentAs(tzNow)}');
      
      // Test notification time conversion
      final testTime = TimeOfDay(hour: 14, minute: 30);
      final deviceDateTime = DateTime(
        deviceNow.year,
        deviceNow.month,
        deviceNow.day,
        testTime.hour,
        testTime.minute,
      );
      
      final tzDateTime = tz.TZDateTime(
        tz.local,
        tzNow.year,
        tzNow.month,
        tzNow.day,
        testTime.hour,
        testTime.minute,
      );
      
      developer.log('   TimeOfDay conversion test:');
      developer.log('      Target time: ${testTime.hour}:${testTime.minute}');
      developer.log('      Device conversion: $deviceDateTime');
      developer.log('      tz conversion: $tzDateTime');
      developer.log('      Conversions match: ${deviceDateTime.isAtSameMomentAs(tzDateTime)}');
    } catch (e) {
      developer.log('❌ Error logging timezone info: $e');
    }
  }

  /// Initialize the notification service with proper error handling
  Future<bool> init() async {
    try {
      // Initialize timezone data with device's local timezone
      tzdata.initializeTimeZones();
      
      // Use device's local timezone directly
      tz.setLocalLocation(tz.local);
      
      // Log comprehensive timezone information
      _logTimezoneInfo();
      
      developer.log('🕐 Using device local time: ${DateTime.now()}');
      
      // Initialize the plugin first
      final AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings(
        'ic_notification', // Make sure this icon exists in drawable
      );

      final InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
      );

      final bool? initialized = await flutterLocalNotificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
        onDidReceiveBackgroundNotificationResponse: _onDidReceiveBackgroundNotificationResponse,
      );
      
      if (initialized == true) {
        // Only create channel and request permissions after plugin is initialized
        await Future.delayed(const Duration(milliseconds: 500)); // Small delay
        
        // Create notification channel for Android
        await _createNotificationChannel();
        
        // Request permissions for Android 13+
        if (Platform.isAndroid) {
          await _requestAndroidPermissions();
        }
      }
      
      print('Notification service initialized: ${initialized ?? false}');
      return initialized ?? false;
    } catch (e) {
      print('Error initializing notification service: $e');
      return false;
    }
  }
  
  /// Create notification channel for Android 8.0+
  Future<void> _createNotificationChannel() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      final AndroidNotificationChannel channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
        importance: Importance.high,
        // Use default system notification sound by omitting the sound parameter
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 1000, 500, 1000]),
        enableLights: true,
        ledColor: Colors.blue,
      );
      
      await androidImplementation.createNotificationChannel(channel);
    }
  }
  
  /// Request necessary permissions for Android 13+
  Future<void> _requestAndroidPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      // Request notification permission for Android 13+
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      print('Notification permission granted: ${granted ?? false}');
      
      // Request exact alarm permission - critical for background notifications
      final bool? exactAlarmGranted = await androidImplementation.requestExactAlarmsPermission();
      print('Exact alarm permission granted: ${exactAlarmGranted ?? false}');
      
      // Check if we can schedule exact alarms
      final bool canScheduleExact = await androidImplementation.canScheduleExactNotifications() ?? false;
      print('Can schedule exact notifications: $canScheduleExact');
      
      if (!canScheduleExact) {
        print('WARNING: Exact alarms not available - notifications may not be reliable when app is closed');
      }
      
    }
  }

  // New callback for handling notification responses
  void _onDidReceiveNotificationResponse(NotificationResponse notificationResponse) async {
    final String? payload = notificationResponse.payload;
    final String? actionId = notificationResponse.actionId;

    print('Notification response received - Action: $actionId, Payload: $payload');

    if (actionId == 'mark_complete') {
      print('Mark as Complete action tapped for payload: $payload');
      if (payload != null) {
        try {
          // Mark habit as complete
          _ref.read(habitNotifierProvider.notifier).toggleHabit(payload, false); // false because we want to mark it complete
          print('Successfully marked habit as complete: $payload');
        } catch (e) {
          print('Error marking habit as complete: $e');
        }
      }
    } else if (actionId == 'snooze') {
      print('Snooze action tapped for payload: $payload');
      if (payload != null) {
        await _handleSnoozeAction(payload);
      }
    } else if (actionId == 'dismiss') {
      print('Dismiss action tapped for payload: $payload');
      // Notification is automatically dismissed, no additional action needed
    } else {
      print('Notification tapped: $payload');
      // TODO: Handle general notification tap (e.g., navigate to app)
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

  /// Schedule a daily notification for a habit
  Future<bool> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay notificationTime,
    String? payload,
  }) async {
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      // Check permissions
      bool canScheduleExact = false;
      if (androidImplementation != null) {
        canScheduleExact = await androidImplementation.canScheduleExactNotifications() ?? false;
      }

      if (!canScheduleExact) {
        print('Cannot schedule exact alarms. Requesting permission...');
        if (androidImplementation != null) {
          await androidImplementation.requestExactAlarmsPermission();
          canScheduleExact = await androidImplementation.canScheduleExactNotifications() ?? false;
        }
        
        if (!canScheduleExact) {
          print('Exact alarms permission still not granted. Using inexact scheduling.');
          // Fall back to inexact scheduling
          return await _scheduleInexactNotification(id, title, body, notificationTime, payload);
        }
      }

      // Schedule exact notification
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOfDaily(notificationTime),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notification',
            largeIcon: const DrawableResourceAndroidBitmap('ic_notification'),
            color: Colors.blue,
            enableVibration: true,
            enableLights: true,
            autoCancel: false,
            ongoing: false,
            showWhen: true,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.public,
            actions: <AndroidNotificationAction>[
              AndroidNotificationAction(
                'mark_complete',
                '✅ Complete',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'snooze',
                '⏰ Snooze 1h',
                showsUserInterface: false,
                cancelNotification: true,
              ),
            ],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
      
      print('Scheduled exact notification for: ${_nextInstanceOfDaily(notificationTime)}');
      return true;
    } catch (e) {
      print('Error scheduling notification: $e');
      return false;
    }
  }
  
  /// Schedule an inexact notification as fallback
  Future<bool> _scheduleInexactNotification(
    int id,
    String title,
    String body,
    TimeOfDay notificationTime,
    String? payload,
  ) async {
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOfDaily(notificationTime),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notification',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.alarmClock,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
      
      print('Scheduled inexact notification for: ${_nextInstanceOfDaily(notificationTime)}');
      return true;
    } catch (e) {
      print('Error scheduling inexact notification: $e');
      return false;
    }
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
    
    developer.log('📅 SCHEDULING NOTIFICATION (LOCAL TIMEZONE):');
    developer.log('   Current local time: $now');
    developer.log('   Target time: ${notificationTime.hour}:${notificationTime.minute.toString().padLeft(2, '0')}');
    developer.log('   Timezone: ${tz.local}');
    developer.log('   Initial scheduled time: $scheduledDate');
    developer.log('   Device timezone: ${DateTime.now().timeZoneName}');
    
    // If the scheduled time is in the past (or within 10 seconds), schedule for next day
    if (scheduledDate.isBefore(now.add(const Duration(seconds: 10)))) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
      developer.log('   ⏰ Time is in past, moved to tomorrow: $scheduledDate');
    }
    
    // Calculate time until notification
    final timeUntil = scheduledDate.difference(now);
    developer.log('   ⏳ Time until notification: ${_formatDuration(timeUntil)}');
    developer.log('   ✅ Final scheduled time: $scheduledDate');
    
    return scheduledDate;
  }

  /// Format duration for logging
  String _formatDuration(Duration duration) {
    if (duration.isNegative) {
      return 'in the past';
    }
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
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
  
  /// Show an immediate notification (useful for testing)
  Future<void> showImmediateNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notification',
          ),
        ),
        payload: payload,
      );
      print('Immediate notification shown: $title');
    } catch (e) {
      print('Error showing immediate notification: $e');
    }
  }
  
  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      return await androidImplementation.areNotificationsEnabled() ?? false;
    }
    return false;
  }
  
  /// Check and request all necessary permissions for notifications
  Future<bool> checkAndRequestNotificationPermissions() async {
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation == null) {
      print('❌ Android implementation not available');
      return false;
    }
    
    print('🔍 Checking notification permissions...');
    
    // Check basic notification permission
    final bool notificationEnabled = await androidImplementation.areNotificationsEnabled() ?? false;
    print('   Basic notifications enabled: $notificationEnabled');
    
    if (!notificationEnabled) {
      print('   📱 Requesting notification permission...');
      final bool? granted = await androidImplementation.requestNotificationsPermission();
      if (granted != true) {
        print('   ❌ Notification permission denied by user');
        return false;
      }
      print('   ✅ Notification permission granted');
    }
    
    // Check exact alarm permission
    final bool canScheduleExact = await androidImplementation.canScheduleExactNotifications() ?? false;
    print('   Exact alarms enabled: $canScheduleExact');
    
    if (!canScheduleExact) {
      print('   ⏰ Requesting exact alarm permission...');
      
      // Recheck after request
      final bool canScheduleAfterRequest = await androidImplementation.canScheduleExactNotifications() ?? false;
      if (!canScheduleAfterRequest) {
        print('   ⚠️  Exact alarm permission not granted - notifications may not be reliable');
        // We can still proceed with inexact scheduling
      } else {
        print('   ✅ Exact alarm permission granted');
      }
    }
    
    // Final check - at minimum we need basic notification permission
    final bool finalCheck = await androidImplementation.areNotificationsEnabled() ?? false;
    print('   🏁 Final permission check: $finalCheck');
    
    return finalCheck;
  }
  
  /// Get all pending notifications
  Future<List<PendingNotificationRequest>> getAllPendingNotifications() async {
    return await flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }
  
  /// Schedule weekly notification
  Future<bool> scheduleWeeklyNotification({
    required int id,
    required String title,
    required String body,
    required int weekday, // 1 = Monday, 7 = Sunday
    required TimeOfDay notificationTime,
    String? payload,
  }) async {
    try {
      final tz.TZDateTime scheduledDate = _nextInstanceOfWeekly(weekday, notificationTime);
      
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notification',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: payload,
      );
      
      print('Scheduled weekly notification for: $scheduledDate');
      return true;
    } catch (e) {
      print('Error scheduling weekly notification: $e');
      return false;
    }
  }
  
  /// Calculate next instance of weekly notification
  tz.TZDateTime _nextInstanceOfWeekly(int weekday, TimeOfDay time) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    
    while (scheduledDate.weekday != weekday) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }
    
    return scheduledDate;
  }
  
  /// Generate unique notification ID based on habit ID and time
  int generateNotificationId(String habitId, TimeOfDay time) {
    return ('${habitId}_${time.hour}_${time.minute}').hashCode.abs();
  }
  
  /// Cancel notifications for a specific habit
  Future<void> cancelNotificationsForHabit(String habitId) async {
    final pendingNotifications = await getPendingNotificationsForHabit(habitId);
    for (final notification in pendingNotifications) {
      await cancelNotification(notification.id);
    }
    print('Cancelled ${pendingNotifications.length} notifications for habit: $habitId');
  }
  
  /// Schedule a notification for a specific habit with per-habit settings
  Future<void> scheduleHabitNotification({
    required String habitId,
    required String habitName,
    required TimeOfDay notificationTime,
  }) async {
    final notificationId = generateNotificationId(habitId, notificationTime);
    
    await scheduleDailyNotification(
      id: notificationId,
      title: habitName,
      body: 'Time to complete your habit: $habitName',
      notificationTime: notificationTime,
      payload: habitId,
    );
    
    print('Scheduled notification for habit "$habitName" at ${notificationTime.hour.toString().padLeft(2, '0')}:${notificationTime.minute.toString().padLeft(2, '0')}');
  }
  
  /// Cancel notification for a specific habit
  Future<void> cancelHabitNotification(String habitId) async {
    await cancelNotificationsForHabit(habitId);
  }
  
  /// Handle snooze action for notifications
  Future<void> _handleSnoozeAction(String habitId) async {
    try {
      // Find the habit
      final habitState = _ref.read(habitNotifierProvider);
      final habit = habitState.habits.firstWhere((h) => h.id == habitId);
      
      // Calculate snooze time (1 hour from now)
      final now = tz.TZDateTime.now(tz.local);
      final snoozeTime = now.add(const Duration(hours: 1));
      
      // Generate a unique ID for the snoozed notification
      final snoozeId = generateNotificationId(habitId, TimeOfDay(hour: snoozeTime.hour, minute: snoozeTime.minute));
      
      // Schedule the snoozed notification
      await flutterLocalNotificationsPlugin.zonedSchedule(
        snoozeId,
        '${habit.name} (Snoozed)',
        'Reminder: Time to complete your habit - ${habit.name}',
        snoozeTime,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_notification',
            largeIcon: const DrawableResourceAndroidBitmap('ic_notification'),
            color: Colors.orange, // Different color for snoozed notifications
            enableVibration: true,
            enableLights: true,
            autoCancel: false,
            ongoing: false,
            showWhen: true,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.public,
            actions: <AndroidNotificationAction>[
              AndroidNotificationAction(
                'mark_complete',
                '✅ Complete',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'snooze',
                '⏰ Snooze 1h',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'dismiss',
                '❌ Dismiss',
                showsUserInterface: false,
                cancelNotification: true,
              ),
            ],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: habitId,
      );
      
      print('Snoozed notification scheduled for ${habit.name} at ${snoozeTime.toString()}');
    } catch (e) {
      print('Error handling snooze action: $e');
    }
  }
  
  /// Schedule a more persistent notification (alarm-like)
  Future<void> scheduleAlarmLikeNotification({
    required String habitId,
    required String habitName,
    required TimeOfDay notificationTime,
  }) async {
    final notificationId = generateNotificationId(habitId, notificationTime);
    final scheduledDateTime = _nextInstanceOfDaily(notificationTime);
    
    print('🔔 SCHEDULING ALARM-LIKE NOTIFICATION:');
    print('   Habit: $habitName');
    print('   ID: $notificationId');
    print('   Time: ${notificationTime.hour.toString().padLeft(2, '0')}:${notificationTime.minute.toString().padLeft(2, '0')}');
    print('   Scheduled DateTime: $scheduledDateTime');
    print('   Current DateTime: ${tz.TZDateTime.now(tz.local)}');
    
    try {
      // Cancel any existing notification with this ID first
      await cancelNotification(notificationId);
      print('   ✅ Cancelled any existing notification with ID: $notificationId');
      
      await flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        habitName,
        'Time to complete your habit: $habitName',
        scheduledDateTime,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.max, // Maximum importance for alarm-like behavior
            priority: Priority.max,
            icon: 'ic_notification',
            largeIcon: const DrawableResourceAndroidBitmap('ic_notification'),
            color: Colors.blue,
            enableVibration: true,
            enableLights: true,
            autoCancel: false, // Don't auto-cancel
            ongoing: false,
            showWhen: true,
            category: AndroidNotificationCategory.alarm, // Use alarm category
            visibility: NotificationVisibility.public,
            fullScreenIntent: true, // Show as full-screen intent when possible
            actions: <AndroidNotificationAction>[
              AndroidNotificationAction(
                'mark_complete',
                '✅ Complete',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'snooze',
                '⏰ Snooze 1h',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'dismiss',
                '❌ Dismiss',
                showsUserInterface: false,
                cancelNotification: true,
              ),
            ],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: habitId,
      );
      
      print('   ✅ Successfully scheduled alarm-like notification!');
      
      // Verify the notification was scheduled by checking pending notifications
      await _verifyNotificationScheduled(notificationId, habitName);
      
    } catch (e) {
      print('   ❌ Error scheduling alarm-like notification: $e');
      rethrow;
    }
  }
  
  /// Verify that a notification was actually scheduled
  Future<void> _verifyNotificationScheduled(int notificationId, String habitName) async {
    try {
      final allPending = await getAllPendingNotifications();
      final thisNotification = allPending.where((req) => req.id == notificationId).toList();
      
      if (thisNotification.isNotEmpty) {
        print('   ✅ VERIFICATION: Notification found in pending list!');
        print('   📋 Total pending notifications: ${allPending.length}');
        for (final pending in allPending) {
          print('      - ID: ${pending.id}, Title: ${pending.title}, Body: ${pending.body}');
        }
      } else {
        print('   ❌ VERIFICATION FAILED: Notification NOT found in pending list!');
        print('   📋 Total pending notifications: ${allPending.length}');
        for (final pending in allPending) {
          print('      - ID: ${pending.id}, Title: ${pending.title}, Body: ${pending.body}');
        }
      }
    } catch (e) {
      print('   ⚠️  Error verifying notification: $e');
    }
  }
  
  /// Schedule a test notification for background testing (1 minute from now)
  Future<void> scheduleTestBackgroundNotification() async {
    final now = tz.TZDateTime.now(tz.local);
    final testTime = now.add(const Duration(minutes: 1));
    
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        999999, // Unique test ID
        'Background Test',
        'This notification tests background delivery - close the app to verify!',
        testTime,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            importance: Importance.max,
            priority: Priority.max,
            icon: 'ic_notification',
            largeIcon: const DrawableResourceAndroidBitmap('ic_notification'),
            color: Colors.green,
            enableVibration: true,
            enableLights: true,
            autoCancel: false,
            ongoing: false,
            showWhen: true,
            category: AndroidNotificationCategory.alarm,
            visibility: NotificationVisibility.public,
            actions: <AndroidNotificationAction>[
              AndroidNotificationAction(
                'mark_complete',
                '✅ Complete',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'snooze',
                '⏰ Snooze 1h',
                showsUserInterface: false,
                cancelNotification: true,
              ),
              AndroidNotificationAction(
                'dismiss',
                '❌ Dismiss',
                showsUserInterface: false,
                cancelNotification: true,
              ),
            ],
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'test_notification',
      );
      
      print('Test background notification scheduled for: ${testTime.toString()}');
    } catch (e) {
      print('Error scheduling test notification: $e');
    }
  }
}
