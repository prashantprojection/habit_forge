import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/utils/app_icons.dart';

enum HabitType { daily, specificDays, numericCounter, timedGoal }

enum HabitCategory {
  health,
  fitness,
  personal,
  learning,
  mindfulness,
  productivity,
  social,
  creative,
  financial,
  other
}

extension HabitCategoryExtension on HabitCategory {
  String get displayName {
    switch (this) {
      case HabitCategory.health:
        return 'Health';
      case HabitCategory.fitness:
        return 'Fitness';
      case HabitCategory.personal:
        return 'Personal Care';
      case HabitCategory.learning:
        return 'Learning';
      case HabitCategory.mindfulness:
        return 'Mindfulness';
      case HabitCategory.productivity:
        return 'Productivity';
      case HabitCategory.social:
        return 'Social';
      case HabitCategory.creative:
        return 'Creative';
      case HabitCategory.financial:
        return 'Financial';
      case HabitCategory.other:
        return 'Other';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitCategory.health:
        return Icons.favorite;
      case HabitCategory.fitness:
        return Icons.fitness_center;
      case HabitCategory.personal:
        return Icons.person;
      case HabitCategory.learning:
        return Icons.school;
      case HabitCategory.mindfulness:
        return Icons.self_improvement;
      case HabitCategory.productivity:
        return Icons.work;
      case HabitCategory.social:
        return Icons.people;
      case HabitCategory.creative:
        return Icons.palette;
      case HabitCategory.financial:
        return Icons.attach_money;
      case HabitCategory.other:
        return Icons.category;
    }
  }

  Color get color {
    switch (this) {
      case HabitCategory.health:
        return Colors.red;
      case HabitCategory.fitness:
        return Colors.orange;
      case HabitCategory.personal:
        return Colors.purple;
      case HabitCategory.learning:
        return Colors.blue;
      case HabitCategory.mindfulness:
        return Colors.green;
      case HabitCategory.productivity:
        return Colors.indigo;
      case HabitCategory.social:
        return Colors.pink;
      case HabitCategory.creative:
        return Colors.amber;
      case HabitCategory.financial:
        return Colors.teal;
      case HabitCategory.other:
        return Colors.grey;
    }
  }
}

enum DayOfWeek { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

extension DayOfWeekExtension on int {
  DayOfWeek toDayOfWeek() {
    switch (this) {
      case 1: return DayOfWeek.monday;
      case 2: return DayOfWeek.tuesday;
      case 3: return DayOfWeek.wednesday;
      case 4: return DayOfWeek.thursday;
      case 5: return DayOfWeek.friday;
      case 6: return DayOfWeek.saturday;
      case 7: return DayOfWeek.sunday;
      default: throw ArgumentError('Invalid weekday: $this');
    }
  }
}

class Habit {
  final String id;
  final String name;
  final int iconCodePoint;
  final String? iconFontFamily;
  
  final DateTime creationDate;
  final HabitType type;
  final HabitCategory category;
  final List<DayOfWeek> frequency; // Changed from List<int>
  
  final double? targetQuantity;
  final String? unit;
  final int? durationInMinutes; // Deprecated: kept for backward compatibility
  final int? durationInSeconds; // New: preferred field for duration storage
  final List<DateTime> completedDates;
  final int streak;
  final bool isArchived; // Added from previous phase if not present
  final DateTime updatedAt; // Added from previous phase if not present
  final double currentProgress; // For numeric counter
  final DateTime? timerStartTime; // For timed goal
  
  // Notification settings
  final bool notificationEnabled;
  final TimeOfDay? notificationTime;

  Habit({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    this.iconFontFamily,

    required this.creationDate,
    this.type = HabitType.daily,
    this.category = HabitCategory.other,
    List<DayOfWeek>? frequency,

    this.targetQuantity,
    this.unit,
    this.durationInMinutes, // Deprecated
    this.durationInSeconds, // Preferred
    List<DateTime>? completedDates,
    int? streak,
    this.isArchived = false,
    DateTime? updatedAt,
    this.currentProgress = 0.0,
    this.timerStartTime,
    
    // Notification settings
    this.notificationEnabled = false,
    this.notificationTime,
  })  : frequency = frequency ?? DayOfWeek.values, // Default to all days
        completedDates = completedDates ?? [],
        streak = streak ?? 0,
        updatedAt = updatedAt ?? DateTime.now();

