import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';

class HealthStatsRow extends ConsumerWidget {
  const HealthStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitNotifierProvider);
    final habits = habitState.habits;

    // Helper to find habit and get progress
    Map<String, dynamic> getHabitStat(String keyword, HabitCategory category) {
      final habit = habits.firstWhere(
        (h) => h.name.toLowerCase().contains(keyword) || h.category == category,
        orElse: () => Habit(
          id: 'dummy',
          name: '',
          iconCodePoint: 0,
          creationDate: DateTime.now(),
          type: HabitType.daily,
        ),
      );

      if (habit.id == 'dummy') return {'value': '--', 'progress': 0.0};

      String value = '';
      double progress = 0.0;

      if (habit.type == HabitType.numericCounter) {
        value = '${habit.currentProgress.toInt()}${habit.unit ?? ''}';
        progress = habit.targetQuantity != null && habit.targetQuantity! > 0
            ? (habit.currentProgress / habit.targetQuantity!).clamp(0.0, 1.0)
            : 0.0;
      } else if (habit.type == HabitType.timedGoal) {
        final minutes = (habit.currentProgress / 60).round();
        value = '${minutes}m';
        final target = habit.effectiveDurationInSeconds ?? 1;
        progress = (habit.currentProgress / target).clamp(0.0, 1.0);
      } else {
        // Daily/Specific days
        final isCompleted = habitState.todaysCompletions.contains(habit.id);
        value = isCompleted ? 'Done' : 'Pending';
        progress = isCompleted ? 1.0 : 0.0;
      }

      return {'value': value, 'progress': progress};
    }

    final hydration = getHabitStat('water', HabitCategory.health);
    final fitness = getHabitStat('exercise', HabitCategory.fitness);
    final mindfulness = getHabitStat('meditation', HabitCategory.mindfulness);
    final sleep = getHabitStat('sleep', HabitCategory.health);

    // If no relevant habits found, show a message or hide?
    // For now, let's show what we found, or generic placeholders if nothing

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          CircularStat(
            label: 'Hydration',
            value: hydration['value'] == '--' ? '0ml' : hydration['value'],
            progress: hydration['progress'],
            color: AppColors.softBlue,
          ),
          const SizedBox(width: 16),
          CircularStat(
            label: 'Fitness',
            value: fitness['value'] == '--' ? '0m' : fitness['value'],
            progress: fitness['progress'],
            color: AppColors.warmOrange,
          ),
          const SizedBox(width: 16),
          CircularStat(
            label: 'Mind',
            value: mindfulness['value'] == '--' ? '0m' : mindfulness['value'],
            progress: mindfulness['progress'],
            color: AppColors.softSage,
          ),
          const SizedBox(width: 16),
          CircularStat(
            label: 'Sleep',
            value: sleep['value'] == '--' ? '0h' : sleep['value'],
            progress: sleep['progress'],
            color: Colors.indigoAccent,
          ),
        ],
      ),
    );
  }
}

class CircularStat extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const CircularStat({
    super.key,
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.mediumBrown,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 70,
          height: 70,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background Circle
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 6,
                  color: color.withValues(alpha: 0.1),
                  strokeCap: StrokeCap.round,
                ),
              ),
              // Progress Circle
              SizedBox(
                width: 70,
                height: 70,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  color: color,
                  strokeCap: StrokeCap.round,
                ),
              ),
              // Value Text
              Text(
                value,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
