import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/achievement_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievements = ref.watch(achievementNotifierProvider);
    final textTheme = Theme.of(context).textTheme;

    // Calculate overall stats
    final unlockedAchievements = achievements.where((a) => a.isUnlocked).length;
    final totalAchievements = achievements.length;
    final progressPercentage = totalAchievements > 0
        ? (unlockedAchievements / totalAchievements * 100).round()
        : 0;

    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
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
              _buildGamifiedHeader(
                context,
                textTheme,
                unlockedAchievements,
                totalAchievements,
                progressPercentage,
              ),
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Achievements section header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Text(
                          'Your Achievements ($unlockedAchievements/$totalAchievements)',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkBrown,
                          ),
                        ),
                      ),
                    ),
                    // Achievements list
                    achievements.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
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
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                            ) {
                              final achievement = achievements[index];
                              final isUnlocked = achievement.isUnlocked;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4.0,
                                  horizontal: 16.0,
                                ),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardSurface,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isDarkMode
                                            ? AppColors.warmOrange.withValues(
                                                alpha: 0.1,
                                              )
                                            : AppColors.warmOrange.withValues(
                                                alpha: 0.05,
                                              ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isUnlocked
                                                ? AppColors.warmOrange
                                                      .withValues(alpha: 0.2)
                                                : AppColors.warmOrange
                                                      .withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: Icon(
                                            achievement.icon,
                                            size: 32,
                                            color: isUnlocked
                                                ? AppColors.deepOrange
                                                : AppColors.mediumBrown
                                                      .withValues(alpha: 0.5),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                achievement.title,
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isUnlocked
                                                          ? AppColors.darkBrown
                                                          : AppColors
                                                                .mediumBrown,
                                                    ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                achievement.description,
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: isUnlocked
                                                          ? AppColors
                                                                .mediumBrown
                                                          : AppColors
                                                                .mediumBrown
                                                                .withValues(
                                                                  alpha: 0.7,
                                                                ),
                                                    ),
                                              ),
                                              if (isUnlocked &&
                                                  achievement.unlockedDate !=
                                                      null)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        top: 8.0,
                                                      ),
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Colors.green
                                                          .withValues(
                                                            alpha: 0.1,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      'Unlocked ${achievement.unlockedDate!.toLocal().toString().split(' ')[0]}',
                                                      style: textTheme.bodySmall
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: isDarkMode
                                                                ? Colors
                                                                      .green
                                                                      .shade400
                                                                : Colors
                                                                      .green
                                                                      .shade700,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: isUnlocked
                                                ? AppColors.softSage.withValues(
                                                    alpha: 0.2,
                                                  )
                                                : AppColors.warmOrange
                                                      .withValues(alpha: 0.05),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Icon(
                                            isUnlocked
                                                ? Icons.check_circle
                                                : Icons.lock_outline,
                                            color: isUnlocked
                                                ? AppColors.softSage
                                                : AppColors.mediumBrown
                                                      .withValues(alpha: 0.3),
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }, childCount: achievements.length),
                          ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGamifiedHeader(
    BuildContext context,
    TextTheme textTheme,
    int unlockedAchievements,
    int totalAchievements,
    int progressPercentage,
  ) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.softYellow.withValues(alpha: 0.2),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        children: [
          // Back button row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.softYellow.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: AppColors.darkBrown,
                    size: 24,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 20),
          // Trophy and title section
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.warmOrange, AppColors.softYellow],
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warmOrange.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emoji_events,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Achievements',
                      style: textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBrown,
                      ),
                    ),
                    Text(
                      'Celebrate your progress milestones',
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.mediumBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Progress ring
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: isDarkMode
                      ? AppColors.warmOrange.withValues(alpha: 0.1)
                      : AppColors.warmOrange.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Progress ring
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progressPercentage / 100,
                        strokeWidth: 8,
                        backgroundColor: AppColors.softYellow.withValues(
                          alpha: 0.3,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.deepOrange,
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$progressPercentage%',
                              style: textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.deepOrange,
                              ),
                            ),
                            Text(
                              'Complete',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.mediumBrown,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                // Progress details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your Progress',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$unlockedAchievements of $totalAchievements unlocked',
                        style: textTheme.bodyLarge?.copyWith(
                          color: AppColors.mediumBrown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        totalAchievements - unlockedAchievements == 0
                            ? 'Amazing! All achievements unlocked! 🎉'
                            : '${totalAchievements - unlockedAchievements} more to unlock',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.mediumBrown,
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
    );
  }
}
