import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/utils/app_icons.dart';

enum AchievementType {
  streak,
  totalHabits,
  perfectWeek,
  consistency,
  dedication,
  perseverance,
}

class Achievement {
  final String id;
  final String title;
  final String description;
  final int iconCodePoint;
  final String? iconFontFamily;
  
  final bool isUnlocked;
  final DateTime? unlockedDate;
  final AchievementType type;
  final int targetValue; // e.g., 10 for 10-day streak, 5 for 5 habits mastered

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconCodePoint,
    this.iconFontFamily,

    this.isUnlocked = false,
    this.unlockedDate,
    required this.type,
    required this.targetValue,
  });

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    int? iconCodePoint,
    String? iconFontFamily,
    
    bool? isUnlocked,
    DateTime? unlockedDate,
    AchievementType? type,
    int? targetValue,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedDate: unlockedDate ?? this.unlockedDate,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
    );
  }

  IconData get icon => AppIcons.fromCodePoint(iconCodePoint);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'iconCodePoint': icon.codePoint,
        'iconFontFamily': icon.fontFamily,
        
        'isUnlocked': isUnlocked,
        'unlockedDate': unlockedDate?.toIso8601String(),
        'type': type.toString().split('.').last,
        'targetValue': targetValue,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        iconCodePoint: json['iconCodePoint'] as int,
        iconFontFamily: json['iconFontFamily'] as String?,
        
        isUnlocked: json['isUnlocked'] as bool,
        unlockedDate: json['unlockedDate'] != null
            ? DateTime.parse(json['unlockedDate'] as String)
            : null,
        type: AchievementType.values.firstWhere(
            (e) => e.toString().split('.').last == json['type'] as String),
        targetValue: json['targetValue'] as int,
      );
}