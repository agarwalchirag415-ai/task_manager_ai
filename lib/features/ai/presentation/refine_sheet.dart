import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../tasks/domain/entities/task.dart';
import '../../tasks/presentation/providers/task_list_controller.dart';
import '../domain/ai_models.dart';
import 'ai_providers.dart';

class RefineSheet extends ConsumerStatefulWidget {
  final Task task;
  const RefineSheet({super.key, required this.task});

  static Future<TaskRefinement?> show(BuildContext context, Task task) {
    return showModalBottomSheet<TaskRefinement>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: RefineSheet(task: task),
      ),
    );
  }

  @override
  ConsumerState<RefineSheet> createState() => _RefineSheetState();
}

class _RefineSheetState extends ConsumerState<RefineSheet> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  static const _presets = [
    'Break down the biggest subtask into smaller steps',
    'Make the description more specific',
    'Add a QA / review subtask',
    'Shorten and tighten the wording',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _refine() async {
    final instruction = _ctrl.text.trim();
    if (instruction.isEmpty) return;
    await ref.read(refineControllerProvider.notifier).run(
          task: widget.task,
          instruction: instruction,
        );
  }

  Future<void> _apply() async {
    final refinement = ref.read(refineControllerProvider).valueOrNull;
    if (refinement == null || !refinement.hasChanges) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    final updated = widget.task.copyWith(
      title: refinement.title,
      description: refinement.description,
      priority: refinement.priority,
      dueDate: refinement.dueDate,
      clearDueDate: refinement.clearDueDate,
      subtasks: refinement.subtasks,
      tags: refinement.tags,
    );
    await ref.read(taskListControllerProvider.notifier).edit(updated);
    ref.read(refineControllerProvider.notifier).clear();
    if (mounted) Navigator.of(context).pop(refinement);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(refineControllerProvider);
    final refinement = state.valueOrNull;
    final loading = state.isLoading;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.xl,
          0,
          AppSizes.xl,
          AppSizes.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune, color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Refine with AI',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              widget.task.title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presets
                  .map(
                    (p) => ActionChip(
                      label: Text(p, style: theme.textTheme.labelMedium),
                      onPressed: () {
                        _ctrl.text = p;
                        _focus.unfocus();
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: AppSizes.md),
            TextField(
              controller: _ctrl,
              focusNode: _focus,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Tell the AI what to change…',
              ),
              onSubmitted: (_) => _refine(),
            ),
            const SizedBox(height: AppSizes.md),
            FilledButton.icon(
              onPressed: loading ? null : _refine,
              icon: loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(loading ? 'Thinking…' : 'Refine'),
            ),
            if (state.hasError) ...[
              const SizedBox(height: AppSizes.md),
              Text('Error: ${state.error}',
                  style: TextStyle(color: theme.colorScheme.error)),
            ],
            if (refinement != null && refinement.hasChanges) ...[
              const SizedBox(height: AppSizes.lg),
              const Divider(),
              const SizedBox(height: AppSizes.md),
              Text(
                'Proposed changes',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              _DiffBlock(task: widget.task, refinement: refinement),
              if (refinement.explanation.isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                Text(
                  refinement.explanation,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(refineControllerProvider.notifier).clear();
                      },
                      child: const Text('Discard'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _apply,
                      child: const Text('Apply'),
                    ),
                  ),
                ],
              ),
            ] else if (refinement != null) ...[
              const SizedBox(height: AppSizes.md),
              Text(
                'AI returned no changes for this instruction.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiffBlock extends StatelessWidget {
  final Task task;
  final TaskRefinement refinement;
  const _DiffBlock({required this.task, required this.refinement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 90,
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (refinement.title != null) row('Title', refinement.title!),
        if (refinement.description != null)
          row('Description', refinement.description!),
        if (refinement.priority != null)
          row('Priority', refinement.priority!.label),
        if (refinement.dueDate != null)
          row('Due date', refinement.dueDate!.toLocal().toString().split(' ')[0]),
        if (refinement.clearDueDate) row('Due date', '— cleared'),
        if (refinement.subtasks != null)
          row('Subtasks', refinement.subtasks!.join('\n• ').isEmpty
              ? '(cleared)'
              : '• ${refinement.subtasks!.join('\n• ')}'),
        if (refinement.tags != null)
          row('Tags', refinement.tags!.isEmpty ? '(cleared)' : refinement.tags!.map((t) => '#$t').join(' ')),
      ],
    );
  }
}
