import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/screens/progress_screen.dart';
import 'package:habit_forge/screens/timed_habit_focus_screen.dart';

class HabitCard extends ConsumerWidget {
  final Habit habit;
  final bool isCompleted;
  final bool isExpanded; // New parameter
  final VoidCallback onToggle;
  final Function(Habit, bool) onLongPress;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.isExpanded, // New parameter
    required this.onToggle,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitNotifier = ref.read(habitNotifierProvider.notifier);

    return GestureDetector(
      onTap: onToggle, // onTap directly uses onToggle
      onLongPress: () => onLongPress(habit, isCompleted),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
              color:
                  isCompleted ? Colors.teal.shade200 : Theme.of(context).dividerColor),
        ),
        color: isCompleted ? Colors.teal.withAlpha(26) : Theme.of(context).cardColor,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(
                        habit.icon,
                        size: 32,
                        color: isCompleted ? Colors.teal : Colors.grey.shade600,
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: isCompleted
                                    ? (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black54)
                                    : Theme.of(context).textTheme.bodyLarge?.color,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: isCompleted
                                    ? (Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black54)
                                    : Colors.black45,
                              ),
                            ),
                            if (isExpanded && habit.streak > 0)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '🔥 ${habit.streak} Day Streak!',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.orange.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            if (isExpanded &&
                                habit.type == HabitType.numericCounter &&
                                habit.targetQuantity != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '${habit.currentProgress.toStringAsFixed(0)}/${habit.targetQuantity!.toStringAsFixed(0)} ${habit.unit ?? ''}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.show_chart_rounded,
                            color: Colors.blueGrey.shade300),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => ProgressScreen(habit: habit)),
                        ),
                        tooltip: 'View Progress',
                      ),
                    ],
                  ),
                  if (isExpanded &&
                      (habit.type == HabitType.numericCounter ||
                          habit.type == HabitType.timedGoal))
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (habit.type == HabitType.numericCounter)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 4.0),
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (habit.currentProgress > 0) {
                                      habitNotifier.updateHabitProgress(
                                          habit.id, -1.0);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.grey.withOpacity(0.1),
                                    foregroundColor: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                          color: Colors.grey.withOpacity(0.3),
                                          width: 1),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: const Icon(Icons.remove),
                                ),
                              ),
                            ),
                          if (habit.type == HabitType.numericCounter)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4.0),
                                child: ElevatedButton(
                                  onPressed: () {
                                    habitNotifier.updateHabitProgress(
                                        habit.id, 1.0);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        Colors.grey.withOpacity(0.1),
                                    foregroundColor: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                          color: Colors.grey.withOpacity(0.3),
                                          width: 1),
                                    ),
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: const Icon(Icons.add),
                                ),
                              ),
                            ),
                          if (habit.type == HabitType.timedGoal)
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          TimedHabitFocusScreen(habit: habit),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.grey.withOpacity(0.1),
                                  foregroundColor: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                        color: Colors.grey.withOpacity(0.3),
                                        width: 1),
                                  ),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                ),
                                child: const Text('Start Clock'),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
