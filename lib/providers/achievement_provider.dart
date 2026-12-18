import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/achievement.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/providers/storage_provider.dart';

import 'package:habit_forge/services/local_storage_service.dart';

final achievementNotifierProvider =
    StateNotifierProvider<AchievementNotifier, List<Achievement>>((ref) {
  final localStorageService = ref.watch(localStorageServiceProvider);
  return AchievementNotifier(localStorageService, ref);
});

class AchievementNotifier extends StateNotifier<List<Achievement>> {
  final LocalStorageService _localStorageService;
  final Ref _ref; // Add Ref to access other providers

  AchievementNotifier(this._localStorageService, this._ref)
      : super([]) {
    _loadAchievements();
    // Listen for changes in the habit state to re-evaluate achievements
    _ref.listen<HabitState>(habitNotifierProvider, (previous, next) {
      onHabitStateChanged(next);
    });
  }

  final List<Achievement> _allAchievements = [
    Achievement(
      id: 'first_habit',
      title: 'First Step',
      description: 'Complete your first habit.',
      iconCodePoint: Icons.star_border.codePoint,
      iconFontFamily: Icons.star_border.fontFamily,
      type: AchievementType.totalHabits,
      targetValue: 1,
    ),
    Achievement(
      id: 'three_day_streak',
      title: 'Getting Started',
      description: 'Achieve a 3-day streak on any habit.',
      iconCodePoint: Icons.looks_3.codePoint,
      iconFontFamily: Icons.looks_3.fontFamily,
      type: AchievementType.streak,
      targetValue: 3,
    ),
    Achievement(
      id: 'seven_day_streak',
      title: 'Weekly Warrior',
      description: 'Achieve a 7-day streak on any habit.',
      iconCodePoint: Icons.local_fire_department.codePoint,
      iconFontFamily: Icons.local_fire_department.fontFamily,
      type: AchievementType.streak,
      targetValue: 7,
    ),
    Achievement(
      id: 'thirty_day_streak',
      title: 'Habit Champion',
      description: 'Achieve a 30-day streak on any habit.',
      iconCodePoint: Icons.emoji_events.codePoint,
      iconFontFamily: Icons.emoji_events.fontFamily,
      type: AchievementType.streak,
      targetValue: 30,
    ),
    Achievement(
      id: 'five_habits_mastered',
      title: 'Habit Collector',
      description: 'Complete 5 different habits at least once.',
      iconCodePoint: Icons.library_books.codePoint,
      iconFontFamily: Icons.library_books.fontFamily,
      type: AchievementType.totalHabits,
      targetValue: 5,
    ),
    Achievement(
      id: 'perfect_week',
      title: 'Perfect Week',
      description: 'Complete all your habits for 7 consecutive days.',
      iconCodePoint: Icons.calendar_today.codePoint,
      iconFontFamily: Icons.calendar_today.fontFamily,
      type: AchievementType.perfectWeek,
      targetValue: 7,
    ),
    Achievement(
      id: 'consistency_master',
      title: 'Consistency Master',
      description: 'Complete any habit for 15 days this month.',
      iconCodePoint: Icons.timeline.codePoint,
      iconFontFamily: Icons.timeline.fontFamily,
      type: AchievementType.consistency,
      targetValue: 15,
    ),
    Achievement(
      id: 'habit_dedication',
      title: 'Dedicated Soul',
      description: 'Keep at least one habit active for 60 days.',
      iconCodePoint: Icons.favorite.codePoint,
      iconFontFamily: Icons.favorite.fontFamily,
      type: AchievementType.dedication,
      targetValue: 60,
    ),
    Achievement(
      id: 'comeback_kid',
      title: 'Comeback Kid',
      description: 'Return to a habit after missing 3+ days.',
      iconCodePoint: Icons.refresh.codePoint,
      iconFontFamily: Icons.refresh.fontFamily,
      type: AchievementType.perseverance,
      targetValue: 1,
    ),
    Achievement(
      id: 'daily_champion',
      title: 'Daily Champion',
      description: 'Complete all daily habits for 14 consecutive days.',
      iconCodePoint: Icons.shield.codePoint,
      iconFontFamily: Icons.shield.fontFamily,
      type: AchievementType.perfectWeek,
      targetValue: 14,
    ),
  ];

