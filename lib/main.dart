import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/screens/add_edit_habit_screen.dart';
import 'package:habit_forge/screens/main_screen.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/providers/achievement_provider.dart';
import 'package:habit_forge/providers/theme_provider.dart';
import 'package:quick_actions/quick_actions.dart';

import 'package:habit_forge/screens/onboarding_screen.dart';
import 'package:habit_forge/services/local_storage_service.dart';
import 'package:habit_forge/utils/timezone_utils.dart';
import 'package:habit_forge/utils/app_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeNotifierProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Habit Forge',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeState.mode,
      debugShowCheckedModeBanner: false,
      // Lets packages still on flutter/material.dart (showcaseview, fl_chart,
      // heatmap calendar) read this app's theme and localizations.
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(
        child: child ?? const SizedBox.shrink(),
      ),
      home: const _AppInitializer(),
    );
  }
}

class _AppInitializer extends ConsumerStatefulWidget {
  // Changed to ConsumerStatefulWidget
  const _AppInitializer();

  @override
  ConsumerState<_AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<_AppInitializer> {
  final QuickActions quickActions = QuickActions();
  bool _showOnboarding = true; // Default to true

  @override
  void initState() {
    super.initState();
    _initializeQuickActions();
    _checkOnboardingStatus();
    _checkAndResetDailyProgress();
    // Delay notification service initialization slightly
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        _initializeNotificationService();
      }
    });
  }

  Future<void> _initializeNotificationService() async {
    try {
      final notificationService = ref.read(notificationServiceProvider);
      final initialized = await notificationService.init();
      if (initialized) {
        print('✅ Notification service initialized successfully');
      } else {
        print('❌ Failed to initialize notification service');
      }
    } catch (e) {
      print('❌ Error initializing notification service: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  Future<void> _checkAndResetDailyProgress() async {
    final localStorageService = ref.read(localStorageServiceProvider);
    final habitNotifier = ref.read(habitNotifierProvider.notifier);

    final lastResetDate = await localStorageService.getLastResetDate();
    final shouldReset = TimezoneUtils.shouldResetDaily(lastResetDate);

    if (shouldReset) {
      // Debug logging for troubleshooting
      if (lastResetDate != null) {
        print(
          '🔄 Daily reset triggered: Last reset was ${TimezoneUtils.formatDate(lastResetDate)}, today is ${TimezoneUtils.formatDate(TimezoneUtils.getCurrentDate())}',
        );
      } else {
        print('🔄 First time daily reset (no previous reset date)');
      }

      await habitNotifier.resetDailyProgress();
      await localStorageService.setLastResetDate(
        TimezoneUtils.getCurrentDate(),
      );
    }
  }

  void _initializeQuickActions() {
    quickActions.initialize((String shortcutType) async {
      // Now navigatorKey.currentContext should be available
      if (navigatorKey.currentContext != null) {
        if (shortcutType == 'add_new_habit') {
          navigatorKey.currentState?.pushReplacement(
            MaterialPageRoute(builder: (context) => const AddEditHabitScreen()),
          );
        }
      }
    });

    quickActions.setShortcutItems([
      const ShortcutItem(
        type: 'add_new_habit',
        localizedTitle: 'Add New Habit',
        icon: 'ic_launcher',
      ),
    ]);
  }

  Future<void> _checkOnboardingStatus() async {
    final localStorageService = LocalStorageService();
    final onboardingCompleted = await localStorageService
        .getOnboardingCompleted();

    setState(() {
      _showOnboarding = !onboardingCompleted;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<HabitState>(habitNotifierProvider, (previous, next) {
      ref.read(achievementNotifierProvider.notifier).onHabitStateChanged(next);
    });

    if (_showOnboarding) {
      return const OnboardingScreen();
    } else {
      return const MainScreen();
    }
  }
}
