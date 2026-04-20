import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/date_format.dart';
import '../../tasks/presentation/providers/task_list_controller.dart';
import '../../tasks/presentation/widgets/priority_chip.dart';
import 'ai_providers.dart';

class QuickCreateSheet extends ConsumerStatefulWidget {
  const QuickCreateSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: const QuickCreateSheet(),
      ),
    );
  }

  @override
  ConsumerState<QuickCreateSheet> createState() => _QuickCreateSheetState();
}

class _QuickCreateSheetState extends ConsumerState<QuickCreateSheet> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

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

  Future<void> _parse() async {
    await ref.read(parseTaskControllerProvider.notifier).run(_ctrl.text);
  }

  Future<void> _save() async {
    final parsed = ref.read(parseTaskControllerProvider).valueOrNull;
    if (parsed == null) return;
    await ref.read(taskListControllerProvider.notifier).create(
          title: parsed.title,
          description: parsed.description,
          priority: parsed.priority,
          dueDate: parsed.dueDate,
          subtasks: parsed.subtasks,
          tags: parsed.tags,
        );
    ref.read(parseTaskControllerProvider.notifier).clear();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(parseTaskControllerProvider);
    final parsed = state.valueOrNull;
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
                Icon(Icons.auto_awesome,
                    color: theme.colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Quick create with AI',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              'Describe the task naturally — include deadlines, priority, or subtasks.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            TextField(
              controller: _ctrl,
              focusNode: _focus,
              minLines: 2,
              maxLines: 4,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText:
                    'e.g. Prepare for onsite by Friday, high priority. Subtasks: mock interview, revise DS/A notes.',
              ),
              onSubmitted: (_) => _parse(),
            ),
            const SizedBox(height: AppSizes.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: loading ? null : _parse,
                    icon: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(loading ? 'Parsing…' : 'Parse with AI'),
                  ),
                ),
              ],
            ),
            if (state.hasError) ...[
              const SizedBox(height: AppSizes.md),
              Text(
                'Error: ${state.error}',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            if (parsed != null) ...[
              const SizedBox(height: AppSizes.lg),
              const Divider(),
              const SizedBox(height: AppSizes.md),
              Text(
                'Preview',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSizes.sm),
              Text(
                parsed.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (parsed.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  parsed.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.sm),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  PriorityChip(priority: parsed.priority, dense: true),
                  if (parsed.dueDate != null)
                    Chip(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      avatar: const Icon(Icons.event_outlined, size: 14),
                      label: Text(DateFormatUtils.full(parsed.dueDate!)),
                    ),
                  for (final tag in parsed.tags)
                    Chip(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                      label: Text('#$tag'),
                    ),
                ],
              ),
              if (parsed.subtasks.isNotEmpty) ...[
                const SizedBox(height: AppSizes.md),
                Text(
                  'Subtasks',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                ...parsed.subtasks.map(
                  (s) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 7),
                          child: Icon(Icons.circle, size: 4),
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(s)),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref
                            .read(parseTaskControllerProvider.notifier)
                            .clear();
                        _ctrl.clear();
                        _focus.requestFocus();
                      },
                      child: const Text('Try again'),
                    ),
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: const Text('Create'),
                    ),
                  ),
                ],
              ),
              if (parsed.source == 'mock') ...[
                const SizedBox(height: AppSizes.sm),
                Text(
                  'Mock AI response — set OPENAI_API_KEY for real parsing.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
