import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/utils/app_icons.dart';

class IconPickerDialog extends StatelessWidget {
  final IconData selectedIcon;
  final ValueChanged<IconData> onIconSelected;

  const IconPickerDialog({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Picker icons live in AppIcons so saved habits can map back to them.
    const List<IconData> availableIcons = AppIcons.habitPicker;

    return AlertDialog(
      title: const Text('Select an Icon'),
      content: SingleChildScrollView(
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: availableIcons.map((iconData) {
            final isSelected = iconData == selectedIcon;
            return GestureDetector(
              onTap: () {
                onIconSelected(iconData);
              },
              child: Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).primaryColor.withAlpha((255 * 0.3).round()) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(
                    color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
                    width: 2.0,
                  ),
                ),
                child: Icon(iconData, size: 30, color: isSelected ? Theme.of(context).primaryColor : Colors.black87),
              ),
            );
          }).toList(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
