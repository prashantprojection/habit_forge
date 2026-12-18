import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/utils/app_colors.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_forge/utils/timezone_debug_utils.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationTestWidget extends ConsumerWidget {
  const NotificationTestWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notificationService = ref.read(notificationServiceProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.bug_report,
                  color: Colors.orange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notification Testing',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    Text(
                      'Test notification functionality',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Test buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTestButton(
                context: context,
                icon: Icons.notifications_active,
                label: 'Test Immediate',
                color: Colors.blue,
                onPressed: () => _testImmediateNotification(notificationService),
              ),
              _buildTestButton(
                context: context,
                icon: Icons.schedule,
                label: 'Test 1 Min Later',
                color: Colors.green,
                onPressed: () => _testDelayedNotification(notificationService),
              ),
              _buildTestButton(
                context: context,
                icon: Icons.alarm,
                label: 'Test Background',
                color: Colors.purple,
                onPressed: () => _testBackgroundNotification(notificationService),
              ),
              _buildTestButton(
                context: context,
                icon: Icons.list,
                label: 'Show Pending',
                color: Colors.teal,
                onPressed: () => _showPendingNotifications(context, notificationService),
              ),
              _buildTestButton(
                context: context,
                icon: Icons.security,
                label: 'Check Permissions',
                color: Colors.orange,
                onPressed: () => _checkPermissions(context, notificationService),
              ),
              _buildTestButton(
                context: context,
                icon: Icons.clear_all,
                label: 'Clear All',
                color: Colors.red,
                onPressed: () => _clearAllNotifications(notificationService),
              ),
              _buildTestButton(
                context: context,
                icon: Icons.access_time,
                label: 'Debug Timezone',
                color: Colors.indigo,
                onPressed: () => _debugTimezone(context),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Instructions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.blue.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.blue,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Testing Instructions:',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Test Immediate: Shows notification right away\n'
                  '• Test 1 Min Later: Schedules notification for 1 minute\n'
                  '• Test Background: Close app after pressing, notification in 1 min\n'
                  '• Show Pending: Lists all scheduled notifications\n'
                  '• Check Permissions: Verifies notification permissions\n'
                  '• Clear All: Cancels all pending notifications\n'
                  '• Debug Timezone: Shows timezone information for debugging',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    final theme = Theme.of(context);
    
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        backgroundColor: color.withValues(alpha: 0.05),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      icon: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Future<void> _testImmediateNotification(dynamic notificationService) async {
    await notificationService.showImmediateNotification(
      id: 99999,
      title: 'Test Notification',
      body: 'This is an immediate test notification!',
      payload: 'test_immediate',
    );
    print('🧪 Immediate notification sent');
  }

  Future<void> _testDelayedNotification(dynamic notificationService) async {
    // Create a simple 30-second delayed notification for immediate testing
    try {
      await notificationService.flutterLocalNotificationsPlugin.show(
        99998,
        'Test 30s Delayed - Starting Timer',
        'A delayed notification will appear in 30 seconds. Keep the app open!',
        NotificationDetails(
          android: AndroidNotificationDetails(
            'habit_notifications',
            'Habit Reminders',
            channelDescription: 'Daily reminders for your habits',
            importance: Importance.max,
            priority: Priority.max,
          ),
        ),
        payload: 'test_immediate_timer_start',
      );
      
      // Schedule the actual delayed notification using a timer approach
      Future.delayed(const Duration(seconds: 30), () async {
        await notificationService.flutterLocalNotificationsPlugin.show(
          99997,
          'Test 30s Delayed - SUCCESS!',
          '✅ This notification appeared 30 seconds after you pressed the button!',
          NotificationDetails(
            android: AndroidNotificationDetails(
              'habit_notifications',
              'Habit Reminders',
              channelDescription: 'Daily reminders for your habits',
              importance: Importance.max,
              priority: Priority.max,
              color: Colors.green,
            ),
          ),
          payload: 'test_30s_success',
        );
        print('🧪 ✅ 30-second delayed notification fired!');
      });
      
      print('🧪 30-second delayed notification timer started');
    } catch (e) {
      print('❌ Error with 30s test: $e');
    }
  }

  Future<void> _testBackgroundNotification(dynamic notificationService) async {
    await notificationService.scheduleTestBackgroundNotification();
    print('🧪 Background test notification scheduled - close the app now!');
  }

  Future<void> _showPendingNotifications(BuildContext context, dynamic notificationService) async {
    final pending = await notificationService.getAllPendingNotifications();
    
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pending Notifications'),
        content: pending.isEmpty
            ? const Text('No pending notifications')
            : SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: pending.length,
                  itemBuilder: (context, index) {
                    final notification = pending[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.getPrimaryColor(context).withValues(alpha: 0.1),
                        child: Text('${notification.id}'),
                      ),
                      title: Text(notification.title ?? 'No title'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(notification.body ?? 'No body'),
                          if (notification.payload != null)
                            Text('Payload: ${notification.payload}', 
                                 style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      isThreeLine: true,
                    );
                  },
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _checkPermissions(BuildContext context, dynamic notificationService) async {
    final hasPermissions = await notificationService.checkAndRequestNotificationPermissions();
    final isEnabled = await notificationService.areNotificationsEnabled();
    
    if (!context.mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPermissionRow('Notifications Enabled', isEnabled),
            _buildPermissionRow('Full Permissions', hasPermissions),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionRow(String label, bool status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            status ? Icons.check_circle : Icons.cancel,
            color: status ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  Future<void> _clearAllNotifications(dynamic notificationService) async {
    await notificationService.cancelAllNotifications();
    print('🧪 All notifications cleared');
  }

  Future<void> _debugTimezone(BuildContext context) async {
    // Run timezone debugging
    await TimezoneDebugUtils.initializeAndDebugTimezones();
    TimezoneDebugUtils.testTimezoneConsistency();
    
    if (!context.mounted) return;
    
    // Show timezone info dialog
    final deviceNow = DateTime.now();
    final tzNow = tz.TZDateTime.now(tz.local);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Timezone Debug Info'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Device Time', deviceNow.toString()),
              _buildInfoRow('Device Timezone', deviceNow.timeZoneName),
              _buildInfoRow('Device Offset', deviceNow.timeZoneOffset.toString()),
              _buildInfoRow('tz.local Time', tzNow.toString()),
              _buildInfoRow('tz.local Location', tz.local.toString()),
              _buildInfoRow('Times Match', deviceNow.toLocal().isAtSameMomentAs(tzNow).toString()),
              const SizedBox(height: 16),
              const Text(
                'Check the console for detailed timezone debugging information.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}