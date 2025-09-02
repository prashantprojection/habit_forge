import 'package:flutter/material.dart';
enum HabitType { daily, specificDays, numericCounter, timedGoal }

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
  final List<DayOfWeek> frequency; // Changed from List<int>
  
  final double? targetQuantity;
  final String? unit;
  final int? durationInMinutes;
  final String? note;
  final List<DateTime> completedDates;
  final int streak;
  final bool isArchived; // Added from previous phase if not present
  final DateTime updatedAt; // Added from previous phase if not present
  final double currentProgress; // For numeric counter
  final DateTime? timerStartTime; // For timed goal

  Habit({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    this.iconFontFamily,

    required this.creationDate,
    this.type = HabitType.daily,
    List<DayOfWeek>? frequency,

    this.targetQuantity,
    this.unit,
    this.durationInMinutes,
    this.note,
    List<DateTime>? completedDates,
    int? streak,
    this.isArchived = false,
    DateTime? updatedAt,
    this.currentProgress = 0.0,
    this.timerStartTime,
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
    List<DayOfWeek>? frequency,
    double? targetQuantity,
    String? unit,
    int? durationInMinutes,
    String? note,
    List<DateTime>? completedDates,
    int? streak,
    bool? isArchived,
    DateTime? updatedAt,
    double? currentProgress,
    DateTime? timerStartTime,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      
      creationDate: creationDate ?? this.creationDate,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      targetQuantity: targetQuantity ?? this.targetQuantity,
      unit: unit ?? this.unit,
      durationInMinutes: durationInMinutes ?? this.durationInMinutes,
      note: note ?? this.note,
      completedDates: completedDates ?? this.completedDates,
      streak: streak ?? this.streak,
      isArchived: isArchived ?? this.isArchived,
      updatedAt: updatedAt ?? this.updatedAt,
      currentProgress: currentProgress ?? this.currentProgress,
      timerStartTime: timerStartTime ?? this.timerStartTime,
    );
  }

  IconData get icon => IconData(
        iconCodePoint,
        fontFamily: iconFontFamily,
        
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconCodePoint': icon.codePoint,
        'iconFontFamily': icon.fontFamily,
        
        'creationDate': creationDate.toIso8601String(),
        'type': type.index,
        'frequency': frequency.map((day) => day.index).toList(), // Store enum indices
        
        'targetQuantity': targetQuantity,
        'unit': unit,
        'durationInMinutes': durationInMinutes,
        'note': note,
        'completedDates':
            completedDates.map((date) => date.toIso8601String()).toList(),
        'streak': streak,
        'isArchived': isArchived,
        'updatedAt': updatedAt.toIso8601String(),
        'currentProgress': currentProgress,
        'timerStartTime': timerStartTime?.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        iconCodePoint: json['iconCodePoint'] as int,
        iconFontFamily: json['iconFontFamily'] as String?,
        
        creationDate: DateTime.parse(json['creationDate'] as String),
        type: json.containsKey('type') ? HabitType.values[json['type'] as int] : HabitType.daily,
        frequency: (json['frequency'] as List<dynamic>?)
            ?.map((index) => DayOfWeek.values[index as int])
            .toList() ?? DayOfWeek.values, // Default to all days
        targetQuantity: json['targetQuantity'] as double?,
        unit: json['unit'] as String?,
        durationInMinutes: json['durationInMinutes'] as int?,
        note: json['note'] as String?,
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
      );
}