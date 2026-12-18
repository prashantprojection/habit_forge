import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:intl/intl.dart';

/// Advanced timezone debugging utilities for notification system
class TimezoneDebugUtils {
  
  /// Initialize timezone data and log comprehensive timezone information
  static Future<void> initializeAndDebugTimezones() async {
    // Initialize timezone data
    tzdata.initializeTimeZones();
    
    // Get device timezone information
    final deviceNow = DateTime.now();
    final deviceLocal = deviceNow.toLocal();
    final deviceUtc = deviceNow.toUtc();
    
    // Get timezone package information
    final tzNow = tz.TZDateTime.now(tz.local);
    final tzUtc = tz.TZDateTime.now(tz.UTC);
    
    print('🌍 COMPREHENSIVE TIMEZONE DEBUG INFO:');
    print('═══════════════════════════════════════════════════════════════');
    print('');
    print('📱 DEVICE TIMEZONE INFO:');
    print('   Current DateTime.now(): $deviceNow');
    print('   Local time: $deviceLocal');
    print('   UTC time: $deviceUtc');
    print('   Timezone offset: ${deviceNow.timeZoneOffset}');
    print('   Timezone name: ${deviceNow.timeZoneName}');
    print('');
    print('🌐 TIMEZONE PACKAGE INFO:');
    print('   tz.TZDateTime.now(tz.local): $tzNow');
    print('   tz.TZDateTime.now(tz.UTC): $tzUtc');
    print('   tz.local location: ${tz.local}');
    print('   tz.UTC location: ${tz.UTC}');
    print('');
    print('🔍 TIMEZONE COMPARISON:');
    print('   Device vs tz.local match: ${deviceNow.toLocal().isAtSameMomentAs(tzNow)}');
    print('   Device vs tz.UTC difference: ${deviceNow.toLocal().difference(tzUtc)}');
    print('');
    print('⏰ TIME FORMATTING TEST:');
    final timeFormat = DateFormat('HH:mm:ss zzz');
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm:ss zzz');
    print('   Device time formatted: ${dateFormat.format(deviceNow)}');
    print('   tz.local time formatted: ${dateFormat.format(tzNow)}');
    print('');
    
    // Test notification scheduling scenarios
    _testNotificationSchedulingScenarios();
  }
  
  /// Test various notification scheduling scenarios
  static void _testNotificationSchedulingScenarios() {
    print('🧪 NOTIFICATION SCHEDULING SCENARIOS:');
    print('═══════════════════════════════════════════════════════════════');
    
    final now = tz.TZDateTime.now(tz.local);
    final testTimes = [
      TimeOfDay(hour: 9, minute: 0),   // Morning
      TimeOfDay(hour: 12, minute: 30), // Midday
      TimeOfDay(hour: 18, minute: 0),  // Evening
      TimeOfDay(hour: 23, minute: 59), // Late night
    ];
    
    for (final timeOfDay in testTimes) {
      final scheduled = _calculateNextInstance(now, timeOfDay);
      final localFormatted = DateFormat('yyyy-MM-dd HH:mm:ss').format(scheduled);
      final timeUntil = scheduled.difference(now);
      
      print('   🕐 Target time: ${timeOfDay.formatAsString()}');
      print('      Scheduled for: $localFormatted');
      print('      Time until: ${_formatDuration(timeUntil)}');
      print('      Is today: ${scheduled.day == now.day}');
      print('');
    }
  }
  
  /// Calculate next instance of daily notification (similar to notification service)
  static tz.TZDateTime _calculateNextInstance(tz.TZDateTime now, TimeOfDay notificationTime) {
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      notificationTime.hour,
      notificationTime.minute,
    );
    
    // If the scheduled time is in the past, schedule for next day
    if (scheduledDate.isBefore(now.add(const Duration(seconds: 10)))) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
  }
  
  /// Format duration for display
  static String _formatDuration(Duration duration) {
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
  
  /// Get detailed timezone info for a specific date/time
  static Map<String, dynamic> getTimezoneInfoForDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final utc = dateTime.toUtc();
    
    return {
      'original': dateTime.toString(),
      'local': local.toString(),
      'utc': utc.toString(),
      'timezoneOffset': dateTime.timeZoneOffset.inHours,
      'timezoneName': dateTime.timeZoneName,
      'isUtc': dateTime.isUtc,
      'formattedLocal': DateFormat('yyyy-MM-dd HH:mm:ss zzz').format(local),
      'formattedUtc': DateFormat('yyyy-MM-dd HH:mm:ss zzz').format(utc),
    };
  }
  
  /// Verify notification time conversion
  static void verifyNotificationTimeConversion(TimeOfDay timeOfDay) {
    print('🔍 VERIFYING NOTIFICATION TIME CONVERSION:');
    print('═══════════════════════════════════════════════════════════════');
    
    final deviceNow = DateTime.now();
    final tzNow = tz.TZDateTime.now(tz.local);
    
    // Convert TimeOfDay to different representations
    final deviceDateTime = DateTime(
      deviceNow.year,
      deviceNow.month,
      deviceNow.day,
      timeOfDay.hour,
      timeOfDay.minute,
    );
    
    final tzDateTime = tz.TZDateTime(
      tz.local,
      tzNow.year,
      tzNow.month,
      tzNow.day,
      timeOfDay.hour,
      timeOfDay.minute,
    );
    
    print('   🕐 TimeOfDay: ${timeOfDay.formatAsString()}');
    print('   Device DateTime: $deviceDateTime');
    print('   tz DateTime: $tzDateTime');
    print('   Are equal: ${deviceDateTime.isAtSameMomentAs(tzDateTime)}');
    print('   Device timezone: ${deviceDateTime.timeZoneName}');
    print('   tz timezone: ${tzDateTime.location}');
    print('');
  }
  
  /// Test timezone consistency across different parts of the app
  static Future<void> testTimezoneConsistency() async {
    print('🔄 TESTING TIMEZONE CONSISTENCY:');
    print('═══════════════════════════════════════════════════════════════');
    
    // Test 1: Device vs tz package consistency
    final deviceNow = DateTime.now();
    final tzNow = tz.TZDateTime.now(tz.local);
    
    print('   Test 1 - Device vs tz package:');
    print('      Device: $deviceNow');
    print('      tz package: $tzNow');
    print('      Difference: ${deviceNow.difference(tzNow).inMilliseconds}ms');
    print('');
    
    // Test 2: TimeOfDay conversion consistency
    final testTime = TimeOfDay(hour: 14, minute: 30);
    verifyNotificationTimeConversion(testTime);
    
    // Test 3: Notification scheduling consistency
    final now = tz.TZDateTime.now(tz.local);
    final scheduled = _calculateNextInstance(now, testTime);
    
    print('   Test 3 - Notification scheduling:');
    print('      Current time: ${DateFormat('HH:mm:ss').format(now)}');
    print('      Target time: ${testTime.formatAsString()}');
    print('      Scheduled time: ${DateFormat('HH:mm:ss').format(scheduled)}');
    print('      Same day: ${scheduled.day == now.day}');
    print('');
  }
}

/// Extension for TimeOfDay to provide consistent formatting
extension TimeOfDayFormatting on TimeOfDay {
  /// Format TimeOfDay as HH:mm string
  String formatAsString() {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
  
  /// Convert TimeOfDay to DateTime for the current day
  DateTime toDateTimeToday() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, hour, minute);
  }
  
  /// Convert TimeOfDay to tz.TZDateTime for the current day
  tz.TZDateTime toTZDateTimeToday() {
    final now = tz.TZDateTime.now(tz.local);
    return tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
  }
}