import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TaskFilter {
  all,
  active,
  completed;

  String get label => switch (this) {
        TaskFilter.all => 'All',
        TaskFilter.active => 'Active',
        TaskFilter.completed => 'Done',
      };
}

class TaskFilterController extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => TaskFilter.all;

  void set(TaskFilter filter) => state = filter;
}

final taskFilterProvider =
    NotifierProvider<TaskFilterController, TaskFilter>(TaskFilterController.new);

class SearchQueryController extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
  void clear() => state = '';
}

final searchQueryProvider =
    NotifierProvider<SearchQueryController, String>(SearchQueryController.new);