  Future<void> _loadAchievements() async {
    final storedAchievements = await _localStorageService.getAchievements();
    if (storedAchievements.isEmpty) {
      state = _allAchievements;
      _saveAchievements();
    } else {
      // Merge stored achievements with predefined ones to handle new achievements
      final Map<String, Achievement> mergedAchievements = {
        for (var ach in _allAchievements) ach.id: ach
      };
      for (var storedAch in storedAchievements) {
        if (mergedAchievements.containsKey(storedAch.id)) {
          mergedAchievements[storedAch.id] = storedAch;
        }
      }
      state = mergedAchievements.values.toList();
    }
    // After loading, check achievements with the current habit state
    final currentHabitState = _ref.read(habitNotifierProvider);
    _checkAchievements(currentHabitState);
  }

  Future<void> _saveAchievements() async {
    await _localStorageService.saveAchievements(state);
  }

  void _checkAchievements(HabitState currentHabitState) {
    List<Achievement> updatedAchievements = List.from(state);
    bool changed = false;

    // Check for 'First Step' and 'Habit Master' (total habits completed)
    final completedHabitsCount = currentHabitState.habits.where((habit) => habit.completedDates.isNotEmpty).length;
    for (var i = 0; i < updatedAchievements.length; i++) {
      final achievement = updatedAchievements[i];
      if (!achievement.isUnlocked && achievement.type == AchievementType.totalHabits) {
        if (completedHabitsCount >= achievement.targetValue) {
          updatedAchievements[i] = achievement.copyWith(
            isUnlocked: true,
            unlockedDate: DateTime.now(),
          );
          changed = true;
        }
      }
    }

    // Check for 'Streak Enthusiast' (10-day streak)
    for (var habit in currentHabitState.habits) {
      for (var i = 0; i < updatedAchievements.length; i++) {
        final achievement = updatedAchievements[i];
        if (!achievement.isUnlocked && achievement.type == AchievementType.streak) {
          if (habit.streak >= achievement.targetValue) {
            updatedAchievements[i] = achievement.copyWith(
              isUnlocked: true,
              unlockedDate: DateTime.now(),
            );
            changed = true;
          }
        }
      }
    }

    // Check for 'Perfect Week'
    for (var i = 0; i < updatedAchievements.length; i++) {
      final achievement = updatedAchievements[i];
      if (!achievement.isUnlocked && achievement.type == AchievementType.perfectWeek) {
        bool perfectWeekAchieved = true;
        // A perfect week is when for the last 7 days, all habits scheduled for each day were completed.
        for (int j = 0; j < 7; j++) {
          final dateToCheck = DateTime.now().subtract(Duration(days: j));
          final habitsForDay = currentHabitState.habits.where((habit) => habit.frequency.contains(dateToCheck.weekday.toDayOfWeek())).toList();
          if (habitsForDay.isEmpty) {
            perfectWeekAchieved = false; // No habits for this day, can't be perfect
            break;
          }
          for (var habit in habitsForDay) {
            if (!habit.completedDates.any((completedDate) =>
                completedDate.year == dateToCheck.year &&
                completedDate.month == dateToCheck.month &&
                completedDate.day == dateToCheck.day)) {
              perfectWeekAchieved = false;
              break;
            }
          }
          if (!perfectWeekAchieved) break;
        }

        if (perfectWeekAchieved) {
          updatedAchievements[i] = achievement.copyWith(
            isUnlocked: true,
            unlockedDate: DateTime.now(),
          );
          changed = true;
        }
      }
    }

    if (changed) {
      state = updatedAchievements;
      _saveAchievements();
    }
  }

  // This method should be called whenever habit state changes
  void onHabitStateChanged(HabitState newHabitState) {
    _checkAchievements(newHabitState);
  }
}