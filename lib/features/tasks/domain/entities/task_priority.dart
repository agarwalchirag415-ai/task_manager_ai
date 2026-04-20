import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

enum TaskPriority {
  low,
  medium,
  high;

  String get label => switch (this) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  Color get color => switch (this) {
        TaskPriority.low => AppColors.priorityLow,
        TaskPriority.medium => AppColors.priorityMedium,
        TaskPriority.high => AppColors.priorityHigh,
      };

  static TaskPriority fromIndex(int index) =>
      TaskPriority.values[index.clamp(0, TaskPriority.values.length - 1)];
}
