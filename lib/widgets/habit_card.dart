import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/screens/timed_habit_focus_screen.dart';
import 'package:habit_forge/utils/app_colors.dart';

class HabitCard extends ConsumerStatefulWidget {
  final Habit habit;
  final bool isCompleted;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Function(Habit, bool) onLongPress;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.isExpanded,
    required this.onToggle,
    required this.onLongPress,
  });

  @override
  ConsumerState<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends ConsumerState<HabitCard>
    with TickerProviderStateMixin {
  late AnimationController _completionController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<Color?> _colorAnimation;

  bool _wasCompleted = false;

  @override
  void initState() {
    super.initState();
    _wasCompleted = widget.isCompleted;

    _completionController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _completionController, curve: Curves.elasticOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _colorAnimation =
        ColorTween(
          begin: Colors.transparent,
          end: Colors.green.withValues(alpha: 0.3),
        ).animate(
          CurvedAnimation(
            parent: _completionController,
            curve: Curves.easeInOut,
          ),
        );

    // If habit is already completed, start the persistent animations
    if (widget.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _completionController.forward().then((_) {
            if (mounted && widget.isCompleted) {
              _pulseController.repeat(reverse: true);
            }
          });
        }
      });
    }
  }

  @override
  void didUpdateWidget(HabitCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_wasCompleted && widget.isCompleted) {
      // Habit was just completed - trigger celebration animation
      _triggerCompletionAnimation();
    } else if (_wasCompleted && !widget.isCompleted) {
      // Habit was uncompleted - stop animations
      _pulseController.stop();
      _completionController.reverse();
    } else if (widget.isCompleted) {
      // Keep animations running for already completed habits
      if (!_completionController.isCompleted) {
        _completionController.forward();
      }
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    }

    _wasCompleted = widget.isCompleted;
  }

  void _triggerCompletionAnimation() {
    _completionController.forward().then((_) {
      if (mounted && widget.isCompleted) {
        // Keep pulsing for completed habits - no timeout
        _pulseController.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _completionController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _getHabitSubtitle() {
    if (widget.habit.type == HabitType.numericCounter &&
        widget.habit.targetQuantity != null) {
      return '${widget.habit.currentProgress.toStringAsFixed(0)}/${widget.habit.targetQuantity!.toStringAsFixed(0)} ${widget.habit.unit ?? ''}';
    } else if (widget.habit.type == HabitType.timedGoal &&
        widget.habit.durationInMinutes != null) {
      return 'Goal: ${widget.habit.durationInMinutes} minutes';
    }
    return '';
  }

  bool _shouldShowCategoryChip() {
    return widget.habit.category != HabitCategory.other;
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(HabitCategory category) {
    switch (category) {
      case HabitCategory.health:
        return Colors.green;
      case HabitCategory.productivity:
        return Colors.blue;
      case HabitCategory.learning:
        return Colors.orange;
      case HabitCategory.fitness:
        return Colors.red;
      case HabitCategory.mindfulness:
        return Colors.purple;
      case HabitCategory.social:
        return Colors.pink;
      case HabitCategory.other:
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(HabitCategory category) {
    switch (category) {
      case HabitCategory.health:
        return Icons.health_and_safety;
      case HabitCategory.productivity:
        return Icons.work;
      case HabitCategory.learning:
        return Icons.school;
      case HabitCategory.fitness:
        return Icons.fitness_center;
      case HabitCategory.mindfulness:
        return Icons.self_improvement;
      case HabitCategory.social:
        return Icons.people;
      case HabitCategory.other:
      default:
        return Icons.star;
    }
  }

  Widget _buildProgressIndicator(Habit habit) {
    if (habit.type != HabitType.numericCounter ||
        habit.targetQuantity == null) {
      return const SizedBox.shrink();
    }

    final int target = habit.targetQuantity!.toInt();
    final int current = habit.currentProgress.toInt();
    final int blocksToShow = target.clamp(1, 12);
    final double progressRatio = current / target;

    Widget icon;
    Color completedColor;
    Color incompleteColor = Colors.grey.shade300;

    switch (habit.unit?.toLowerCase()) {
      case 'glasses':
        icon = const Icon(Icons.local_drink, size: 16);
        completedColor = Colors.blue.shade400;
        break;
      case 'things':
        icon = const Icon(Icons.favorite, size: 16);
        completedColor = Colors.pink.shade400;
        break;
      case 'pages':
        icon = const Icon(Icons.menu_book, size: 16);
        completedColor = Colors.orange.shade400;
        break;
      case 'minutes':
        icon = const Icon(Icons.timer, size: 16);
        completedColor = Colors.purple.shade400;
        break;
      default:
        icon = const Icon(Icons.check_circle, size: 16);
        completedColor = Colors.teal.shade400;
    }

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(blocksToShow, (index) {
        final bool isCompleted = index < (blocksToShow * progressRatio).ceil();
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isCompleted ? completedColor : incompleteColor,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isCompleted ? completedColor : Colors.grey.shade400,
              width: 1,
            ),
          ),
          child: Center(
            child: IconTheme(
              data: IconThemeData(
                color: isCompleted ? Colors.white : Colors.grey.shade600,
                size: 14,
              ),
              child: icon,
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final categoryColor = _getCategoryColor(widget.habit.category);
    final accentColor = widget.isCompleted ? Colors.green : categoryColor;

    return AnimatedBuilder(
      animation: Listenable.merge([_completionController, _pulseController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value * (_pulseAnimation.value * 0.05 + 0.95),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                if (_colorAnimation.value != Colors.transparent)
                  BoxShadow(
                    color: _colorAnimation.value!,
                    blurRadius: 20,
                    offset: const Offset(0, 0),
                    spreadRadius: 5,
                  ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: widget.onToggle,
        onLongPress: () => widget.onLongPress(widget.habit, widget.isCompleted),
        child: Stack(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                  if (widget.isCompleted)
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header section
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            widget.habit.icon,
                            color: accentColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.habit.name,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                  decoration: widget.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                              Text(
                                _getHabitSubtitle(),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Status indicator
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: widget.isCompleted
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: widget.isCompleted
                                  ? Colors.green.withValues(alpha: 0.3)
                                  : Colors.grey.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.isCompleted
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 12,
                                color: widget.isCompleted
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.isCompleted ? 'Done' : 'Pending',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: widget.isCompleted
                                      ? Colors.green
                                      : Colors.grey,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Notification toggle button
                        IconButton(
                          icon: Icon(
                            widget.habit.notificationEnabled
                                ? Icons.notifications_active
                                : Icons.notifications_off,
                            color: widget.habit.notificationEnabled
                                ? AppColors.getPrimaryColor(context)
                                : Colors.grey.shade400,
                          ),
                          onPressed: () async {
                            final newEnabled =
                                !widget.habit.notificationEnabled;
                            final defaultTime =
                                widget.habit.notificationTime ??
                                const TimeOfDay(hour: 9, minute: 0);

                            if (newEnabled &&
                                widget.habit.notificationTime == null) {
                              final TimeOfDay?
                              pickedTime = await showTimePicker(
                                context: context,
                                initialTime: defaultTime,
                                helpText:
                                    'Set reminder time for ${widget.habit.name}',
                              );

                              if (pickedTime != null) {
                                await ref
                                    .read(habitNotifierProvider.notifier)
                                    .updateHabitNotificationSettings(
                                      widget.habit.id,
                                      true,
                                      pickedTime,
                                    );

                                // No SnackBar here per requirement (only for create/edit/delete)
                              }
                            } else {
                              await ref
                                  .read(habitNotifierProvider.notifier)
                                  .updateHabitNotificationSettings(
                                    widget.habit.id,
                                    newEnabled,
                                    newEnabled
                                        ? (widget.habit.notificationTime ??
                                              defaultTime)
                                        : null,
                                  );

                              // No SnackBar here per requirement (only for create/edit/delete)
                            }
                          },
                          tooltip: widget.habit.notificationEnabled
                              ? 'Disable notifications'
                              : 'Enable notifications',
                        ),
                      ],
                    ),

                    // Info chips section
                    if (widget.habit.streak > 0 ||
                        widget.habit.notificationEnabled ||
                        _shouldShowCategoryChip())
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (_shouldShowCategoryChip())
                              _buildInfoChip(
                                icon: _getCategoryIcon(widget.habit.category),
                                label: widget.habit.category.displayName,
                                color: categoryColor,
                              ),
                            if (widget.habit.notificationEnabled &&
                                widget.habit.notificationTime != null)
                              _buildInfoChip(
                                icon: Icons.notifications_active,
                                label: widget.habit.notificationTime!.format(
                                  context,
                                ),
                                color: Colors.blue,
                              ),
                            if (widget.habit.streak > 0)
                              _buildInfoChip(
                                icon: Icons.local_fire_department,
                                label: '${widget.habit.streak} day streak',
                                color: Colors.orange,
                              ),
                          ],
                        ),
                      ),

                    // Expanded content (only show when expanded)
                    if (widget.isExpanded) ...[
                      // Progress indicator for numeric habits
                      if (widget.habit.type == HabitType.numericCounter &&
                          widget.habit.targetQuantity != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Progress:',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildProgressIndicator(widget.habit),
                            ],
                          ),
                        ),

                      // Control buttons
                      if (widget.habit.type == HabitType.numericCounter ||
                          widget.habit.type == HabitType.timedGoal)
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.habit.type ==
                                  HabitType.numericCounter) ...[
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 4.0),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        if (widget.habit.currentProgress > 0) {
                                          ref
                                              .read(
                                                habitNotifierProvider.notifier,
                                              )
                                              .updateHabitProgress(
                                                widget.habit.id,
                                                -1.0,
                                              );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.grey.withValues(
                                          alpha: 0.1,
                                        ),
                                        foregroundColor:
                                            theme.textTheme.bodyLarge?.color,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          side: BorderSide(
                                            color: Colors.grey.withValues(
                                              alpha: 0.3,
                                            ),
                                            width: 1,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                      child: const Icon(Icons.remove),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(left: 4.0),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        ref
                                            .read(
                                              habitNotifierProvider.notifier,
                                            )
                                            .updateHabitProgress(
                                              widget.habit.id,
                                              1.0,
                                            );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.grey.withValues(
                                          alpha: 0.1,
                                        ),
                                        foregroundColor:
                                            theme.textTheme.bodyLarge?.color,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          side: BorderSide(
                                            color: Colors.grey.withValues(
                                              alpha: 0.3,
                                            ),
                                            width: 1,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                      ),
                                      child: const Icon(Icons.add),
                                    ),
                                  ),
                                ),
                              ],
                              if (widget.habit.type == HabitType.timedGoal)
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              TimedHabitFocusScreen(
                                                habit: widget.habit,
                                              ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey.withValues(
                                        alpha: 0.1,
                                      ),
                                      foregroundColor:
                                          theme.textTheme.bodyLarge?.color,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: Colors.grey.withValues(
                                            alpha: 0.3,
                                          ),
                                          width: 1,
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                    ),
                                    child: const Text('Start Clock'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            // Translucent overlay for completed habits
            if (widget.isCompleted)
              Positioned(
                top: 4,
                left: 0,
                right: 0,
                bottom: 4,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.green.withValues(alpha: 0.1),
                          Colors.green.withValues(alpha: 0.05),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.check_circle,
                        size: 48,
                        color: Colors.green.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
