/// Utilities for handling timezone-aware date operations based on device local time
/// This ensures consistent behavior using the user's phone's local timezone
class TimezoneUtils {
  /// Gets the current date from the device's local timezone, normalized to start of day
  /// This ensures that date comparisons work correctly regardless of the time of day
  static DateTime getCurrentDate() {
    final now = DateTime.now();
    // Normalize to start of day in local timezone
    return DateTime(now.year, now.month, now.day);
  }
  
  /// Gets the current date and time from the device's local timezone
  static DateTime getCurrentDateTime() {
    return DateTime.now(); // DateTime.now() automatically uses device's local timezone
  }
  
  /// Normalizes a DateTime to the start of its day in local timezone
  /// This is useful for comparing dates without considering time
  static DateTime normalizeToStartOfDay(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }
  
  /// Checks if two dates are the same day, ignoring time
  /// This is timezone-safe and works correctly for date comparisons
  static bool isSameDay(DateTime date1, DateTime date2) {
    final normalized1 = normalizeToStartOfDay(date1);
    final normalized2 = normalizeToStartOfDay(date2);
    return normalized1.isAtSameMomentAs(normalized2);
  }
  
  /// Checks if a date is today in the user's local timezone
  static bool isToday(DateTime date) {
    return isSameDay(date, getCurrentDate());
  }
  
  /// Checks if a date is yesterday in the user's local timezone
  static bool isYesterday(DateTime date) {
    final yesterday = getCurrentDate().subtract(const Duration(days: 1));
    return isSameDay(date, yesterday);
  }
  
  /// Gets yesterday's date normalized to start of day
  static DateTime getYesterday() {
    return getCurrentDate().subtract(const Duration(days: 1));
  }
  
  /// Gets tomorrow's date normalized to start of day
  static DateTime getTomorrow() {
    return getCurrentDate().add(const Duration(days: 1));
  }
  
  /// Checks if a reset should occur based on last reset date
  /// Returns true if:
  /// - lastResetDate is null (first run)
  /// - lastResetDate is not today (new day detected)
  static bool shouldResetDaily(DateTime? lastResetDate) {
    if (lastResetDate == null) return true;
    
    final today = getCurrentDate();
    final normalizedLastReset = normalizeToStartOfDay(lastResetDate);
    
    return !normalizedLastReset.isAtSameMomentAs(today);
  }
  
  /// Gets the number of days between two dates
  /// This is useful for calculating streaks and progress
  static int daysBetween(DateTime start, DateTime end) {
    final startNormalized = normalizeToStartOfDay(start);
    final endNormalized = normalizeToStartOfDay(end);
    return endNormalized.difference(startNormalized).inDays;
  }
  
  /// Checks if a date matches a specific weekday
  /// Monday = 1, Tuesday = 2, ..., Sunday = 7
  static bool isWeekday(DateTime date, int weekday) {
    return date.weekday == weekday;
  }
  
  /// Gets the current weekday (1-7, Monday to Sunday)
  static int getCurrentWeekday() {
    return getCurrentDateTime().weekday;
  }
  
  /// Formats a date for display in a consistent, timezone-aware manner
  static String formatDate(DateTime date) {
    final now = getCurrentDate();
    final difference = daysBetween(date, now);
    
    if (difference == 0) {
      return 'today';
    } else if (difference == -1) {
      return 'yesterday';
    } else if (difference == 1) {
      return 'tomorrow';
    } else if (difference < -1 && difference >= -7) {
      return '${-difference} days ago';
    } else if (difference > 1 && difference <= 7) {
      return 'in $difference days';
    } else if (difference < -7 && difference >= -30) {
      final weeks = (-difference / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference > 7 && difference <= 30) {
      final weeks = (difference / 7).floor();
      return weeks == 1 ? 'in 1 week' : 'in $weeks weeks';
    } else if (difference < -30 && difference >= -365) {
      final months = (-difference / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else if (difference > 30 && difference <= 365) {
      final months = (difference / 30).floor();
      return months == 1 ? 'in 1 month' : 'in $months months';
    } else if (difference < -365) {
      final years = (-difference / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    } else {
      final years = (difference / 365).floor();
      return years == 1 ? 'in 1 year' : 'in $years years';
    }
  }
  
  /// Debug helper to log device's timezone information
  /// Useful for troubleshooting timezone-related issues
  static void debugTimezoneInfo() {
    final now = DateTime.now(); // Device's local time
    final utc = now.toUtc();
    final local = now.toLocal();
    
    print('🕐 Device Timezone Debug Info:');
    print('   Device Local DateTime: $now');
    print('   UTC DateTime: $utc');
    print('   Local DateTime: $local');
    print('   Device Timezone Offset: ${now.timeZoneOffset}');
    print('   Device Timezone Name: ${now.timeZoneName}');
    print('   Normalized Today: ${getCurrentDate()}');
  }
}
