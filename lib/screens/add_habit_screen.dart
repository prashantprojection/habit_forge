import 'package:material_ui/material_ui.dart';

class AddHabitScreen extends StatelessWidget {
  const AddHabitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Habit'),
      ),
      body: const Center(
        child: Text('This is the Add New Habit Screen'),
      ),
    );
  }
}
