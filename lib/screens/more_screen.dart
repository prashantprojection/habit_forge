import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/providers/theme_provider.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:habit_forge/screens/notification_settings_screen.dart';
import 'package:habit_forge/screens/reminder_settings_screen.dart';
import 'package:habit_forge/screens/help_screen.dart';
import 'package:habit_forge/screens/privacy_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends ConsumerState<MoreScreen> {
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
        _userName = name ?? 'User';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeState = ref.watch(themeNotifierProvider);
    final habitState = ref.watch(habitNotifierProvider);
    final completedToday = habitState.todaysCompletions.length;
    final totalHabits = habitState.habits.length;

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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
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
                const SizedBox(height: 16),

                // Header
                Text(
                  'More',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBrown,
                  ),
                ),
                const SizedBox(height: 24),

                // Profile Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkBrown.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.warmOrange.withValues(alpha: 0.2),
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 30,
                          color: AppColors.darkBrown,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _userName ?? 'User',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.darkBrown,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$completedToday/$totalHabits habits today',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.mediumBrown),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Separator
                Container(
                  height: 1,
                  color: AppColors.mediumBrown.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 32),

                // Settings Grid
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBrown,
                  ),
                ),
                const SizedBox(height: 16),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _SettingCard(
                      icon: Icons.notifications_outlined,
                      label: 'Notifications',
                      color: AppColors.softYellow,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const NotificationSettingsScreen(),
                        ),
                      ),
                    ),
                    _SettingCard(
                      icon: Icons.alarm,
                      label: 'Reminders',
                      color: AppColors.softBlue,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ReminderSettingsScreen(),
                        ),
                      ),
                    ),
                    _SettingCard(
                      icon: Icons.info_outline,
                      label: 'About',
                      color: AppColors.softSage,
                      onTap: () => _showAboutDialog(context),
                    ),
                    _SettingCard(
                      icon: Icons.help_outline,
                      label: 'Help',
                      color: AppColors.pastelPeach,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HelpScreen(),
                        ),
                      ),
                    ),
                    _SettingCard(
                      icon: Icons.privacy_tip_outlined,
                      label: 'Privacy',
                      color: AppColors.warmOrange,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyScreen(),
                        ),
                      ),
                    ),
                    _SettingCard(
                      icon: Icons.star_outline,
                      label: 'Rate App',
                      color: AppColors.deepOrange,
                      onTap: () => _rateApp(context),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Separator
                Container(
                  height: 1,
                  color: AppColors.mediumBrown.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 32),

                // Theme Switcher
                Text(
                  'Theme',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkBrown,
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.mediumBrown.withValues(alpha: 0.2),
                    ),
                  ),
                  child: DropdownButton<ThemeVariant>(
                    value: themeState.variant,
                    isExpanded: true,
                    underline: const SizedBox(),
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.darkBrown,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: ThemeVariant.classic,
                        child: Text('Classic – Warm Pastel'),
                      ),
                      DropdownMenuItem(
                        value: ThemeVariant.aurora,
                        child: Text('Aurora – Vibrant Gradients'),
                      ),
                      DropdownMenuItem(
                        value: ThemeVariant.minimal,
                        child: Text('Minimal – Clean & Simple'),
                      ),
                    ],
                    onChanged: (ThemeVariant? variant) {
                      if (variant != null) {
                        ref
                            .read(themeNotifierProvider.notifier)
                            .setThemeVariant(variant);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softSage.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/app logo.png',
                  width: 80,
                  height: 80,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Habit Forge',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.1.0',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.mediumBrown),
              ),
              const SizedBox(height: 16),
              Text(
                'Build better habits, transform your life',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.darkBrown),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.darkBrown,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(color: AppColors.creamBackground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _rateApp(BuildContext context) async {
    String? url;

    if (!kIsWeb && Platform.isAndroid) {
      // Android Play Store URL
      url =
          'https://play.google.com/store/apps/details?id=com.example.habit_forge';
    } else if (!kIsWeb && Platform.isIOS) {
      // iOS App Store URL
      url = 'https://apps.apple.com/app/id123456789';
    }

    if (url != null) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          _showInfoDialog(
            context,
            'Not Available',
            'App store is not available on this device.',
          );
        }
      }
    } else {
      if (context.mounted) {
        _showInfoDialog(
          context,
          'Not Available',
          'Rating is not available for this platform.',
        );
      }
    }
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: AppColors.cardSurface,
        title: Text(title, style: const TextStyle(color: AppColors.darkBrown)),
        content: Text(
          message,
          style: const TextStyle(color: AppColors.mediumBrown),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.darkBrown),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _SettingCard({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.darkBrown, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.darkBrown,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
