import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/utils/date_format.dart';
import '../../../ai/presentation/ai_providers.dart';
import '../../../ai/presentation/refine_sheet.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_priority.dart';
import '../providers/task_list_controller.dart';
import '../widgets/subtasks_editor.dart';
import '../widgets/tag_chips.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final String? taskId;

  const TaskFormScreen({super.key, this.taskId});

  bool get isEditing => taskId != null;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();
  TaskPriority _priority = TaskPriority.medium;
  DateTime? _dueDate;
  List<String> _subtasks = const [];
  List<String> _tags = const [];
  Task? _existing;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _loadExisting();
    } else {
      _initialized = true;
    }
  }

  Future<void> _loadExisting() async {
    final task =
        await ref.read(getTaskByIdUseCaseProvider)(widget.taskId!);
    if (!mounted) return;
    if (task == null) {
      setState(() => _initialized = true);
      return;
    }
    _existing = task;
    _titleCtrl.text = task.title;
    _descCtrl.text = task.description;
    _priority = task.priority;
    _dueDate = task.dueDate;
    _subtasks = [...task.subtasks];
    _tags = [...task.tags];
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _generateWithAi() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title first')),
      );
      return;
    }
    final result = await ref.read(aiGenerationControllerProvider.notifier).generate(
          title: title,
          context: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        );
    if (!mounted || result == null) return;
    setState(() {
      if (_descCtrl.text.trim().isEmpty) _descCtrl.text = result.description;
      final existing = _subtasks.map((s) => s.trim().toLowerCase()).toSet();
      _subtasks = [
        ..._subtasks,
        ...result.subtasks
            .where((s) => !existing.contains(s.trim().toLowerCase())),
      ];
    });
    if (result.source == 'mock') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI mock — set OPENAI_API_KEY for real output.'),
        ),
      );
    }
  }

  Future<void> _suggestTags() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    final result = await ref
        .read(tagSuggestionsControllerProvider.notifier)
        .run(title: title, description: _descCtrl.text.trim());
    if (!mounted || result == null) return;
    setState(() {
      final existing = _tags.toSet();
      _tags = [
        ..._tags,
        ...result.tags.where((t) => !existing.contains(t)),
      ];
    });
  }

  Future<void> _openRefine() async {
    if (_existing == null) return;
    final refinement = await RefineSheet.show(context, _existing!);
    if (refinement == null || !refinement.hasChanges) return;
    final updated = await ref
        .read(getTaskByIdUseCaseProvider)(_existing!.id);
    if (!mounted || updated == null) return;
    setState(() {
      _existing = updated;
      _titleCtrl.text = updated.title;
      _descCtrl.text = updated.description;
      _priority = updated.priority;
      _dueDate = updated.dueDate;
      _subtasks = [...updated.subtasks];
      _tags = [...updated.tags];
    });
  }

  void _addTagFromInput() {
    final raw = _tagCtrl.text.trim().toLowerCase();
    if (raw.isEmpty) return;
    if (_tags.contains(raw)) {
      _tagCtrl.clear();
      return;
    }
    setState(() {
      _tags = [..._tags, raw];
      _tagCtrl.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = ref.read(taskListControllerProvider.notifier);
    if (widget.isEditing && _existing != null) {
      final result = await controller.edit(
        _existing!.copyWith(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          priority: _priority,
          dueDate: _dueDate,
          clearDueDate: _dueDate == null,
          subtasks: List<String>.unmodifiable(_subtasks),
          tags: List<String>.unmodifiable(_tags),
        ),
      );
      if (mounted && result != null) Navigator.of(context).pop();
    } else {
      final result = await controller.create(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        priority: _priority,
        dueDate: _dueDate,
        subtasks: _subtasks,
        tags: _tags,
      );
      if (mounted && result != null) Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    if (_existing == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton.tonal(
            style: FilledButton.styleFrom(
              backgroundColor:
                  Theme.of(ctx).colorScheme.errorContainer,
              foregroundColor:
                  Theme.of(ctx).colorScheme.onErrorContainer,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(taskListControllerProvider.notifier).delete(_existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(taskListControllerProvider);
    final aiState = ref.watch(aiGenerationControllerProvider);
    final tagState = ref.watch(tagSuggestionsControllerProvider);
    final loading = controllerState.isLoading;
    final aiLoading = aiState.isLoading;

    ref.listen(aiGenerationControllerProvider, (prev, next) {
      next.whenOrNull(error: (e, _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('AI error: $e')),
        );
      });
    });

    if (!_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? AppStrings.editTask : AppStrings.addTask,
        ),
        actions: [
          if (widget.isEditing)
            IconButton(
              tooltip: 'Refine with AI',
              onPressed: loading ? null : _openRefine,
              icon: const Icon(Icons.auto_awesome_outlined),
            ),
          if (widget.isEditing)
            IconButton(
              tooltip: AppStrings.delete,
              onPressed: loading ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: loading,
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.lg),
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: AppStrings.title,
                    hintText: 'e.g. Prepare for interview',
                  ),
                  textInputAction: TextInputAction.next,
                  autofocus: !widget.isEditing,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title required'
                      : null,
                ),
                const SizedBox(height: AppSizes.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: aiLoading ? null : _generateWithAi,
                    icon: aiLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome, size: 18),
                    label: Text(
                      aiLoading ? 'Generating…' : AppStrings.generateAi,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                TextFormField(
                  controller: _descCtrl,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: AppStrings.description,
                    hintText: 'Details, notes, or context',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: AppSizes.lg),
                Row(
                  children: [
                    Text('Tags', style: theme.textTheme.labelLarge),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: tagState.isLoading ? null : _suggestTags,
                      icon: tagState.isLoading
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Suggest'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tag in _tags)
                      TagChip(
                        tag: tag,
                        onDelete: () => setState(
                            () => _tags = [..._tags]..remove(tag)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSizes.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _tagCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Add a tag',
                          isDense: true,
                        ),
                        onSubmitted: (_) => _addTagFromInput(),
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    IconButton.filledTonal(
                      onPressed: _addTagFromInput,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.lg),
                Text('Subtasks', style: theme.textTheme.labelLarge),
                const SizedBox(height: AppSizes.sm),
                SubtasksEditor(
                  subtasks: _subtasks,
                  onChanged: (list) => setState(() => _subtasks = list),
                ),
                const SizedBox(height: AppSizes.lg),
                Text(
                  AppStrings.priority,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: AppSizes.sm),
                Wrap(
                  spacing: 10,
                  children: TaskPriority.values
                      .map(
                        (p) => ChoiceChip(
                          label: Text(p.label),
                          selected: _priority == p,
                          onSelected: (_) => setState(() => _priority = p),
                          avatar: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: p.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: AppSizes.lg),
                Text(
                  AppStrings.dueDate,
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: AppSizes.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.event_outlined),
                        label: Text(
                          _dueDate == null
                              ? 'Pick a date'
                              : DateFormatUtils.full(_dueDate!),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ),
                    if (_dueDate != null) ...[
                      const SizedBox(width: AppSizes.sm),
                      IconButton(
                        tooltip: 'Clear due date',
                        onPressed: () => setState(() => _dueDate = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSizes.xl),
                Row(
                  children: [
                    if (widget.isEditing)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: AppSizes.sm),
                          child: OutlinedButton(
                            onPressed: loading
                                ? null
                                : () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                            child: const Text(AppStrings.cancel),
                          ),
                        ),
                      ),
                    Expanded(
                      child: FilledButton(
                        onPressed: loading ? null : _save,
                        child: loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text(AppStrings.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
