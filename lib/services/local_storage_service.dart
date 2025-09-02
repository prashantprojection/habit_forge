import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/models/achievement.dart';

class LocalStorageService {
  static const String _habitsKey = 'habits';
  static const String _achievementsKey = 'achievements';
  static const String _onboardingCompletedKey = 'onboardingCompleted';
  static const String _showcaseCompletedKey = 'showcaseCompleted';
  static const String _userNameKey = 'userName';
  static const String _lastResetDateKey = 'lastResetDate';
  static const String _themeModeKey = 'themeMode';

  Future<List<Habit>> getHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final habitsJson = prefs.getStringList(_habitsKey);
    if (habitsJson == null) {
      return [];
    }
    return habitsJson
        .map((jsonString) => Habit.fromJson(json.decode(jsonString) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final habitsJson = habits.map((habit) => json.encode(habit.toJson())).toList();
    await prefs.setStringList(_habitsKey, habitsJson);
  }

  Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = prefs.getStringList(_achievementsKey);
    if (achievementsJson == null) {
      return [];
    }
    return achievementsJson
        .map((jsonString) => Achievement.fromJson(json.decode(jsonString) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = achievements.map((achievement) => json.encode(achievement.toJson())).toList();
    await prefs.setStringList(_achievementsKey, achievementsJson);
  }

  Future<bool> getOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingCompletedKey, completed);
  }

  Future<bool> getShowcaseCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_showcaseCompletedKey) ?? false;
  }

  Future<void> setShowcaseCompleted(bool completed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showcaseCompletedKey, completed);
  }

  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name);
  }

  Future<DateTime?> getLastResetDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateString = prefs.getString(_lastResetDateKey);
    if (dateString == null) {
      return null;
    }
    return DateTime.tryParse(dateString);
  }

  Future<void> setLastResetDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastResetDateKey, date.toIso8601String());
  }

  Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey);
  }

  Future<void> setThemeMode(String themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, themeMode);
  }
}
