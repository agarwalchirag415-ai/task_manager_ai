import 'package:flutter/material.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_format.dart';
import '../../domain/entities/task.dart';
import 'priority_chip.dart';
import 'tag_chips.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final ValueChanged<bool?> onToggleComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dueInfo = _DueInfo.from(task);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              color: task.completed
                  ? theme.colorScheme.outlineVariant
                  : task.priority.color,
            ),
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.md,
                    AppSizes.md,
                    AppSizes.md,
                    AppSizes.md,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: task.completed,
                            onChanged: onToggleComplete,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: theme.textTheme.titleMedium!.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: task.completed
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.completed
                                    ? theme.colorScheme.onSurfaceVariant
                                    : theme.colorScheme.onSurface,
                              ),
                              child: Text(
                                task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (task.description.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                task.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (task.subtasks.isNotEmpty) ...[
                              const SizedBox(height: AppSizes.sm),
                              _SubtasksPreview(task: task),
                            ],
                            const SizedBox(height: AppSizes.sm),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                PriorityChip(
                                  priority: task.priority,
                                  dense: true,
                                ),
                                if (dueInfo != null)
                                  _DueChip(info: dueInfo),
                                for (final tag in task.tags.take(3))
                                  TagChip(tag: tag, dense: true),
                                if (task.tags.length > 3)
                                  Text(
                                    '+${task.tags.length - 3}',
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubtasksPreview extends StatelessWidget {
  final Task task;
  const _SubtasksPreview({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = task.subtasks.take(3).toList();
    final remaining = task.subtasks.length - visible.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in visible)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (remaining > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 12),
            child: Text(
              '+$remaining more',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _DueInfo {
  final String label;
  final Color color;
  final IconData icon;
  final bool emphasize;

  _DueInfo({
    required this.label,
    required this.color,
    required this.icon,
    required this.emphasize,
  });

  static _DueInfo? from(Task task) {
    final due = task.dueDate;
    if (due == null) return null;
    final theme = _DueInfo._noColor();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(due.year, due.month, due.day);
    final diff = d.difference(today).inDays;

    if (task.completed) {
      return _DueInfo(
        label: DateFormatUtils.relative(due),
        color: theme.neutral,
        icon: Icons.event_available_outlined,
        emphasize: false,
      );
    }
    if (diff < 0) {
      return _DueInfo(
        label: 'Overdue · ${DateFormatUtils.relative(due)}',
        color: AppColors.overdue,
        icon: Icons.error_outline,
        emphasize: true,
      );
    }
    if (diff == 0) {
      return _DueInfo(
        label: 'Today',
        color: AppColors.dueToday,
        icon: Icons.today_outlined,
        emphasize: true,
      );
    }
    if (diff <= 2) {
      return _DueInfo(
        label: DateFormatUtils.relative(due),
        color: AppColors.dueSoon,
        icon: Icons.schedule_outlined,
        emphasize: false,
      );
    }
    return _DueInfo(
      label: DateFormatUtils.relative(due),
      color: theme.neutral,
      icon: Icons.event_outlined,
      emphasize: false,
    );
  }

  factory _DueInfo._noColor() => _DueInfo(
        label: '',
        color: Colors.transparent,
        icon: Icons.event_outlined,
        emphasize: false,
      );

  Color get neutral => const Color(0xFF888A93);
}

class _DueChip extends StatelessWidget {
  final _DueInfo info;
  const _DueChip({required this.info});

  @override
  Widget build(BuildContext context) {
    final emphasize = info.emphasize;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: emphasize
            ? info.color.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icon, size: 13, color: info.color),
          const SizedBox(width: 4),
          Text(
            info.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: info.color,
                  fontWeight:
                      emphasize ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
