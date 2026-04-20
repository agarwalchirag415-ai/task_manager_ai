import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';

class SubtasksEditor extends StatefulWidget {
  final List<String> subtasks;
  final ValueChanged<List<String>> onChanged;

  const SubtasksEditor({
    super.key,
    required this.subtasks,
    required this.onChanged,
  });

  @override
  State<SubtasksEditor> createState() => _SubtasksEditorState();
}

class _SubtasksEditorState extends State<SubtasksEditor> {
  final _newCtrl = TextEditingController();

  @override
  void dispose() {
    _newCtrl.dispose();
    super.dispose();
  }

  void _add() {
    final value = _newCtrl.text.trim();
    if (value.isEmpty) return;
    widget.onChanged([...widget.subtasks, value]);
    _newCtrl.clear();
  }

  void _remove(int index) {
    final next = [...widget.subtasks]..removeAt(index);
    widget.onChanged(next);
  }

  void _edit(int index, String value) {
    final next = [...widget.subtasks];
    next[index] = value;
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.subtasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
            child: Text(
              'No subtasks yet.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          ...List.generate(widget.subtasks.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.sm),
              child: Row(
                children: [
                  Icon(
                    Icons.drag_indicator,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: TextFormField(
                      initialValue: widget.subtasks[i],
                      onChanged: (v) => _edit(i, v),
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove subtask',
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => _remove(i),
                  ),
                ],
              ),
            );
          }),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _newCtrl,
                decoration: const InputDecoration(
                  hintText: 'Add a subtask',
                  isDense: true,
                ),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
            IconButton.filledTonal(
              onPressed: _add,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }
}
