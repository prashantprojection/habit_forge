import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/models/achievement.dart';
import 'package:habit_forge/models/medication.dart';
import 'package:habit_forge/models/todo.dart';

class LocalStorageService {
  static const String _habitsKey = 'habits';
  static const String _achievementsKey = 'achievements';
  static const String _onboardingCompletedKey = 'onboardingCompleted';
  static const String _showcaseCompletedKey = 'showcaseCompleted';
  static const String _userNameKey = 'userName';
  static const String _lastResetDateKey = 'lastResetDate';

  static const String _themeModeKey = 'themeMode';
  static const String _themeVariantKey = 'themeVariant';
  static const String _medicationsKey = 'medications';
  static const String _todosKey = 'todos';
  static const String _notificationsEnabledKey = 'notificationsEnabled';

  Future<List<Habit>> getHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final habitsJson = prefs.getStringList(_habitsKey);
    if (habitsJson == null) {
      return [];
    }
    return habitsJson
        .map(
          (jsonString) =>
              Habit.fromJson(json.decode(jsonString) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final habitsJson = habits
        .map((habit) => json.encode(habit.toJson()))
        .toList();
    await prefs.setStringList(_habitsKey, habitsJson);
  }

  Future<List<Achievement>> getAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = prefs.getStringList(_achievementsKey);
    if (achievementsJson == null) {
      return [];
    }
    return achievementsJson
        .map(
          (jsonString) => Achievement.fromJson(
            json.decode(jsonString) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> saveAchievements(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final achievementsJson = achievements
        .map((achievement) => json.encode(achievement.toJson()))
        .toList();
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

  Future<String> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey) ?? 'light';
  }

  Future<void> setThemeMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode);
  }

  Future<String?> getThemeVariant() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeVariantKey);
  }

  Future<void> setThemeVariant(String variant) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeVariantKey, variant);
  }

  Future<List<Medication>> getMedications() async {
    final prefs = await SharedPreferences.getInstance();
    final medicationsJson = prefs.getStringList(_medicationsKey);
    if (medicationsJson == null) {
      return [];
    }
    return medicationsJson
        .map(
          (jsonString) => Medication.fromJson(
            json.decode(jsonString) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  Future<void> saveMedications(List<Medication> medications) async {
    final prefs = await SharedPreferences.getInstance();
    final medicationsJson = medications
        .map((medication) => json.encode(medication.toJson()))
        .toList();
    await prefs.setStringList(_medicationsKey, medicationsJson);
  }

  Future<List<Todo>> getTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = prefs.getStringList(_todosKey);
    if (todosJson == null) {
      return [];
    }
    return todosJson
        .map(
          (jsonString) =>
              Todo.fromJson(json.decode(jsonString) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> saveTodos(List<Todo> todos) async {
    final prefs = await SharedPreferences.getInstance();
    final todosJson = todos.map((todo) => json.encode(todo.toJson())).toList();
    await prefs.setStringList(_todosKey, todosJson);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }
}
