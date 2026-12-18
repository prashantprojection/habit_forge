import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/time_theme_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:habit_forge/utils/time_of_day_helper.dart';
import 'package:intl/intl.dart';

class DashboardHeader extends ConsumerWidget {
  final String userName;
  final String? profileImageUrl;

  const DashboardHeader({
    super.key,
    required this.userName,
    this.profileImageUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final timeString = DateFormat('HH:mm').format(now);
    final dateString = DateFormat('EEEE MMMM d').format(now);

    final selectedTimeTheme = ref.watch(timeThemeProvider);
    final timeThemeNotifier = ref.read(timeThemeProvider.notifier);

    // Get greeting based on selected time theme
    final greeting = timeThemeNotifier.getGreeting(userName: userName);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Time Theme dropdown and Menu icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Time Theme Dropdown
              PopupMenuButton<TimeTheme>(
                initialValue: selectedTimeTheme,
                onSelected: (TimeTheme newTheme) {
                  timeThemeNotifier.setTimeTheme(newTheme);
                },
                child: Row(
                  children: [
                    Text(
                      TimeOfDayHelper.getDisplayName(
                        selectedTimeTheme,
                      ).split(' ')[0],
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, size: 20),
                  ],
                ),
                itemBuilder: (BuildContext context) =>
                    TimeTheme.values.map((timeTheme) {
                      return PopupMenuItem<TimeTheme>(
                        value: timeTheme,
                        child: Text(TimeOfDayHelper.getDisplayName(timeTheme)),
                      );
                    }).toList(),
              ),
              const Icon(Icons.grid_view, size: 24),
            ],
          ),
          const SizedBox(height: 24),

          // Greeting Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        height: 1.1,
                        color: AppColors.darkBrown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "It's $timeString, $dateString",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mediumBrown,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                  image: profileImageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(profileImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: profileImageUrl == null
                    ? const Icon(Icons.person, color: Colors.grey)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
