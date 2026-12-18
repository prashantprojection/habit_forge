import 'package:material_ui/material_ui.dart';

/// Every icon a habit or achievement can store.
///
/// Saved data keeps only the icon's codePoint. Building `IconData(codePoint)`
/// at runtime stops release builds from tree-shaking the icon font, so stored
/// codePoints are turned back into these const icons instead.
/// Add an icon here before offering it anywhere a habit or achievement saves it.
abstract final class AppIcons {
  static const IconData fallback = Icons.star;

  /// Icons offered in the habit icon picker.
  static const List<IconData> habitPicker = [
    Icons.star,
    Icons.favorite,
    Icons.local_fire_department,
    Icons.book,
    Icons.fitness_center,
    Icons.self_improvement,
    Icons.local_drink,
    Icons.event_note,
    Icons.run_circle,
    Icons.work,
    Icons.school,
    Icons.shopping_bag,
    Icons.music_note,
    Icons.camera_alt,
    Icons.brush,
    Icons.code,
    Icons.lightbulb,
    Icons.directions_run,
    Icons.directions_bike,
    Icons.directions_walk,
    Icons.fastfood,
    Icons.local_cafe,
    Icons.local_dining,
    Icons.local_grocery_store,
    Icons.local_hospital,
    Icons.local_pharmacy,
    Icons.local_gas_station,
    Icons.local_laundry_service,
    Icons.local_car_wash,
    Icons.local_shipping,
    Icons.local_taxi,
    Icons.local_florist,
    Icons.local_bar,
    Icons.local_pizza,
    Icons.local_movies,
    Icons.local_play,
    Icons.local_attraction,
    Icons.local_airport,
    Icons.local_atm,
    Icons.local_convenience_store,
    Icons.local_post_office,
    Icons.local_printshop,
  ];

  static const List<IconData> _stored = [
    ...habitPicker,
    // Default habits (habit_provider).
    Icons.calendar_today_rounded,
    Icons.local_drink_rounded,
    Icons.book_rounded,
    Icons.fitness_center_rounded,
    Icons.self_improvement_rounded,
    Icons.cleaning_services_rounded,
    // Achievements (achievement_provider), including ones saved by older versions.
    Icons.star_border,
    Icons.looks_3,
    Icons.emoji_events,
    Icons.library_books,
    Icons.calendar_today,
    Icons.timeline,
    Icons.refresh,
    Icons.shield,
    Icons.military_tech,
  ];

  static final Map<int, IconData> _byCodePoint = {
    for (final icon in _stored) icon.codePoint: icon,
  };

  /// The const icon for a stored [codePoint], or [fallback] if it is unknown.
  static IconData fromCodePoint(int codePoint) =>
      _byCodePoint[codePoint] ?? fallback;
}
