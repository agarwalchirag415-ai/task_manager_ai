import 'package:flutter/material.dart';

class TagChip extends StatelessWidget {
  final String tag;
  final bool dense;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool selected;

  const TagChip({
    super.key,
    required this.tag,
    this.dense = false,
    this.onDelete,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = selected
        ? theme.colorScheme.primary.withValues(alpha: 0.14)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6);
    final fg = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10,
          vertical: dense ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '#$tag',
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w500,
                fontSize: dense ? 11 : 12,
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 4),
              InkWell(
                onTap: onDelete,
                child: Icon(Icons.close, size: dense ? 12 : 14, color: fg),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
