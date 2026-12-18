import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/widgets/icon_picker_dialog.dart';
import 'package:habit_forge/widgets/duration_input_widget.dart';
import 'package:habit_forge/utils/app_colors.dart';

class AddEditHabitScreen extends ConsumerStatefulWidget {
  final Habit? habit;

  const AddEditHabitScreen({super.key, this.habit});

  @override
  ConsumerState<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends ConsumerState<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late IconData _selectedIcon;
  late TextEditingController _targetQuantityController;
  late TextEditingController _durationController;
  late TextEditingController _customUnitController;

  String? _selectedUnit;
  bool _showCustomUnitField = false;

  HabitType _selectedHabitType = HabitType.daily;
  HabitType _selectedGoalType =
      HabitType.daily; // For goal tracking (none, numeric, timed)
  bool _isSpecificDays = false; // For schedule (daily vs specific days)
  Set<DayOfWeek> _selectedDays = {};
  int _durationInSeconds = 0; // Track duration in seconds for better validation

  final List<String> _commonUnits = [
    'glasses',
    'km',
    'pages',
    'steps',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _selectedIcon = habit?.icon ?? Icons.star;
    _selectedHabitType = habit?.type ?? HabitType.daily;
    _selectedGoalType = habit?.type ?? HabitType.daily;
    _isSpecificDays = habit?.type == HabitType.specificDays;
    _targetQuantityController = TextEditingController(
      text: habit?.targetQuantity?.toString() ?? '',
    );
    _durationController = TextEditingController(
      text: habit?.durationInMinutes?.toString() ?? '',
    );
    _customUnitController = TextEditingController();
    _selectedDays = habit?.frequency.toSet() ?? {};

    // Initialize duration in seconds from existing habit
    if (habit != null) {
      _durationInSeconds = habit.effectiveDurationInSeconds ?? 0;
    }

    if (habit?.unit != null && !_commonUnits.contains(habit?.unit)) {
      _selectedUnit = 'Other';
      _showCustomUnitField = true;
      _customUnitController.text = habit!.unit!;
    } else {
      _selectedUnit = habit?.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetQuantityController.dispose();
    _durationController.dispose();
    _customUnitController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Additional validation for timed goals
      if (_selectedGoalType == HabitType.timedGoal && _durationInSeconds < 30) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.error, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Timed goals must be at least 30 seconds'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        return;
      }

      _formKey.currentState!.save();
      final habitNotifier = ref.read(habitNotifierProvider.notifier);

      String? unit;
      if (_selectedHabitType == HabitType.numericCounter) {
        if (_selectedUnit == 'Other') {
          unit = _customUnitController.text;
        } else {
          unit = _selectedUnit;
        }
      }

      // Determine the final habit type based on schedule and goal
      HabitType finalHabitType;
      if (_isSpecificDays) {
        finalHabitType = HabitType.specificDays;
      } else {
        finalHabitType = _selectedGoalType;
      }

      final newHabit = Habit(
        id: widget.habit?.id ?? DateTime.now().toIso8601String(),
        name: _nameController.text,
        iconCodePoint: _selectedIcon.codePoint,
        iconFontFamily: _selectedIcon.fontFamily,
        creationDate: widget.habit?.creationDate ?? DateTime.now(),
        type: finalHabitType,
        targetQuantity:
            _selectedGoalType == HabitType.numericCounter &&
                _targetQuantityController.text.isNotEmpty
            ? double.tryParse(_targetQuantityController.text)
            : null,
        unit: unit,
        frequency: _isSpecificDays ? _selectedDays.toList() : [],
        durationInMinutes:
            _selectedGoalType == HabitType.timedGoal && _durationInSeconds > 0
            ? (_durationInSeconds / 60)
                  .round() // Convert seconds to minutes for backward compatibility
            : null,
        durationInSeconds:
            _selectedGoalType == HabitType.timedGoal && _durationInSeconds > 0
            ? _durationInSeconds
            : null,
        completedDates: widget.habit?.completedDates ?? [],
        streak: widget.habit?.streak ?? 0,
        isArchived: widget.habit?.isArchived ?? false,
        updatedAt: DateTime.now(),
        currentProgress: widget.habit?.currentProgress ?? 0.0,
        timerStartTime: widget.habit?.timerStartTime,
      );

      if (widget.habit == null) {
        habitNotifier.addHabit(
          newHabit.name,
          _selectedIcon,
          newHabit.type,
          frequency: newHabit.frequency,
          targetQuantity: newHabit.targetQuantity,
          unit: newHabit.unit,
          durationInMinutes: newHabit.durationInMinutes,
          durationInSeconds: newHabit.durationInSeconds,
        );

        Navigator.of(context).pop();

        // Show success message for creation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('"${newHabit.name}" created successfully!'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        habitNotifier.editHabit(
          newHabit.id,
          newHabit.name,
          _selectedIcon,
          newHabit.type,
          newFrequency: newHabit.frequency,
          newTargetQuantity: newHabit.targetQuantity,
          newUnit: newHabit.unit,
          newDurationInMinutes: newHabit.durationInMinutes,
          newDurationInSeconds: newHabit.durationInSeconds,
        );

        Navigator.of(context).pop();

        // Show success message for update
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.update, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('"${newHabit.name}" updated successfully!'),
                ),
              ],
            ),
            backgroundColor: Colors.blue,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _pickIcon() async {
    final IconData? pickedIcon = await showDialog<IconData>(
      context: context,
      builder: (BuildContext context) {
        return IconPickerDialog(
          selectedIcon: _selectedIcon,
          onIconSelected: (icon) {
            Navigator.of(context).pop(icon);
          },
        );
      },
    );

    if (pickedIcon != null) {
      setState(() {
        _selectedIcon = pickedIcon;
      });
    }
  }

  void _deleteHabit() async {
    if (widget.habit == null) return;

    final bool confirmDelete = await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        final habit = widget.habit!;

        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 40),
            constraints: const BoxConstraints(
              maxWidth: 600, // Much wider max width
              minWidth: 320, // Smaller min width for mobile
            ),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(28), // Slightly increased padding
              child: IntrinsicHeight(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header with icon and title in a row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12), // Reduced padding
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.warning_rounded,
                            color: Colors.red,
                            size: 36, // Reduced size
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Delete Habit?',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'This action cannot be undone',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.red.withValues(alpha: 0.8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Content with habit info and warning
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Habit info
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                IconData(
                                  habit.iconCodePoint,
                                  fontFamily: habit.iconFontFamily,
                                ),
                                color: AppColors.getPrimaryColor(context),
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      habit.name,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Created ${_formatDate(habit.creationDate)}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: Colors.grey[600]),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      'Streak: ${habit.streak} days',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Warning message
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.2),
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
                                    color: Colors.red,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Warning',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.red,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'All progress data, streak information, and completion history will be permanently lost.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              side: BorderSide(
                                color: Colors.grey.withValues(alpha: 0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.delete_outline, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Delete',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (confirmDelete == true && widget.habit != null) {
      if (!context.mounted) return;
      ref.read(habitNotifierProvider.notifier).deleteHabit(widget.habit!.id);
      Navigator.of(context).pop();

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.delete_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('"${widget.habit!.name}" deleted successfully'),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'today';
    } else if (difference == 1) {
      return 'yesterday';
    } else if (difference < 7) {
      return '$difference days ago';
    } else if (difference < 30) {
      final weeks = (difference / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    } else if (difference < 365) {
      final months = (difference / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else {
      final years = (difference / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;
    final isEditing = widget.habit != null;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.getBackgroundGradient(context),
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Unified header for both create and edit
            SliverToBoxAdapter(
              child: _buildHeader(theme, isDarkMode, isEditing),
            ),
            // Form Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Combined Basic Info and Goal Card
                      _buildCombinedInfoCard(theme, isDarkMode),
                      const SizedBox(height: 20),
                      // Schedule Section
                      _buildScheduleCard(theme, isDarkMode),
                      const SizedBox(height: 100), // Space for floating button
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // Unified Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _submitForm,
        icon: Icon(isEditing ? Icons.update : Icons.add),
        label: Text(isEditing ? 'Update' : 'Create'),
        backgroundColor: AppColors.darkBrown,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildSpecificDaysSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Days:',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: DayOfWeek.values.map((day) {
            final isSelected = _selectedDays.contains(day);
            return FilterChip(
              label: Text(day.toString().split('.').last.substring(0, 3)),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() {
                  if (selected) {
                    _selectedDays.add(day);
                  } else {
                    _selectedDays.remove(day);
                  }
                });
              },
              selectedColor: Colors.teal,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(color: isSelected ? Colors.white : null),
            );
          }).toList(),
        ),
        if (_selectedDays.isEmpty && _formKey.currentState?.validate() == false)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Please select at least one day',
              style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDarkMode, bool isEditing) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.getSecondaryColor(
                  context,
                ).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: AppColors.darkBrown,
                  size: 20,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing ? 'Edit Habit' : 'Create New Habit',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkBrown,
                    ),
                  ),
                  Text(
                    isEditing
                        ? 'Update your habit details'
                        : 'Build a positive routine',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.mediumBrown,
                    ),
                  ),
                ],
              ),
            ),
            if (isEditing) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: _deleteHabit,
                tooltip: 'Delete Habit',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCombinedInfoCard(ThemeData theme, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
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
              Icon(Icons.person, color: AppColors.deepOrange, size: 20),
              const SizedBox(width: 8),
              Text(
                'Habit Details',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Name field with inline icon picker
          Row(
            children: [
              // Icon picker button
              GestureDetector(
                onTap: _pickIcon,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.warmOrange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warmOrange.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Icon(
                    _selectedIcon,
                    color: AppColors.deepOrange,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Name field
              Expanded(
                child: TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Habit Name',
                    hintText: 'e.g., Morning Meditation',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.getPrimaryColor(context),
                        width: 2,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 16,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a habit name';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Goal Type Dropdown
          DropdownButtonFormField<HabitType>(
            initialValue: _selectedGoalType,
            decoration: InputDecoration(
              labelText: 'Goal Type',
              prefixIcon: Icon(
                Icons.track_changes,
                color: AppColors.getSecondaryColor(context),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.getSecondaryColor(context),
                  width: 2,
                ),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: HabitType.daily,
                child: Text('📝 General Habit'),
              ),
              DropdownMenuItem(
                value: HabitType.numericCounter,
                child: Text('📊 Numeric Counter'),
              ),
              DropdownMenuItem(
                value: HabitType.timedGoal,
                child: Text('⏱️ Timed Goal'),
              ),
            ],
            onChanged: (HabitType? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedGoalType = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          // Goal-specific fields
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _buildGoalFields(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalFields(ThemeData theme) {
    switch (_selectedGoalType) {
      case HabitType.numericCounter:
        return Column(
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _targetQuantityController,
                    decoration: InputDecoration(
                      labelText: 'Target',
                      hintText: '8',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 16,
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter target';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedUnit,
                    decoration: InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 16,
                      ),
                    ),
                    items: _commonUnits.map((String unit) {
                      return DropdownMenuItem<String>(
                        value: unit,
                        child: Text(unit),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedUnit = newValue;
                        _showCustomUnitField = newValue == 'Other';
                      });
                    },
                    validator: (value) => value == null ? 'Select unit' : null,
                  ),
                ),
              ],
            ),
            if (_showCustomUnitField) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _customUnitController,
                decoration: InputDecoration(
                  labelText: 'Custom Unit',
                  hintText: 'e.g., chapters, miles',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (_showCustomUnitField &&
                      (value == null || value.isEmpty)) {
                    return 'Please enter a custom unit';
                  }
                  return null;
                },
              ),
            ],
          ],
        );
      case HabitType.timedGoal:
        return Column(
          children: [
            const SizedBox(height: 16),
            DurationInputWidget(
              initialDurationInSeconds: _durationInSeconds,
              onDurationChanged: (seconds) {
                setState(() {
                  _durationInSeconds = seconds;
                });
              },
              minimumDurationInSeconds: 30, // Enforce 30-second minimum
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildScheduleCard(ThemeData theme, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.softYellow.withValues(alpha: 0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.softYellow.withValues(alpha: 0.2),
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
              Icon(Icons.schedule, color: AppColors.deepOrange, size: 20),
              const SizedBox(width: 8),
              Text(
                'Schedule',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Schedule Toggle Buttons
          Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey.shade800 : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isSpecificDays = false;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: !_isSpecificDays
                            ? AppColors.softYellow
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Every Day',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: !_isSpecificDays
                                ? AppColors.darkBrown
                                : AppColors.mediumBrown,
                            fontWeight: !_isSpecificDays
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isSpecificDays = true;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _isSpecificDays
                            ? AppColors.softYellow
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'Specific Days',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _isSpecificDays
                                ? AppColors.darkBrown
                                : AppColors.mediumBrown,
                            fontWeight: _isSpecificDays
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Schedule Content
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _isSpecificDays
                ? _buildSpecificDaysSelector(theme)
                : Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softYellow.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: AppColors.deepOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'This habit will be tracked every day',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.darkBrown,
                              fontWeight: FontWeight.w500,
                            ),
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
}
