import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/achievement_provider.dart';
import 'package:habit_forge/widgets/cartoon_card.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievements = ref.watch(achievementNotifierProvider);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: achievements.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No achievements yet.',
                      style: textTheme.headlineSmall?.copyWith(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Keep tracking your habits to unlock new milestones!',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyLarge?.copyWith(color: Colors.grey[500]),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: achievements.length,
                itemBuilder: (context, index) {
                  final achievement = achievements[index];
                  final isUnlocked = achievement.isUnlocked;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: CartoonCard(
                      child: Row(
                        children: [
                          Icon(
                            achievement.icon,
                            size: 40,
                            color: isUnlocked ? colorScheme.primary : Colors.grey,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  achievement.title,
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isUnlocked
                                        ? colorScheme.onSurface
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  achievement.description,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: isUnlocked
                                        ? colorScheme.onSurface.withOpacity(0.7)
                                        : Colors.grey.shade500,
                                  ),
                                ),
                                if (isUnlocked && achievement.unlockedDate != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      'Unlocked: ${achievement.unlockedDate!.toLocal().toString().split(' ')[0]}',
                                      style: textTheme.bodySmall?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (isUnlocked)
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 24,
                            )
                          else
                            Icon(
                              Icons.lock,
                              color: Colors.grey,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
