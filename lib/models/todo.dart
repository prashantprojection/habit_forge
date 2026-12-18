class Todo {
  final String id;
  final String label;
  final bool isCompleted;

  Todo({required this.id, required this.label, this.isCompleted = false});

  Todo copyWith({String? id, String? label, bool? isCompleted}) {
    return Todo(
      id: id ?? this.id,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'label': label, 'isCompleted': isCompleted};
  }

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'],
      label: json['label'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }
}
