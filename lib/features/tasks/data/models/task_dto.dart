import '../../domain/entities/task.dart';
import '../../domain/entities/task_priority.dart';

class TaskDto {
  const TaskDto._();

  static TaskPriority _priorityFromString(String? value) {
    switch (value) {
      case 'high':
        return TaskPriority.high;
      case 'low':
        return TaskPriority.low;
      default:
        return TaskPriority.medium;
    }
  }

  static String priorityToString(TaskPriority p) => p.name;

  static List<String> _stringList(dynamic raw) => raw is List
      ? raw.whereType<String>().toList(growable: false)
      : const <String>[];

  static Task fromJson(Map<String, dynamic> json) {
    DateTime parseDate(String? s, {DateTime? fallback}) {
      if (s == null) return fallback ?? DateTime.now();
      return DateTime.parse(s);
    }

    return Task(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priority: _priorityFromString(json['priority'] as String?),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      completed: (json['status'] as String?) == 'completed',
      createdAt: parseDate(json['createdAt'] as String?),
      updatedAt: parseDate(json['updatedAt'] as String?),
      subtasks: _stringList(json['subtasks']),
      tags: _stringList(json['tags']),
    );
  }

  static Map<String, dynamic> toCreateBody(Task t) => {
        'id': t.id,
        'title': t.title,
        'description': t.description,
        'priority': priorityToString(t.priority),
        'dueDate': t.dueDate?.toIso8601String(),
        'status': t.completed ? 'completed' : 'pending',
        'subtasks': t.subtasks,
        'tags': t.tags,
      };

  static Map<String, dynamic> toUpdateBody(Task t) => {
        'title': t.title,
        'description': t.description,
        'priority': priorityToString(t.priority),
        'dueDate': t.dueDate?.toIso8601String(),
        'status': t.completed ? 'completed' : 'pending',
        'subtasks': t.subtasks,
        'tags': t.tags,
      };

  static Map<String, dynamic> toSummary(Task t) => {
        'id': t.id,
        'title': t.title,
        'priority': priorityToString(t.priority),
        'dueDate': t.dueDate?.toIso8601String(),
        'status': t.completed ? 'completed' : 'pending',
      };
}
