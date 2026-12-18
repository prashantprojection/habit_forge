enum TimeTheme { morning, afternoon, evening, night }

class TimeOfDayHelper {
  /// Get the current time period based on the hour of the day
  /// - Morning: 5:00 - 11:59
  /// - Afternoon: 12:00 - 16:59
  /// - Evening: 17:00 - 20:59
  /// - Night: 21:00 - 4:59
  static TimeTheme getCurrentTimeOfDay() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return TimeTheme.morning;
    } else if (hour >= 12 && hour < 17) {
      return TimeTheme.afternoon;
    } else if (hour >= 17 && hour < 21) {
      return TimeTheme.evening;
    } else {
      return TimeTheme.night;
    }
  }

  /// Get appropriate greeting based on provided time of day
  static String getGreetingForTime(TimeTheme timeOfDay, {String? userName}) {
    String greeting;

    switch (timeOfDay) {
      case TimeTheme.morning:
        greeting = 'Good morning';
        break;
      case TimeTheme.afternoon:
        greeting = 'Good afternoon';
        break;
      case TimeTheme.evening:
        greeting = 'Good evening';
        break;
      case TimeTheme.night:
        greeting = 'Good night';
        break;
    }

    if (userName != null && userName.isNotEmpty) {
      return '$greeting, $userName!';
    }
    return '$greeting!';
  }

  /// Get appropriate greeting based on current time (legacy method for compatibility)
  static String getGreeting({String? userName}) {
    final timeOfDay = getCurrentTimeOfDay();
    return getGreetingForTime(timeOfDay, userName: userName);
  }

  /// Get the background image asset path based on provided time of day
  static String getBackgroundImageForTime(TimeTheme timeOfDay) {
    switch (timeOfDay) {
      case TimeTheme.morning:
        return 'assets/images/backgrounds/morning_background.png';
      case TimeTheme.afternoon:
        return 'assets/images/backgrounds/afternoon_background.png';
      case TimeTheme.evening:
        return 'assets/images/backgrounds/evening_background.png';
      case TimeTheme.night:
        return 'assets/images/backgrounds/night_background.png';
    }
  }

  /// Get the background image (legacy method for compatibility)
  static String getBackgroundImage() {
    final timeOfDay = getCurrentTimeOfDay();
    return getBackgroundImageForTime(timeOfDay);
  }

  /// Get display name for time theme
  static String getDisplayName(TimeTheme timeOfDay) {
    switch (timeOfDay) {
      case TimeTheme.morning:
        return 'Morning 🌅';
      case TimeTheme.afternoon:
        return 'Afternoon ☀️';
      case TimeTheme.evening:
        return 'Evening 🌆';
      case TimeTheme.night:
        return 'Night 🌙';
    }
  }

  /// Determine if dark mode should be used based on time theme
  /// Evening and Night use dark mode for better visibility
  static bool shouldUseDarkMode(TimeTheme timeOfDay) {
    switch (timeOfDay) {
      case TimeTheme.evening:
      case TimeTheme.night:
        return true;
      case TimeTheme.morning:
      case TimeTheme.afternoon:
        return false;
    }
  }
}
