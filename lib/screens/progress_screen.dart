import 'package:flutter/material.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_forge/widgets/cartoon_card.dart';

class ProgressScreen extends ConsumerWidget {
  final Habit habit;
  const ProgressScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    Map<DateTime, int> datasets = {};
    for (var date in habit.completedDates) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      datasets[normalizedDate] = (datasets[normalizedDate] ?? 0) + 1;
    }

    final totalDaysTracked =
        DateTime.now().difference(habit.creationDate).inDays + 1;
    final completedDays = habit.completedDates.length;
    final completionPercentage =
        totalDaysTracked > 0 ? (completedDays / totalDaysTracked) * 100 : 0;

    final notificationService = ref.watch(notificationServiceProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Progress for ${habit.name}',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Completion Overview',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              CartoonCard(
                child: HeatMapCalendar(
                  datasets: datasets,
                  colorMode: ColorMode.opacity,
                  defaultColor: colorScheme.surfaceVariant,
                  textColor: colorScheme.onSurface,
                  showColorTip: false,
                  colorsets: {1: colorScheme.primary},
                  onClick: (date) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Date: $date')),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Statistics',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              CartoonCard(
                child: Column(
                  children: [
                    _buildStatRow(
                      context,
                      Icons.local_fire_department,
                      'Current Streak:',
                      '${habit.streak} days',
                      Colors.orange.shade700,
                    ),
                    const Divider(),
                    _buildStatRow(
                      context,
                      Icons.check_circle_outline,
                      'Total Completions:',
                      '${habit.completedDates.length}',
                      Colors.green.shade700,
                    ),
                    const Divider(),
                    _buildStatRow(
                      context,
                      Icons.show_chart,
                      'Completion Percentage:',
                      '${completionPercentage.toStringAsFixed(2)}%',
                      Colors.blue.shade700,
                    ),
                  ],
                ),
              ),
              if (habit.type == HabitType.numericCounter &&
                  habit.targetQuantity != null &&
                  habit.unit != null)
                Padding(
                  padding: const EdgeInsets.only(top: 32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quantity Progress',
                        style: textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      CartoonCard(
                        child: Column(
                          children: [
                            _buildStatRow(
                              context,
                              Icons.numbers,
                              'Total Quantity:',
                              '${habit.currentProgress} ${habit.unit}',
                              Colors.purple.shade700,
                            ),
                            const Divider(),
                            _buildStatRow(
                              context,
                              Icons.track_changes,
                              'Target Quantity:',
                              '${habit.targetQuantity} ${habit.unit}',
                              Colors.deepPurple.shade700,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),
              Text(
                'Upcoming Reminders',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<PendingNotificationRequest>>(
                future: notificationService
                    .getPendingNotificationsForHabit(habit.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading reminders: ${snapshot.error}',
                      ),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'No upcoming reminders for this habit.',
                      ),
                    );
                  } else {
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) {
                        final notification = snapshot.data![index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: CartoonCard(
                            child: ListTile(
                              leading: const Icon(Icons.alarm),
                              title: Text(notification.title ?? 'No Title'),
                              subtitle: Text(
                                'Scheduled for: ${notification.payload}',
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: textTheme.titleMedium,
            ),
          ),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
