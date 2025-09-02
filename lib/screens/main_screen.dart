import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/widgets/cartoon_card.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/providers/theme_provider.dart';
import 'package:habit_forge/screens/achievements_screen.dart';
import 'package:habit_forge/screens/add_edit_habit_screen.dart';
import 'package:habit_forge/widgets/habit_card.dart';
import 'package:showcaseview/showcaseview.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  String? _userName;
  String? _expandedHabitId;

  final GlobalKey _progressKey = GlobalKey();
  final GlobalKey _habitCardKey = GlobalKey();
  final GlobalKey _addHabitKey = GlobalKey();
  final GlobalKey _editHabitKey = GlobalKey();
  final GlobalKey _deleteHabitKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _checkAndShowShowcase(BuildContext showcaseContext) async {
    final localStorageService = ref.read(localStorageServiceProvider);
    final showcaseCompleted = await localStorageService.getShowcaseCompleted();
    if (!showcaseCompleted && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ShowCaseWidget.of(showcaseContext).startShowCase([
          _progressKey,
          _habitCardKey,
          _addHabitKey,
          _editHabitKey,
          _deleteHabitKey,
        ]);
        localStorageService.setShowcaseCompleted(true);
      });
    }
  }

  Future<void> _fetchUserName() async {
    final name = await ref.read(localStorageServiceProvider).getUserName();
    if (mounted) {
      setState(() {
        _userName = name;
      });
    }
  }

  String _getFirstName(String? fullName) {
    if (fullName == null || fullName.isEmpty) {
      return 'User';
    }
    return fullName.split(' ')[0];
  }

  void _shareProgress() {
    final habitState = ref.read(habitNotifierProvider);
    final completedCount = habitState.completedCount;
    final totalCount = habitState.totalCount;
    final progressMessage =
        "I've completed $completedCount out of $totalCount habits today in Habit Forge! 💪 #HabitForge";
    SharePlus.instance.share(ShareParams(subject: 'Habit Forge Progress', text: progressMessage));
  }

  Future<void> _setReminder() async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: 'Select Daily Reminder Time',
    );

    if (pickedTime != null && mounted) {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.cancelAllNotifications();
      await notificationService.scheduleDailyNotification(
        id: 0,
        title: 'Habit Forge Reminder',
        body: 'Time to complete your habits for today!',
        notificationTime: pickedTime,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Daily reminder set for ${pickedTime.format(context)}'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _navigateToAddHabit() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditHabitScreen()),
    );
  }

  void _navigateToEditHabit(Habit habit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditHabitScreen(habitToEdit: habit),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      builder: (showcaseContext) {
        _checkAndShowShowcase(showcaseContext);
        return Scaffold(
          floatingActionButton: Showcase(
            key: _addHabitKey,
            description: 'Tap here to add a new habit',
            child: FloatingActionButton(
              onPressed: _navigateToAddHabit,
              backgroundColor: Colors.teal,
              tooltip: 'Add Habit',
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                _buildSliverAppBar(),
                _buildTodaysProgress(),
                _buildHabitList(),
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            ),
          ),
        );
      },
    );
  }

  SliverAppBar _buildSliverAppBar() {
    final String today = DateFormat('EEEE, MMMM d').format(DateTime.now());
    final themeMode = ref.watch(themeNotifierProvider);

    return SliverAppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      expandedHeight: 180.0,
      pinned: true,
      elevation: 0,
      leading: IconButton(
        icon: Icon(
          themeMode == ThemeMode.light ? Icons.dark_mode : Icons.light_mode,
          color: Theme.of(context).iconTheme.color,
        ),
        onPressed: () {
          ref.read(themeNotifierProvider.notifier).toggleTheme();
        },
        tooltip: 'Toggle Theme',
      ),
      actions: [
        IconButton(
          icon: Icon(Icons.alarm, color: Theme.of(context).iconTheme.color),
          onPressed: _setReminder,
          tooltip: 'Set Daily Reminder',
        ),
        IconButton(
          icon: Icon(Icons.share_rounded, color: Theme.of(context).iconTheme.color),
          onPressed: _shareProgress,
          tooltip: 'Share Progress',
        ),
        Showcase(
          key: _progressKey,
          description: 'Tap here to see your progress and achievements',
          child: IconButton(
            icon: Icon(Icons.emoji_events_outlined, color: Theme.of(context).iconTheme.color),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AchievementsScreen()),
            ),
            tooltip: 'View Achievements',
          ),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
        centerTitle: false,
        title: Text(
          'Your Habits',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        background: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 60),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                today.toUpperCase(),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Hello, ${_getFirstName(_userName)}!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildTodaysProgress() {
    final habitState = ref.watch(habitNotifierProvider);
    final completedCount = habitState.completedCount;
    final totalCount = habitState.totalCount;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
        child: CartoonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Today\'s Progress',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: totalCount > 0 ? completedCount / totalCount : 0,
                        minHeight: 12,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade300),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$completedCount/$totalCount',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHabitList() {
    final habitState = ref.watch(habitNotifierProvider);
    final habits = habitState.habits;

    if (habits.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(48.0),
          child: Center(
            child: Text(
              "No habits yet. Tap '+' to add your first one!",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final habit = habits[index];
          final isCompleted = habitState.todaysCompletions.contains(habit.id);
          final isExpanded = _expandedHabitId == habit.id;

          Widget habitCard = HabitCard(
            habit: habit,
            isCompleted: isCompleted,
            isExpanded: isExpanded,
            onToggle: () {
              if (habit.type == HabitType.numericCounter || habit.type == HabitType.timedGoal) {
                setState(() {
                  _expandedHabitId = isExpanded ? null : habit.id;
                });
              } else {
                ref.read(habitNotifierProvider.notifier).toggleHabit(habit.id, isCompleted);
              }
            },
            onLongPress: (habit, isCompleted) => _showHabitOptions(habit, isCompleted),
          );

          // Wrap the first habit card with Showcase for the tutorial
          if (index == 0) {
            habitCard = Showcase(
              key: _habitCardKey,
              description: 'Long press on a habit to see more options',
              child: habitCard,
            );
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
            child: habitCard,
          );
        },
        childCount: habits.length,
      ),
    );
  }

  void _showHabitOptions(Habit habit, bool isCompleted) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.show_chart_rounded),
                title: const Text('View Statistics'),
                onTap: () {
                  Navigator.pop(bc);
                  // Navigator.push(context, MaterialPageRoute(builder: (context) => ProgressScreen(habit: habit)));
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit Habit'),
                onTap: () {
                  Navigator.pop(bc);
                  _navigateToEditHabit(habit);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Habit', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(bc);
                  _showDeleteConfirmation(habit);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(Habit habit) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Habit?'),
          content: const Text('Are you sure you want to delete this habit? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                ref.read(habitNotifierProvider.notifier).deleteHabit(habit.id);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}