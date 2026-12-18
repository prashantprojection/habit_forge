import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:uuid/uuid.dart';
import 'package:habit_forge/services/local_storage_service.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/services/notification_service.dart';
import 'package:habit_forge/services/home_widget_service.dart'; // Import HomeWidgetService
import 'package:habit_forge/utils/timezone_utils.dart';

// Provider for NotificationService
final notificationServiceProvider = Provider((ref) => NotificationService(ref));

// Provider for HomeWidgetService
final homeWidgetServiceProvider = Provider((ref) => HomeWidgetService());

final uuid = Uuid();

class HabitState {
  final List<Habit> habits;
  final Set<String> todaysCompletions; // Stores IDs of habits completed today
  final int completedCount;
  final int totalCount;

  HabitState({
    required this.habits,
    required this.todaysCompletions,
    required this.completedCount,
    required this.totalCount,
  });

  HabitState copyWith({
    List<Habit>? habits,
    Set<String>? todaysCompletions,
    int? completedCount,
    int? totalCount,
  }) {
    return HabitState(
      habits: habits ?? this.habits,
      todaysCompletions: todaysCompletions ?? this.todaysCompletions,
      completedCount: completedCount ?? this.completedCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class HabitNotifier extends StateNotifier<HabitState> {
  final LocalStorageService _localStorageService;
  final HomeWidgetService _homeWidgetService; // Add HomeWidgetService
  final NotificationService _notificationService; // Add NotificationService

  HabitNotifier(
    this._localStorageService,
    this._homeWidgetService,
    this._notificationService,
  ) : super(
        HabitState(
          habits: [],
          todaysCompletions: {},
          completedCount: 0,
          totalCount: 0,
        ),
      ) {
    _loadInitialHabits();
  }

  Future<void> _loadInitialHabits() async {
    final storedHabits = await _localStorageService.getHabits();
    if (storedHabits.isEmpty) {
      // Pre-populate if no habits are stored
      final prePopulatedHabits = [
        Habit(
          id: uuid.v4(),
          name: 'Plan Your Day',
          iconCodePoint: Icons.calendar_today_rounded.codePoint,
          iconFontFamily: Icons.calendar_today_rounded.fontFamily,
          creationDate: DateTime.now(),
          type: HabitType.daily,
          category: HabitCategory.productivity,
        ),
        Habit(
          id: uuid.v4(),
          name: 'Drink Water',
          iconCodePoint: Icons.local_drink_rounded.codePoint,
          iconFontFamily: Icons.local_drink_rounded.fontFamily,
          creationDate: DateTime.now(),
          type: HabitType.numericCounter,
          category: HabitCategory.health,
          targetQuantity: 8.0,
          unit: 'glasses',
        ),
        Habit(
          id: uuid.v4(),
          name: 'Read Book/Article',
          iconCodePoint: Icons.book_rounded.codePoint,
          iconFontFamily: Icons.book_rounded.fontFamily,
          creationDate: DateTime.now(),
          type: HabitType.timedGoal,
          category: HabitCategory.learning,
          durationInMinutes: 30,
        ),
        Habit(
          id: uuid.v4(),
          name: 'Exercise',
          iconCodePoint: Icons.fitness_center_rounded.codePoint,
          iconFontFamily: Icons.fitness_center_rounded.fontFamily,
          creationDate: DateTime.now(),
          type: HabitType.timedGoal,
          category: HabitCategory.fitness,
          durationInMinutes: 30,
        ),
        Habit(
          id: uuid.v4(),
          name: 'Meditation',
          iconCodePoint: Icons.self_improvement_rounded.codePoint,
          iconFontFamily: Icons.self_improvement_rounded.fontFamily,
          creationDate: DateTime.now(),
          type: HabitType.timedGoal,
          category: HabitCategory.mindfulness,
          durationInMinutes: 15,
        ),
        Habit(
          id: uuid.v4(),
          name: 'Clean & Organize',
          iconCodePoint: Icons.cleaning_services_rounded.codePoint,
          iconFontFamily: Icons.cleaning_services_rounded.fontFamily,
          creationDate: DateTime.now(),
          type: HabitType.daily,
          category: HabitCategory.personal,
        ),
      ];
      state = state.copyWith(habits: prePopulatedHabits);
      await _saveHabits(); // Save pre-populated habits
    } else {
      state = state.copyWith(habits: storedHabits);
    }
    _updateCounts();
    _updateTodaysCompletions();
    await _homeWidgetService.updateHomeWidget(
      state.habits,
    ); // Update home widget
  }

  Future<void> _saveHabits() async {
    await _localStorageService.saveHabits(state.habits);
  }

  void _updateTodaysCompletions() {
    final updatedCompletions = <String>{};
    for (var habit in state.habits) {
      if (habit.completedDates.any((date) => TimezoneUtils.isToday(date))) {
        updatedCompletions.add(habit.id);
      }
    }
    state = state.copyWith(todaysCompletions: updatedCompletions);
  }

  void _updateCounts() {
    final todayWeekday = TimezoneUtils.getCurrentWeekday(); // Monday is 1, Sunday is 7

    final habitsForToday = state.habits.where((habit) {
      switch (habit.type) {
        case HabitType.daily:
          return true;
        case HabitType.specificDays:
          return habit.frequency.contains(todayWeekday.toDayOfWeek());
        case HabitType.numericCounter:
          return true; // Quantifiable habits are always "due" in a sense, they just track progress
        case HabitType.timedGoal:
          return true; // Timed goals are always "due" in a sense, they just track progress
      }
    }).toList();

    final completedToday = habitsForToday
        .where((habit) => state.todaysCompletions.contains(habit.id))
        .length;

    state = state.copyWith(
      totalCount: habitsForToday.length,
      completedCount: completedToday,
    );
  }

  Future<void> updateHabitProgress(String habitId, double newProgress) async {
    final updatedHabits = state.habits.map((habit) {
      if (habit.id == habitId &&
          (habit.type == HabitType.numericCounter ||
              habit.type == HabitType.timedGoal)) {
        List<DateTime> updatedCompletedDates = List.from(habit.completedDates);
        if (habit.type == HabitType.numericCounter) {
          // Handle numeric counter progress
          double currentProgress =
              habit.currentProgress +
              newProgress; // newProgress is the increment/decrement
          if (habit.targetQuantity != null) {
            currentProgress = currentProgress.clamp(
              0.0,
              habit.targetQuantity!,
            ); // Clamp between 0 and target
          }

          if (habit.targetQuantity != null &&
              currentProgress >= habit.targetQuantity!) {
            final today = TimezoneUtils.getCurrentDateTime();
            if (!updatedCompletedDates.any((date) => TimezoneUtils.isToday(date))) {
              updatedCompletedDates.add(today);
            }
          } else {
            updatedCompletedDates.removeWhere((date) => TimezoneUtils.isToday(date));
          }
          newProgress =
              currentProgress; // Update newProgress to the clamped value
        } else if (habit.type == HabitType.timedGoal) {
          final requiredSeconds = habit.effectiveDurationInSeconds ?? 0;
          if (requiredSeconds > 0 && newProgress >= requiredSeconds) {
            final today = TimezoneUtils.getCurrentDateTime();
            if (!updatedCompletedDates.any((date) => TimezoneUtils.isToday(date))) {
              updatedCompletedDates.add(today);
            }
          } else {
            updatedCompletedDates.removeWhere((date) => TimezoneUtils.isToday(date));
          }
        }

        final newStreak = _calculateStreak(updatedCompletedDates);

        return habit.copyWith(
          currentProgress: newProgress,
          completedDates: updatedCompletedDates,
          streak: newStreak,
        );
      }
      return habit;
    }).toList();

    state = state.copyWith(habits: updatedHabits);
    await _saveHabits();
    _updateTodaysCompletions();
    _updateCounts();
    await _homeWidgetService.updateHomeWidget(
      state.habits,
    ); // Update home widget
  }

  Future<void> resetDailyProgress() async {
    final updatedHabits = state.habits.map((habit) {
      if (habit.type == HabitType.numericCounter) {
        return habit.copyWith(currentProgress: 0.0);
      }
      return habit;
    }).toList();
    state = state.copyWith(habits: updatedHabits);
    await _saveHabits();
    await _homeWidgetService.updateHomeWidget(state.habits);
  }

  Future<void> addHabit(
    String name,
    IconData icon,
    HabitType type, {
    HabitCategory? category,
    List<DayOfWeek>? frequency,
    double? targetQuantity,
    String? unit,
    int? durationInMinutes,
    int? durationInSeconds,
  }) async {
    // Validate timed goals have minimum duration (local validation)
    if (type == HabitType.timedGoal) {
      final effectiveDuration = durationInSeconds ?? (durationInMinutes != null ? durationInMinutes * 60 : 0);
      if (effectiveDuration < 30) {
        throw ArgumentError('Timed goals must have a minimum duration of 30 seconds');
      }
    }
    
    final newHabit = Habit(
      id: uuid.v4(),
      name: name,
      iconCodePoint: icon.codePoint,
      iconFontFamily: icon.fontFamily,
      creationDate: TimezoneUtils.getCurrentDateTime(),
      type: type,
      category: category ?? HabitCategory.other,
      frequency: frequency ?? [], // Provide an empty list if frequency is null
      targetQuantity: targetQuantity,
      unit: unit,
      durationInMinutes: durationInMinutes,
      durationInSeconds: durationInSeconds,
    );
    state = state.copyWith(habits: [...state.habits, newHabit]);
    await _saveHabits();
    _updateCounts();
    await _homeWidgetService.updateHomeWidget(
      state.habits,
    ); // Update home widget

    // Schedule a notification for the new habit (example: 9 AM daily)
    await _notificationService.scheduleDailyNotification(
      id: newHabit.id.hashCode, // Unique ID for the notification
      title: newHabit.name,
      body: 'Time to complete your habit: ${newHabit.name}',
      notificationTime: const TimeOfDay(hour: 9, minute: 0),
      payload: newHabit.id, // Pass habit ID as payload
    );
  }

  Future<void> toggleHabit(String habitId, bool isCompleted) async {
    final updatedHabits = state.habits.map((habit) {
      if (habit.id == habitId) {
        // Prevent timed goals from being marked as incomplete once completed
        if (habit.type == HabitType.timedGoal && isCompleted) {
          return habit; // Return the habit unchanged
        }

        final today = TimezoneUtils.getCurrentDateTime();
        final updatedCompletedDates = List<DateTime>.from(habit.completedDates);

        if (isCompleted) {
          // Mark as incomplete: remove today's date
          updatedCompletedDates.removeWhere((date) => TimezoneUtils.isToday(date));
        } else {
          // Mark as complete: add today's date
          if (!updatedCompletedDates.any((date) => TimezoneUtils.isToday(date))) {
            updatedCompletedDates.add(today);
          }
        }
        final newStreak = _calculateStreak(updatedCompletedDates);
        return habit.copyWith(
          completedDates: updatedCompletedDates,
          streak: newStreak,
        );
      }
      return habit;
    }).toList();

    state = state.copyWith(habits: updatedHabits);
    await _saveHabits();
    _updateTodaysCompletions();
    _updateCounts();
    await _homeWidgetService.updateHomeWidget(
      state.habits,
    ); // Update home widget
  }

  int _calculateStreak(List<DateTime> completedDates) {
    if (completedDates.isEmpty) return 0;

    // Sort dates in descending order
    final sortedDates = List<DateTime>.from(completedDates);
    sortedDates.sort((a, b) => b.compareTo(a));

    int currentStreak = 0;
    DateTime? lastDate;

    for (var i = 0; i < sortedDates.length; i++) {
      final currentDate = sortedDates[i];
      if (lastDate == null) {
        // First date, check if it's today or yesterday
        if (TimezoneUtils.isToday(currentDate)) {
          currentStreak = 1;
        } else if (TimezoneUtils.isYesterday(currentDate)) {
          currentStreak = 1;
        } else {
          break; // Not today or yesterday, streak broken
        }
      } else {
        // Check if the current date is exactly one day before the last date
        final expectedDate = TimezoneUtils.normalizeToStartOfDay(
          lastDate.subtract(const Duration(days: 1)),
        );
        if (TimezoneUtils.isSameDay(currentDate, expectedDate)) {
          currentStreak++;
        } else if (!TimezoneUtils.isSameDay(currentDate, lastDate)) {
          // If it's not the same day and not the previous day, streak is broken
          break;
        }
      }
      lastDate = currentDate;
    }
    return currentStreak;
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return TimezoneUtils.isSameDay(date1, date2);
  }

  Future<void> editHabit(
    String habitId,
    String newName,
    IconData newIcon,
    HabitType newType, {
    HabitCategory? newCategory,
    List<DayOfWeek>? newFrequency,
    double? newTargetQuantity,
    String? newUnit,
    int? newDurationInMinutes,
    int? newDurationInSeconds,
  }) async {
    // Validate timed goals have minimum duration (local validation)
    if (newType == HabitType.timedGoal) {
      final effectiveDuration = newDurationInSeconds ?? (newDurationInMinutes != null ? newDurationInMinutes * 60 : 0);
      if (effectiveDuration < 30) {
        throw ArgumentError('Timed goals must have a minimum duration of 30 seconds');
      }
    }
    
    final updatedHabits = state.habits.map((habit) {
      if (habit.id == habitId) {
        return habit.copyWith(
          name: newName,
          iconCodePoint: newIcon.codePoint,
          iconFontFamily: newIcon.fontFamily,
          type: newType,
          category: newCategory,
          frequency: newFrequency,
          targetQuantity: newTargetQuantity,
          unit: newUnit,
          durationInMinutes: newDurationInMinutes,
          durationInSeconds: newDurationInSeconds,
          updatedAt: TimezoneUtils.getCurrentDateTime(),
        );
      }
      return habit;
    }).toList();
    state = state.copyWith(habits: updatedHabits);
    await _saveHabits();
    _updateCounts(); // Recalculate counts as habit type/frequency might have changed
    await _homeWidgetService.updateHomeWidget(
      state.habits,
    ); // Update home widget
  }

  Future<bool> updateHabitNotificationSettings(
    String habitId, 
    bool enabled, 
    TimeOfDay? notificationTime,
  ) async {
    // If trying to enable notifications, check permissions first
    if (enabled) {
      final hasPermissions = await _notificationService.checkAndRequestNotificationPermissions();
      
      if (!hasPermissions) {
        print('❌ Cannot enable notifications: User denied permissions for habit: $habitId');
        // Keep notification disabled if permissions were denied
        return false;
      }
      
      print('✅ Notification permissions granted, enabling notifications for habit: $habitId');
    }
    
    final updatedHabits = state.habits.map((habit) {
      if (habit.id == habitId) {
        return habit.copyWith(
          notificationEnabled: enabled,
          notificationTime: notificationTime,
        );
      }
      return habit;
    }).toList();
    
    state = state.copyWith(habits: updatedHabits);
    await _saveHabits();
    
    // Handle notification scheduling/canceling
    final habit = updatedHabits.firstWhere((h) => h.id == habitId);
    if (enabled && notificationTime != null) {
      // Schedule alarm-like notification for better background reliability
      await _notificationService.scheduleAlarmLikeNotification(
        habitId: habitId,
        habitName: habit.name,
        notificationTime: notificationTime,
      );
    } else {
      // Cancel notification
      await _notificationService.cancelHabitNotification(habitId);
    }
    
    await _homeWidgetService.updateHomeWidget(state.habits);
    return true;
  }

  Future<void> deleteHabit(String habitId) async {
    final updatedHabits = state.habits
        .where((habit) => habit.id != habitId)
        .toList();
    final updatedCompletions = Set<String>.from(state.todaysCompletions)
      ..remove(habitId);
    state = state.copyWith(
      habits: updatedHabits,
      todaysCompletions: updatedCompletions,
    );
    await _saveHabits();
    _updateCounts();
    await _homeWidgetService.updateHomeWidget(
      state.habits,
    ); // Update home widget
  }
}

final habitNotifierProvider = StateNotifierProvider<HabitNotifier, HabitState>((
  ref,
) {
  final localStorageService = ref.watch(localStorageServiceProvider);
  final homeWidgetService = ref.watch(
    homeWidgetServiceProvider,
  ); // Watch HomeWidgetService
  final notificationService = ref.watch(
    notificationServiceProvider,
  ); // Watch NotificationService
  final notifier = HabitNotifier(
    localStorageService,
    homeWidgetService,
    notificationService,
  );

  return notifier;
});