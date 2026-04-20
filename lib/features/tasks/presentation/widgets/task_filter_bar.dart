import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../providers/task_filter.dart';
import '../providers/task_providers.dart';

class TaskFilterBar extends ConsumerWidget {
  const TaskFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(taskFilterProvider);
    final counts = ref.watch(taskCountsProvider);

    int countFor(TaskFilter f) => switch (f) {
          TaskFilter.all => counts.all,
          TaskFilter.active => counts.active,
          TaskFilter.completed => counts.completed,
        };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.sm,
        AppSizes.lg,
        AppSizes.sm,
      ),
      child: SegmentedButton<TaskFilter>(
        segments: TaskFilter.values
            .map(
              (f) => ButtonSegment<TaskFilter>(
                value: f,
                label: Text('${f.label} (${countFor(f)})'),
              ),
            )
            .toList(),
        selected: {current},
        onSelectionChanged: (s) =>
            ref.read(taskFilterProvider.notifier).set(s.first),
        showSelectedIcon: false,
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}

class TaskSearchField extends ConsumerStatefulWidget {
  const TaskSearchField({super.key});

  @override
  ConsumerState<TaskSearchField> createState() => _TaskSearchFieldState();
}

class _TaskSearchFieldState extends ConsumerState<TaskSearchField> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.sm,
        AppSizes.lg,
        0,
      ),
      child: TextField(
        controller: _ctrl,
        onChanged: (v) =>
            ref.read(searchQueryProvider.notifier).update(v),
        decoration: InputDecoration(
          hintText: 'Search tasks',
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: _ctrl.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    _ctrl.clear();
                    ref.read(searchQueryProvider.notifier).clear();
                    setState(() {});
                  },
                ),
          isDense: true,
        ),
      ),
    );
  }
}
