import 'package:flutter/foundation.dart';

import '../../tasks/domain/entities/task_priority.dart';

TaskPriority priorityFromString(String? value) {
  switch (value) {
    case 'high':
      return TaskPriority.high;
    case 'low':
      return TaskPriority.low;
    default:
      return TaskPriority.medium;
  }
}

List<String> _strList(dynamic raw) =>
    raw is List ? raw.whereType<String>().toList(growable: false) : const [];

@immutable
class AiGeneration {
  final String description;
  final List<String> subtasks;
  final String source;

  const AiGeneration({
    required this.description,
    required this.subtasks,
    required this.source,
  });

  factory AiGeneration.fromJson(Map<String, dynamic> json) => AiGeneration(
        description: json['description'] as String? ?? '',
        subtasks: _strList(json['subtasks']),
        source: json['source'] as String? ?? 'unknown',
      );
}

@immutable
class DayPlanItem {
  final String taskId;
  final int position;
  final String rationale;

  const DayPlanItem({
    required this.taskId,
    required this.position,
    required this.rationale,
  });

  factory DayPlanItem.fromJson(Map<String, dynamic> json) => DayPlanItem(
        taskId: json['taskId'] as String,
        position: (json['position'] as num?)?.toInt() ?? 0,
        rationale: json['rationale'] as String? ?? '',
      );
}

@immutable
class DayPlan {
  final String summary;
  final List<DayPlanItem> items;
  final String? focusBlock;
  final String source;

  const DayPlan({
    required this.summary,
    required this.items,
    required this.focusBlock,
    required this.source,
  });

  factory DayPlan.fromJson(Map<String, dynamic> json) => DayPlan(
        summary: json['summary'] as String? ?? '',
        items: (json['items'] as List? ?? [])
            .whereType<Map>()
            .map((e) => DayPlanItem.fromJson(e.cast<String, dynamic>()))
            .toList(),
        focusBlock: json['focusBlock'] as String?,
        source: json['source'] as String? ?? 'unknown',
      );
}

@immutable
class ParsedTask {
  final String title;
  final String description;
  final TaskPriority priority;
  final DateTime? dueDate;
  final List<String> subtasks;
  final List<String> tags;
  final double confidence;
  final String source;

  const ParsedTask({
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.subtasks,
    required this.tags,
    required this.confidence,
    required this.source,
  });

  factory ParsedTask.fromJson(Map<String, dynamic> json) => ParsedTask(
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        priority: priorityFromString(json['priority'] as String?),
        dueDate: json['dueDate'] == null
            ? null
            : DateTime.tryParse(json['dueDate'] as String),
        subtasks: _strList(json['subtasks']),
        tags: _strList(json['tags']),
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
        source: json['source'] as String? ?? 'unknown',
      );
}

@immutable
class TaskRefinement {
  final String explanation;
  final String source;
  final String? title;
  final String? description;
  final TaskPriority? priority;
  final DateTime? dueDate;
  final bool clearDueDate;
  final List<String>? subtasks;
  final List<String>? tags;

  const TaskRefinement({
    required this.explanation,
    required this.source,
    this.title,
    this.description,
    this.priority,
    this.dueDate,
    this.clearDueDate = false,
    this.subtasks,
    this.tags,
  });

  factory TaskRefinement.fromJson(Map<String, dynamic> json) {
    final hasDue = json.containsKey('dueDate');
    final dueRaw = json['dueDate'];
    return TaskRefinement(
      explanation: json['explanation'] as String? ?? '',
      source: json['source'] as String? ?? 'unknown',
      title: json['title'] as String?,
      description: json['description'] as String?,
      priority: json['priority'] == null
          ? null
          : priorityFromString(json['priority'] as String?),
      dueDate: hasDue && dueRaw is String ? DateTime.tryParse(dueRaw) : null,
      clearDueDate: hasDue && dueRaw == null,
      subtasks: json['subtasks'] is List
          ? _strList(json['subtasks'])
          : null,
      tags: json['tags'] is List ? _strList(json['tags']) : null,
    );
  }

  bool get hasChanges =>
      title != null ||
      description != null ||
      priority != null ||
      dueDate != null ||
      clearDueDate ||
      subtasks != null ||
      tags != null;
}

@immutable
class PriorityProposal {
  final String taskId;
  final TaskPriority currentPriority;
  final TaskPriority suggestedPriority;
  final String rationale;

  const PriorityProposal({
    required this.taskId,
    required this.currentPriority,
    required this.suggestedPriority,
    required this.rationale,
  });

  factory PriorityProposal.fromJson(Map<String, dynamic> json) =>
      PriorityProposal(
        taskId: json['taskId'] as String,
        currentPriority:
            priorityFromString(json['currentPriority'] as String?),
        suggestedPriority:
            priorityFromString(json['suggestedPriority'] as String?),
        rationale: json['rationale'] as String? ?? '',
      );
}

@immutable
class PriorityProposals {
  final List<PriorityProposal> proposals;
  final String source;

  const PriorityProposals({required this.proposals, required this.source});

  factory PriorityProposals.fromJson(Map<String, dynamic> json) =>
      PriorityProposals(
        proposals: (json['proposals'] as List? ?? [])
            .whereType<Map>()
            .map((e) => PriorityProposal.fromJson(e.cast<String, dynamic>()))
            .toList(),
        source: json['source'] as String? ?? 'unknown',
      );
}

@immutable
class WeeklyInsights {
  final String summary;
  final List<String> wins;
  final List<String> misses;
  final List<String> suggestions;
  final int total;
  final int completed;
  final int pending;
  final double completionRate;
  final String source;

  const WeeklyInsights({
    required this.summary,
    required this.wins,
    required this.misses,
    required this.suggestions,
    required this.total,
    required this.completed,
    required this.pending,
    required this.completionRate,
    required this.source,
  });

  factory WeeklyInsights.fromJson(Map<String, dynamic> json) {
    final stats = (json['stats'] as Map?)?.cast<String, dynamic>() ?? {};
    return WeeklyInsights(
      summary: json['summary'] as String? ?? '',
      wins: _strList(json['wins']),
      misses: _strList(json['misses']),
      suggestions: _strList(json['suggestions']),
      total: (stats['total'] as num?)?.toInt() ?? 0,
      completed: (stats['completed'] as num?)?.toInt() ?? 0,
      pending: (stats['pending'] as num?)?.toInt() ?? 0,
      completionRate: (stats['completionRate'] as num?)?.toDouble() ?? 0.0,
      source: json['source'] as String? ?? 'unknown',
    );
  }
}

@immutable
class TagSuggestions {
  final List<String> tags;
  final String source;

  const TagSuggestions({required this.tags, required this.source});

  factory TagSuggestions.fromJson(Map<String, dynamic> json) => TagSuggestions(
        tags: _strList(json['tags']),
        source: json['source'] as String? ?? 'unknown',
      );
}
