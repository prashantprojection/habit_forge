import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/theme_provider.dart';
import 'package:habit_forge/utils/time_of_day_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider for managing the selected time theme (morning/afternoon/evening/night)
class TimeThemeNotifier extends StateNotifier<TimeTheme> {
  static const String _storageKey = 'selected_time_theme';
  final Ref _ref;

  TimeThemeNotifier(this._ref) : super(TimeTheme.morning) {
    _loadSavedTheme();
  }

  /// Load the saved theme from SharedPreferences, or use current time as default
  Future<void> _loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedThemeIndex = prefs.getInt(_storageKey);

    if (savedThemeIndex != null &&
        savedThemeIndex >= 0 &&
        savedThemeIndex < TimeTheme.values.length) {
      state = TimeTheme.values[savedThemeIndex];
      _updateAppThemeMode();
    } else {
      // Default to current time if no saved preference
      state = TimeOfDayHelper.getCurrentTimeOfDay();
      _updateAppThemeMode();
    }
  }

  /// Change the time theme and persist the selection
  Future<void> setTimeTheme(TimeTheme timeOfDay) async {
    state = timeOfDay;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_storageKey, timeOfDay.index);

    // Update app theme mode to match time theme
    _updateAppThemeMode();
  }

  /// Update the app's theme mode based on the current time theme
  void _updateAppThemeMode() {
    final shouldBeDark = TimeOfDayHelper.shouldUseDarkMode(state);
    final themeNotifier = _ref.read(themeNotifierProvider.notifier);
    final currentThemeState = _ref.read(themeNotifierProvider);

    final newMode = shouldBeDark ? ThemeMode.dark : ThemeMode.light;

    // Only update if the mode has changed
    if (currentThemeState.mode != newMode) {
      themeNotifier.state = currentThemeState.copyWith(mode: newMode);
    }
  }

  /// Get the greeting text for the current theme
  String getGreeting({String? userName}) {
    return TimeOfDayHelper.getGreetingForTime(state, userName: userName);
  }

  /// Get the background image path for the current theme
  String getBackgroundImage() {
    return TimeOfDayHelper.getBackgroundImageForTime(state);
  }
}

/// Provider instance for the time theme
final timeThemeProvider = StateNotifierProvider<TimeThemeNotifier, TimeTheme>((
  ref,
) {
  return TimeThemeNotifier(ref);
});
