/// Priority levels for a todo item.
enum Priority { low, medium, high }

/// Represents a single todo item.
class Todo {
  final String id;
  String title;
  String description;
  bool isCompleted;
  final DateTime createdAt;
  Priority priority;

  Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    required this.createdAt,
    this.priority = Priority.medium,
  });

  /// Toggle the completion status and return the new value.
  void toggleCompleted() {
    isCompleted = !isCompleted;
  }
}
