import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';
import 'package:habit_forge/providers/habit_provider.dart';
import 'package:habit_forge/widgets/icon_picker_dialog.dart';

class AddEditHabitScreen extends ConsumerStatefulWidget {
  final Habit? habitToEdit;

  const AddEditHabitScreen({super.key, this.habitToEdit});

  @override
  ConsumerState<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends ConsumerState<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late IconData _selectedIcon;
  late TextEditingController _targetQuantityController;
  late TextEditingController _durationController;
  late TextEditingController _noteController;
  late TextEditingController _customUnitController;

  String? _selectedUnit;
  bool _showCustomUnitField = false;

  HabitType _selectedHabitType = HabitType.daily;
  Set<DayOfWeek> _selectedDays = {};

  final List<String> _commonUnits = [
    'glasses',
    'km',
    'pages',
    'steps',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.habitToEdit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _selectedIcon = habit?.icon ?? Icons.star;
    _selectedHabitType = habit?.type ?? HabitType.daily;
    _targetQuantityController = TextEditingController(
      text: habit?.targetQuantity?.toString() ?? '',
    );
    _durationController = TextEditingController(
      text: habit?.durationInMinutes?.toString() ?? '',
    );
    _noteController = TextEditingController(text: habit?.note ?? '');
    _customUnitController = TextEditingController();
    _selectedDays = habit?.frequency.toSet() ?? {};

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
    _noteController.dispose();
    _customUnitController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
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

      final newHabit = Habit(
        id: widget.habitToEdit?.id ?? DateTime.now().toIso8601String(),
        name: _nameController.text,
        iconCodePoint: _selectedIcon.codePoint,
        iconFontFamily: _selectedIcon.fontFamily,
        creationDate: widget.habitToEdit?.creationDate ?? DateTime.now(),
        type: _selectedHabitType,
        targetQuantity: _selectedHabitType == HabitType.numericCounter &&
                _targetQuantityController.text.isNotEmpty
            ? double.tryParse(_targetQuantityController.text)
            : null,
        unit: unit,
        frequency: _selectedHabitType == HabitType.specificDays
            ? _selectedDays.toList()
            : [],
        durationInMinutes: _selectedHabitType == HabitType.timedGoal &&
                _durationController.text.isNotEmpty
            ? int.tryParse(_durationController.text)
            : null,
        note: _noteController.text.isNotEmpty ? _noteController.text : null,
        completedDates: widget.habitToEdit?.completedDates ?? [],
        streak: widget.habitToEdit?.streak ?? 0,
        isArchived: widget.habitToEdit?.isArchived ?? false,
        updatedAt: DateTime.now(),
        currentProgress: widget.habitToEdit?.currentProgress ?? 0.0,
        timerStartTime: widget.habitToEdit?.timerStartTime,
      );

      if (widget.habitToEdit == null) {
        habitNotifier.addHabit(
          newHabit.name,
          _selectedIcon,
          newHabit.type,
          frequency: newHabit.frequency,
          targetQuantity: newHabit.targetQuantity,
          unit: newHabit.unit,
          durationInMinutes: newHabit.durationInMinutes,
          note: newHabit.note,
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
          newNote: newHabit.note,
        );
      }
      Navigator.of(context).pop();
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
    final bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text(
            'Are you sure you want to delete this habit? This action cannot be undone.',
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (confirmDelete == true && widget.habitToEdit != null) {
      if (!context.mounted) return;
      ref
          .read(habitNotifierProvider.notifier)
          .deleteHabit(widget.habitToEdit!.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.habitToEdit == null ? 'Create Habit' : 'Edit Habit',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (widget.habitToEdit != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteHabit,
              tooltip: 'Delete Habit',
            ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FilledButton.icon(
              onPressed: _submitForm,
              icon: const Icon(Icons.save_alt_rounded),
              label: const Text('Save'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildCard(
                theme: theme,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Habit Name',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.label_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a habit name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildIconPicker(theme),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                theme: theme,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Goal & Schedule', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<HabitType>(
                      value: _selectedHabitType,
                      decoration: const InputDecoration(
                        labelText: 'Habit Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: HabitType.daily,
                          child: Text('Daily'),
                        ),
                        DropdownMenuItem(
                          value: HabitType.specificDays,
                          child: Text('Specific Days'),
                        ),
                        DropdownMenuItem(
                          value: HabitType.numericCounter,
                          child: Text('Numeric Counter'),
                        ),
                        DropdownMenuItem(
                          value: HabitType.timedGoal,
                          child: Text('Timed Goal'),
                        ),
                      ],
                      onChanged: (HabitType? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedHabitType = newValue;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _buildHabitTypeFields(theme),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildCard(
                theme: theme,
                child: TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note_alt_outlined),
                    hintText: 'Add any notes or thoughts here...',
                  ),
                  maxLines: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconPicker(ThemeData theme) {
    return InkWell(
      onTap: _pickIcon,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.teal.withOpacity(0.1),
              child: Icon(_selectedIcon, color: Colors.teal, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Icon', style: theme.textTheme.titleMedium),
                  Text('Tap to select an icon', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitTypeFields(ThemeData theme) {
    switch (_selectedHabitType) {
      case HabitType.specificDays:
        return _buildSpecificDaysSelector(theme);
      case HabitType.numericCounter:
        return _buildNumericCounterFields();
      case HabitType.timedGoal:
        return _buildTimedGoalFields();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildSpecificDaysSelector(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Days:', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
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
              style: TextStyle(
                color: theme.colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNumericCounterFields() {
    return Column(
      children: [
        TextFormField(
          controller: _targetQuantityController,
          decoration: const InputDecoration(
            labelText: 'Target Quantity',
            border: OutlineInputBorder(),
            helperText: 'e.g., 8 glasses, 10 pages',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a target quantity';
            }
            if (double.tryParse(value) == null || double.parse(value) <= 0) {
              return 'Please enter a valid number';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedUnit,
          decoration: const InputDecoration(
            labelText: 'Unit',
            border: OutlineInputBorder(),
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
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a unit';
            }
            return null;
          },
        ),
        if (_showCustomUnitField) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: _customUnitController,
            decoration: const InputDecoration(
              labelText: 'Custom Unit',
              border: OutlineInputBorder(),
              hintText: 'e.g., chapters, miles',
            ),
            validator: (value) {
              if (_showCustomUnitField && (value == null || value.isEmpty)) {
                return 'Please enter a custom unit';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _buildTimedGoalFields() {
    return TextFormField(
      controller: _durationController,
      decoration: const InputDecoration(
        labelText: 'Duration (minutes)',
        border: OutlineInputBorder(),
        helperText: 'e.g., 30 minutes',
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a duration';
        }
        if (int.tryParse(value) == null || int.parse(value) <= 0) {
          return 'Please enter a valid duration';
        }
        return null;
      },
    );
  }

  Widget _buildCard({required ThemeData theme, required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: child,
      ),
    );
  }
}