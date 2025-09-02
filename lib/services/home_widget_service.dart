import 'package:home_widget/home_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/habit.dart';

class HomeWidgetService {
  // This key must match the key used in your native HomeWidgetProvider
  static const String _widgetDataKey = 'habitData';

  Future<void> updateHomeWidget(List<Habit> habits) async {
    // Prepare data for the widget
    // For simplicity, let's just send the name of the first incomplete habit
    // or a message if all are complete/no habits.
    String displayText = 'No habits for today!';
    if (habits.isNotEmpty) {
      final incompleteHabits = habits.where((habit) => !habit.completedDates.contains(DateTime.now())).toList();
      if (incompleteHabits.isNotEmpty) {
        displayText = incompleteHabits.first.name;
      } else {
        displayText = 'All habits completed!';
      }
    }

    await HomeWidget.saveWidgetData<String>(_widgetDataKey, displayText);
    await HomeWidget.updateWidget(name: 'HabitWidgetProvider'); // Replace with your actual widget name
  }
}

final homeWidgetServiceProvider = Provider((ref) => HomeWidgetService());
