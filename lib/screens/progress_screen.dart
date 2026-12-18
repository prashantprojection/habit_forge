import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:fl_chart/fl_chart.dart';

class ProgressScreen extends ConsumerWidget {
  final Habit habit;
  const ProgressScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Build datasets safely
    Map<DateTime, int> datasets = {};
    try {
      for (var date in habit.completedDates) {
        final normalizedDate = DateTime(date.year, date.month, date.day);
        datasets[normalizedDate] = (datasets[normalizedDate] ?? 0) + 1;
      }
    } catch (e) {
      debugPrint('Error building datasets: $e');
      datasets = {};
    }

    final totalDaysTracked =
        DateTime.now().difference(habit.creationDate).inDays + 1;
    final completedDays = habit.completedDates.length;
    final double completionPercentage = totalDaysTracked > 0
        ? (completedDays / totalDaysTracked) * 100.0
        : 0.0;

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
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildHeatmapCard(context, datasets),
                      const SizedBox(height: 16),
                      _buildStatsOverview(context, completionPercentage),
                      const SizedBox(height: 16),
                      _buildTrendsChart(
                        context,
                        Theme.of(context).textTheme,
                        habit,
                      ),
                      if (habit.type == HabitType.numericCounter &&
                          habit.targetQuantity != null &&
                          habit.unit != null) ...[
                        const SizedBox(height: 16),
                        _buildQuantityProgress(
                          context,
                          Theme.of(context).textTheme,
                          habit,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendsChart(
    BuildContext context,
    TextTheme textTheme,
    Habit habit,
  ) {
    final last30Days = <DateTime>[];
    final now = DateTime.now();
    for (int i = 29; i >= 0; i--) {
      last30Days.add(now.subtract(Duration(days: i)));
    }

    final chartData = last30Days.map((date) {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      final completions = habit.completedDates
          .where((d) => DateTime(d.year, d.month, d.day) == normalizedDate)
          .length;
      return FlSpot(
        last30Days.indexOf(date).toDouble(),
        completions.toDouble(),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.deepOrange.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepOrange.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.show_chart, color: AppColors.deepOrange, size: 20),
              const SizedBox(width: 8),
              Text(
                '30-Day Activity Trend',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData,
                    isCurved: true,
                    color: AppColors.deepOrange,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.deepOrange.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityProgress(
    BuildContext context,
    TextTheme textTheme,
    Habit habit,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.warmOrange.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmOrange.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: AppColors.deepOrange, size: 20),
              const SizedBox(width: 8),
              Text(
                'Quantity Tracking',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuantityCard(
                  context,
                  'Current',
                  '${habit.currentProgress} ${habit.unit}',
                  Icons.trending_up,
                  AppColors.deepOrange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuantityCard(
                  context,
                  'Target',
                  '${habit.targetQuantity} ${habit.unit}',
                  Icons.flag,
                  AppColors.warmOrange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: habit.targetQuantity! > 0
                ? (habit.currentProgress / habit.targetQuantity!).clamp(
                    0.0,
                    1.0,
                  )
                : 0.0,
            backgroundColor: AppColors.warmOrange.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.warmOrange),
          ),
          const SizedBox(height: 8),
          Text(
            '${((habit.currentProgress / habit.targetQuantity!) * 100).clamp(0, 100).toStringAsFixed(1)}% of target achieved',
            style: textTheme.bodySmall?.copyWith(color: AppColors.mediumBrown),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(height: 8),
          Text(
            title,
            style: textTheme.bodySmall?.copyWith(color: AppColors.mediumBrown),
          ),
          Text(
            value,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Simplified methods for the new layout
  Widget _buildHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        boxShadow: [
          BoxShadow(
            color: AppColors.warmOrange.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warmOrange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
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
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBrown,
                  ),
                ),
                Text(
                  'Progress Analytics',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.mediumBrown,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(
    BuildContext context,
    double completionPercentage,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmOrange.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights, color: AppColors.deepOrange, size: 24),
              const SizedBox(width: 8),
              Text(
                'Overview',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  'Current Streak',
                  '${habit.streak} days',
                  Icons.local_fire_department,
                  AppColors.warmOrange,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  context,
                  'Total Days',
                  '${habit.completedDates.length}',
                  Icons.calendar_today,
                  AppColors.softBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: textTheme.bodySmall?.copyWith(color: AppColors.mediumBrown),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildHeatmapCard(BuildContext context, Map<DateTime, int> datasets) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.warmOrange.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.grid_view, color: AppColors.deepOrange, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Activity Heatmap',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkBrown,
                    ),
                  ),
                ],
              ),
              Text(
                '${datasets.length} active days',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.mediumBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkBrown.withValues(alpha: 0.15)
                  : AppColors.cardSurface.withValues(alpha: 0.4),
              child: HeatMapCalendar(
                datasets: datasets,
                colorMode: ColorMode.opacity,
                defaultColor: AppColors.creamBackground,
                textColor: AppColors.darkBrown,
                showColorTip: false,
                colorsets: {1: AppColors.deepOrange},
                size: 36, // Back to original size
                onClick: (date) {
                  // No SnackBar here per requirement
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