  Habit copyWith({
    String? id,
    String? name,
    int? iconCodePoint,
    String? iconFontFamily,
    
    DateTime? creationDate,
    HabitType? type,
    HabitCategory? category,
    List<DayOfWeek>? frequency,
    double? targetQuantity,
    String? unit,
    int? durationInMinutes,
    int? durationInSeconds,
    List<DateTime>? completedDates,
    int? streak,
    bool? isArchived,
    DateTime? updatedAt,
    double? currentProgress,
    DateTime? timerStartTime,
    
    // Notification settings
    bool? notificationEnabled,
    TimeOfDay? notificationTime,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      
      creationDate: creationDate ?? this.creationDate,
      type: type ?? this.type,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      targetQuantity: targetQuantity ?? this.targetQuantity,
      unit: unit ?? this.unit,
      durationInMinutes: durationInMinutes ?? this.durationInMinutes,
      durationInSeconds: durationInSeconds ?? this.durationInSeconds,
      completedDates: completedDates ?? this.completedDates,
      streak: streak ?? this.streak,
      isArchived: isArchived ?? this.isArchived,
      updatedAt: updatedAt ?? this.updatedAt,
      currentProgress: currentProgress ?? this.currentProgress,
      timerStartTime: timerStartTime ?? this.timerStartTime,
      
      // Notification settings
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      notificationTime: notificationTime ?? this.notificationTime,
    );
  }

  IconData get icon => AppIcons.fromCodePoint(iconCodePoint);

  /// Gets the duration in seconds, with backward compatibility
  /// Returns durationInSeconds if available, otherwise converts durationInMinutes
  int? get effectiveDurationInSeconds {
    if (durationInSeconds != null) {
      return durationInSeconds;
    }
    if (durationInMinutes != null) {
      return durationInMinutes! * 60;
    }
    return null;
  }

  /// Gets the duration in minutes for display purposes
  /// Returns durationInMinutes if available, otherwise converts durationInSeconds
  int? get effectiveDurationInMinutes {
    if (durationInMinutes != null) {
      return durationInMinutes;
    }
    if (durationInSeconds != null) {
      return (durationInSeconds! / 60).round();
    }
    return null;
  }

  /// Validates that timed goals have a minimum duration of 30 seconds
  bool get isValidTimedGoal {
    if (type != HabitType.timedGoal) return true;
    final duration = effectiveDurationInSeconds;
    return duration != null && duration >= 30; // Minimum 30 seconds
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconCodePoint': icon.codePoint,
        'iconFontFamily': icon.fontFamily,
        
        'creationDate': creationDate.toIso8601String(),
        'type': type.index,
        'category': category.index,
        'frequency': frequency.map((day) => day.index).toList(), // Store enum indices
        
        'targetQuantity': targetQuantity,
        'unit': unit,
        'durationInMinutes': durationInMinutes,
        'durationInSeconds': durationInSeconds,
        'completedDates':
            completedDates.map((date) => date.toIso8601String()).toList(),
        'streak': streak,
        'isArchived': isArchived,
        'updatedAt': updatedAt.toIso8601String(),
        'currentProgress': currentProgress,
        'timerStartTime': timerStartTime?.toIso8601String(),
        
        // Notification settings
        'notificationEnabled': notificationEnabled,
        'notificationHour': notificationTime?.hour,
        'notificationMinute': notificationTime?.minute,
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    // Handle notification time reconstruction
    TimeOfDay? notificationTime;
    if (json.containsKey('notificationHour') && json.containsKey('notificationMinute') &&
        json['notificationHour'] != null && json['notificationMinute'] != null) {
      notificationTime = TimeOfDay(
        hour: json['notificationHour'] as int,
        minute: json['notificationMinute'] as int,
      );
    }
    
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      iconCodePoint: json['iconCodePoint'] as int,
      iconFontFamily: json['iconFontFamily'] as String?,
      
      creationDate: DateTime.parse(json['creationDate'] as String),
      type: json.containsKey('type') ? HabitType.values[json['type'] as int] : HabitType.daily,
      category: json.containsKey('category') ? HabitCategory.values[json['category'] as int] : HabitCategory.other,
      frequency: (json['frequency'] as List<dynamic>?)
          ?.map((index) => DayOfWeek.values[index as int])
          .toList() ?? DayOfWeek.values, // Default to all days
      targetQuantity: json['targetQuantity'] as double?,
      unit: json['unit'] as String?,
      durationInMinutes: json['durationInMinutes'] as int?,
      durationInSeconds: json['durationInSeconds'] as int?,
      completedDates: (json['completedDates'] as List<dynamic>?)
              ?.map((e) => DateTime.parse(e as String))
              .toList() ??
          [],
      streak: json['streak'] as int? ?? 0,
      isArchived: json['isArchived'] as bool? ?? false,
      updatedAt: json.containsKey('updatedAt') ? DateTime.parse(json['updatedAt'] as String) : DateTime.now(),
      currentProgress: (json['currentProgress'] as num?)?.toDouble() ?? 0.0,
      timerStartTime: json.containsKey('timerStartTime') && json['timerStartTime'] != null 
          ? DateTime.parse(json['timerStartTime'] as String) 
          : null,
      
      // Notification settings
      notificationEnabled: json['notificationEnabled'] as bool? ?? false,
      notificationTime: notificationTime,
    );
  }
}