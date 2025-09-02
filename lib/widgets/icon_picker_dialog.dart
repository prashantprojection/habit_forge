
import 'package:flutter/material.dart';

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
    // A selection of common icons. You can expand this list.
    final List<IconData> availableIcons = [
      Icons.star, Icons.favorite, Icons.local_fire_department,
      Icons.book, Icons.fitness_center, Icons.self_improvement,
      Icons.local_drink, Icons.event_note, Icons.run_circle,
      Icons.work, Icons.school, Icons.shopping_bag,
      Icons.music_note, Icons.camera_alt, Icons.brush,
      Icons.code, Icons.lightbulb, Icons.directions_run,
      Icons.directions_bike, Icons.directions_walk, Icons.fastfood,
      Icons.local_cafe, Icons.local_dining, Icons.local_grocery_store,
      Icons.local_hospital, Icons.local_pharmacy, Icons.local_gas_station,
      Icons.local_laundry_service, Icons.local_car_wash, Icons.local_shipping,
      Icons.local_taxi, Icons.local_florist, Icons.local_bar,
      Icons.local_pizza, Icons.local_movies, Icons.local_play,
      Icons.local_attraction, Icons.local_airport, Icons.local_atm,
      Icons.local_convenience_store, Icons.local_post_office, Icons.local_printshop,
      Icons.local_shipping, Icons.local_taxi, Icons.local_florist,
      Icons.local_bar, Icons.local_pizza, Icons.local_movies,
      Icons.local_play, Icons.local_attraction, Icons.local_airport,
      Icons.local_atm, Icons.local_convenience_store, Icons.local_post_office,
      Icons.local_printshop, Icons.local_shipping, Icons.local_taxi,
      Icons.local_florist, Icons.local_bar, Icons.local_pizza,
      Icons.local_movies, Icons.local_play, Icons.local_attraction,
      Icons.local_airport, Icons.local_atm, Icons.local_convenience_store,
      Icons.local_post_office, Icons.local_printshop, Icons.local_shipping,
      Icons.local_taxi, Icons.local_florist, Icons.local_bar,
      Icons.local_pizza, Icons.local_movies, Icons.local_play,
      Icons.local_attraction, Icons.local_airport, Icons.local_atm,
      Icons.local_convenience_store, Icons.local_post_office, Icons.local_printshop,
    ];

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
