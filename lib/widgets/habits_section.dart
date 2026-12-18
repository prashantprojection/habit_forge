import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';

class HabitsSection extends ConsumerWidget {
  const HabitsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitNotifierProvider);
    final habits = habitState.habits;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            children: [
              Text(
                'Habits',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.mediumBrown),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  'No habits yet. Start building one!',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.mediumBrown,
                  ),
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: habits.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final habit = habits[index];
                return HabitCardItem(habit: habit);
              },
            ),
          ),
      ],
    );
  }
}

class HabitCardItem extends StatelessWidget {
  final Habit habit;

  const HabitCardItem({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    // Determine color based on habit properties or random/hashed
    final color = _getHabitColor(habit);

    return Container(
      width: 120,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(habit.icon, color: AppColors.darkBrown, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            habit.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.darkBrown,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _getHabitColor(Habit habit) {
    // Simple logic to assign colors based on hash or category if available
    // For now, cycling through a few pastel colors based on name length
    final colors = [
      const Color(0xFFFFF9C4), // Light Yellow
      const Color(0xFFFFE0B2), // Light Orange
      const Color(0xFFFFCCBC), // Light Peach
      const Color(0xFFB2DFDB), // Light Teal
      const Color(0xFFE1BEE7), // Light Purple
    ];
    return colors[habit.name.length % colors.length];
  }
}
