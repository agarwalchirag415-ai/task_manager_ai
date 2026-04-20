import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_priority.dart';

class TaskListController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<Task?> create({
    required String title,
    required String description,
    required TaskPriority priority,
    DateTime? dueDate,
    List<String> subtasks = const [],
    List<String> tags = const [],
  }) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(() async {
      final now = DateTime.now();
      final task = Task(
        id: ref.read(uuidProvider).v4(),
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
        completed: false,
        subtasks: List<String>.unmodifiable(subtasks),
        tags: List<String>.unmodifiable(tags),
        createdAt: now,
        updatedAt: now,
      );
      return ref.read(addTaskUseCaseProvider)(task);
    });
    state = result.whenData((_) {});
    return result.value;
  }

  Future<Task?> edit(Task task) async {
    state = const AsyncValue.loading();
    final result =
        await AsyncValue.guard(() => ref.read(updateTaskUseCaseProvider)(task));
    state = result.whenData((_) {});
    return result.value;
  }

  Future<void> delete(String id) async {
    state = const AsyncValue.loading();
    final result =
        await AsyncValue.guard(() => ref.read(deleteTaskUseCaseProvider)(id));
    state = result.whenData((_) {});
  }

  Future<void> toggleComplete(Task task) async {
    final result = await AsyncValue.guard(
      () => ref.read(updateTaskUseCaseProvider)(
        task.copyWith(completed: !task.completed),
      ),
    );
    if (result.hasError) {
      state = AsyncValue.error(result.error!, result.stackTrace!);
    }
  }
}

final taskListControllerProvider =
    AsyncNotifierProvider<TaskListController, void>(TaskListController.new);
