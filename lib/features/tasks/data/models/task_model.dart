import 'package:hive/hive.dart';

import '../../domain/entities/task.dart';
import '../../domain/entities/task_priority.dart';

class TaskModel extends HiveObject {
  String id;
  String title;
  String description;
  int priorityIndex;
  DateTime? dueDate;
  bool completed;
  DateTime createdAt;
  DateTime updatedAt;
  List<String> subtasks;
  List<String> tags;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.priorityIndex,
    required this.dueDate,
    required this.completed,
    required this.createdAt,
    required this.updatedAt,
    this.subtasks = const [],
    this.tags = const [],
  });

  factory TaskModel.fromEntity(Task task) => TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        priorityIndex: task.priority.index,
        dueDate: task.dueDate,
        completed: task.completed,
        createdAt: task.createdAt,
        updatedAt: task.updatedAt,
        subtasks: List<String>.from(task.subtasks),
        tags: List<String>.from(task.tags),
      );

  Task toEntity() => Task(
        id: id,
        title: title,
        description: description,
        priority: TaskPriority.fromIndex(priorityIndex),
        dueDate: dueDate,
        completed: completed,
        createdAt: createdAt,
        updatedAt: updatedAt,
        subtasks: List<String>.unmodifiable(subtasks),
        tags: List<String>.unmodifiable(tags),
      );
}

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 1;

  @override
  TaskModel read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      priorityIndex: fields[3] as int,
      dueDate: fields[4] as DateTime?,
      completed: fields[5] as bool,
      createdAt: fields[6] as DateTime,
      updatedAt: fields[7] as DateTime,
      subtasks:
          (fields[8] as List?)?.cast<String>().toList() ?? const <String>[],
      tags: (fields[9] as List?)?.cast<String>().toList() ?? const <String>[],
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.priorityIndex)
      ..writeByte(4)
      ..write(obj.dueDate)
      ..writeByte(5)
      ..write(obj.completed)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt)
      ..writeByte(8)
      ..write(obj.subtasks)
      ..writeByte(9)
      ..write(obj.tags);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter && runtimeType == other.runtimeType;
}
