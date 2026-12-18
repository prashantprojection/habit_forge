import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:habit_forge/models/habit.dart';

class ReminderSettingsScreen extends ConsumerWidget {
  const ReminderSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitState = ref.watch(habitNotifierProvider);
    final habits = habitState.habits;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.getBackgroundGradient(context),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.darkBrown,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Reminders',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkBrown,
                          ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: habits.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.alarm_off,
                              size: 64,
                              color: AppColors.mediumBrown.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No Habits Yet',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: AppColors.mediumBrown),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create habits to set reminders',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.mediumBrown.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          final habit = habits[index];
                          return _HabitReminderCard(habit: habit, ref: ref);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitReminderCard extends StatelessWidget {
  final Habit habit;
  final WidgetRef ref;

  const _HabitReminderCard({required this.habit, required this.ref});

  Future<void> _setReminderTime(BuildContext context) async {
    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime:
          habit.notificationTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.darkBrown,
              onPrimary: AppColors.creamBackground,
              surface: AppColors.cardSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime != null) {
      // Update habit notification settings
      await ref
          .read(habitNotifierProvider.notifier)
          .updateHabitNotificationSettings(habit.id, true, selectedTime);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reminder set for ${selectedTime.format(context)}'),
            backgroundColor: AppColors.darkBrown,
          ),
        );
      }
    }
  }

  Future<void> _toggleReminder(bool value) async {
    if (value && habit.notificationTime == null) {
      // No time set, do nothing or optionally open time picker
      return;
    }

    // Update habit notification settings
    await ref
        .read(habitNotifierProvider.notifier)
        .updateHabitNotificationSettings(
          habit.id,
          value,
          habit.notificationTime,
        );
  }

  @override
  Widget build(BuildContext context) {
    final hasReminder = habit.notificationTime != null;
    final isEnabled = habit.notificationEnabled;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkBrown.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(habit.icon, color: AppColors.darkBrown, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  habit.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBrown,
                  ),
                ),
              ),
              Switch(
                value: isEnabled && hasReminder,
                onChanged: hasReminder ? _toggleReminder : null,
                activeThumbColor: AppColors.darkBrown,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _setReminderTime(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mediumBrown.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.mediumBrown.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 20,
                          color: AppColors.darkBrown,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          hasReminder
                              ? habit.notificationTime!.format(context)
                              : 'Set time',
                          style: TextStyle(
                            color: AppColors.darkBrown,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
