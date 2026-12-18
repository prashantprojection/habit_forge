import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/providers/time_theme_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:habit_forge/widgets/dashboard_header.dart';
import 'package:habit_forge/widgets/health_stats_row.dart';
import 'package:habit_forge/widgets/medications_grid.dart';
import 'package:habit_forge/widgets/todos_list.dart';
import 'package:habit_forge/widgets/habits_section.dart';
import 'package:habit_forge/widgets/custom_bottom_nav_bar.dart';
import 'package:habit_forge/screens/add_edit_habit_screen.dart';
import 'package:showcaseview/showcaseview.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  String? _userName;

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    final name = await ref.read(localStorageServiceProvider).getUserName();
    if (mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  void _navigateToAddHabit() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditHabitScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch the selected time theme (watch state to trigger rebuilds)
    ref.watch(timeThemeProvider);
    final timeThemeNotifier = ref.read(timeThemeProvider.notifier);
    final backgroundImage = timeThemeNotifier.getBackgroundImage();

    return ShowCaseWidget(
      builder: (showcaseContext) {
        return Scaffold(
          body: Stack(
            children: [
              // Dynamic Time-Based Background Image (based on user selection)
              Positioned.fill(
                child: Image.asset(
                  backgroundImage,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to gradient if image fails to load
                    return Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: AppColors.getBackgroundGradient(context),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Subtle overlay for content readability
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.3),
                      Colors.white.withValues(alpha: 0.5),
                      Colors.white.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),

              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DashboardHeader(
                              userName: _userName ?? 'User',
                              // profileImageUrl: 'https://i.pravatar.cc/150?img=11', // Placeholder
                            ),
                            const SizedBox(height: 24),
                            const HealthStatsRow(),
                            const SizedBox(height: 32),
                            const MedicationsGrid(),
                            const SizedBox(height: 32),
                            const TodosList(),
                            const SizedBox(height: 32),
                            const HabitsSection(),
                            const SizedBox(height: 100), // Space for bottom nav
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Navigation Bar
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CustomBottomNavBar(),
              ),

              // Floating Action Button (positioned above nav bar)
              Positioned(
                right: 24,
                bottom: 100,
                child: FloatingActionButton(
                  onPressed: _navigateToAddHabit,
                  backgroundColor: AppColors.darkBrown,
                  child: const Icon(
                    Icons.add,
                    color: AppColors.creamBackground,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
