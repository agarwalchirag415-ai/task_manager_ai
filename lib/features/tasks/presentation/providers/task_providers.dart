import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/entities/task.dart';
import 'task_filter.dart';

final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  return ref.watch(watchTasksUseCaseProvider)();
});

final sortedTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final async = ref.watch(tasksStreamProvider);
  return async.whenData((tasks) {
    final sorted = [...tasks];
    sorted.sort((a, b) {
      if (a.completed != b.completed) return a.completed ? 1 : -1;
      final ap = a.priority.index;
      final bp = b.priority.index;
      if (ap != bp) return bp.compareTo(ap);
      final ad = a.dueDate ?? DateTime(9999);
      final bd = b.dueDate ?? DateTime(9999);
      return ad.compareTo(bd);
    });
    return sorted;
  });
});

final filteredTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final async = ref.watch(sortedTasksProvider);
  final filter = ref.watch(taskFilterProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return async.whenData((tasks) {
    Iterable<Task> result = tasks;
    result = switch (filter) {
      TaskFilter.all => result,
      TaskFilter.active => result.where((t) => !t.completed),
      TaskFilter.completed => result.where((t) => t.completed),
    };
    if (query.isNotEmpty) {
      result = result.where(
        (t) =>
            t.title.toLowerCase().contains(query) ||
            t.description.toLowerCase().contains(query),
      );
    }
    return result.toList();
  });
});

final taskCountsProvider = Provider<({int all, int active, int completed})>((ref) {
  final tasks = ref.watch(tasksStreamProvider).valueOrNull ?? const <Task>[];
  final completed = tasks.where((t) => t.completed).length;
  return (
    all: tasks.length,
    active: tasks.length - completed,
    completed: completed,
  );
});

final taskByIdProvider = FutureProvider.family<Task?, String>((ref, id) async {
  return ref.watch(getTaskByIdUseCaseProvider)(id);
});
