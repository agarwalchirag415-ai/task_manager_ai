import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../tasks/domain/entities/task.dart';
import '../../tasks/presentation/providers/task_list_controller.dart';
import '../../tasks/presentation/providers/task_providers.dart';
import '../../tasks/presentation/widgets/priority_chip.dart';
import 'ai_providers.dart';

class PrioritizeScreen extends ConsumerStatefulWidget {
  const PrioritizeScreen({super.key});

  @override
  ConsumerState<PrioritizeScreen> createState() => _PrioritizeScreenState();
}

class _PrioritizeScreenState extends ConsumerState<PrioritizeScreen> {
  final Set<String> _accepted = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final tasks = ref.read(tasksStreamProvider).valueOrNull ?? const [];
    await ref.read(prioritizeControllerProvider.notifier).run(tasks);
    _accepted.clear();
    if (mounted) setState(() {});
  }

  Future<void> _applyAll() async {
    final data = ref.read(prioritizeControllerProvider).valueOrNull;
    final tasks = ref.read(tasksStreamProvider).valueOrNull ?? const <Task>[];
    final byId = {for (final t in tasks) t.id: t};
    if (data == null) return;
    final controller = ref.read(taskListControllerProvider.notifier);
    for (final p in data.proposals) {
      if (!_accepted.contains(p.taskId)) continue;
      final task = byId[p.taskId];
      if (task == null) continue;
      await controller.edit(task.copyWith(priority: p.suggestedPriority));
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(prioritizeControllerProvider);
    final proposals = state.valueOrNull;
    final tasks = ref.watch(tasksStreamProvider).valueOrNull ?? const <Task>[];
    final byId = {for (final t in tasks) t.id: t};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto-prioritize'),
        actions: [
          IconButton(
            tooltip: 'Regenerate',
            onPressed: state.isLoading ? null : _run,
            icon: state.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: state.isLoading && proposals == null
            ? const Center(child: CircularProgressIndicator())
            : state.hasError
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.xl),
                      child: Text('Error: ${state.error}'),
                    ),
                  )
                : proposals == null || proposals.proposals.isEmpty
                    ? _Empty(onRetry: _run)
                    : ListView(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        children: [
                          Text(
                            'AI suggests re-prioritizing '
                            '${proposals.proposals.length} task${proposals.proposals.length == 1 ? '' : 's'}.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSizes.md),
                          ...proposals.proposals.map((p) {
                            final task = byId[p.taskId];
                            if (task == null) return const SizedBox.shrink();
                            final selected = _accepted.contains(p.taskId);
                            return Card(
                              margin: const EdgeInsets.only(
                                  bottom: AppSizes.md),
                              child: InkWell(
                                onTap: () => setState(() {
                                  if (selected) {
                                    _accepted.remove(p.taskId);
                                  } else {
                                    _accepted.add(p.taskId);
                                  }
                                }),
                                borderRadius: BorderRadius.circular(18),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSizes.md),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Checkbox(
                                        value: selected,
                                        onChanged: (_) => setState(() {
                                          if (selected) {
                                            _accepted.remove(p.taskId);
                                          } else {
                                            _accepted.add(p.taskId);
                                          }
                                        }),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              task.title,
                                              style: theme
                                                  .textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                PriorityChip(
                                                  priority: p.currentPriority,
                                                  dense: true,
                                                ),
                                                const SizedBox(width: 8),
                                                const Icon(
                                                    Icons.arrow_forward, size: 16),
                                                const SizedBox(width: 8),
                                                PriorityChip(
                                                  priority: p.suggestedPriority,
                                                  dense: true,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              p.rationale,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (proposals.source == 'mock')
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSizes.sm),
                              child: Text(
                                'Mock response — set OPENAI_API_KEY for AI-driven prioritization.',
                                style:
                                    theme.textTheme.labelSmall?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
      ),
      bottomNavigationBar: proposals == null || proposals.proposals.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          _accepted
                            ..clear()
                            ..addAll(
                              proposals.proposals.map((e) => e.taskId),
                            );
                        }),
                        child: const Text('Select all'),
                      ),
                    ),
                    const SizedBox(width: AppSizes.md),
                    Expanded(
                      child: FilledButton(
                        onPressed: _accepted.isEmpty ? null : _applyAll,
                        child: Text(
                          _accepted.isEmpty
                              ? 'Apply'
                              : 'Apply (${_accepted.length})',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onRetry;
  const _Empty({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline,
                size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: AppSizes.md),
            Text(
              'Priorities look good',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'AI had no suggestions right now.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
