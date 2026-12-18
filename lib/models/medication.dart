import 'package:material_ui/material_ui.dart';

class Medication {
  final String id;
  final String name;
  final String dosage;
  final int colorValue; // Store color as int for JSON serialization

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.colorValue,
  });

  // Helper to get Color object
  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'dosage': dosage, 'colorValue': colorValue};
  }

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      colorValue: json['colorValue'],
    );
  }
}
