import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../tasks/data/models/task_dto.dart';
import '../../tasks/domain/entities/task.dart';
import '../domain/ai_models.dart';

abstract class AiRemoteDataSource {
  Future<AiGeneration> generate({required String title, String? context});
  Future<DayPlan> planDay(List<Task> tasks);
  Future<ParsedTask> parseTask(String input);
  Future<TaskRefinement> refine({required Task task, required String instruction});
  Future<PriorityProposals> prioritize(List<Task> tasks);
  Future<WeeklyInsights> insights(List<Task> tasks);
  Future<TagSuggestions> suggestTags({required String title, String? description});
}

class DioAiRemoteDataSource implements AiRemoteDataSource {
  final Dio _dio;

  DioAiRemoteDataSource(this._dio);

  Map<String, dynamic> _data(Response res) =>
      (res.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;

  Future<T> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
  ) async {
    try {
      final res = await _dio.post(path, data: body);
      return parse(_data(res));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  List<Map<String, dynamic>> _summaries(List<Task> tasks) =>
      tasks.map(TaskDto.toSummary).toList(growable: false);

  @override
  Future<AiGeneration> generate({
    required String title,
    String? context,
  }) =>
      _post(
        '/ai/generate',
        {
          'title': title,
          if (context != null && context.isNotEmpty) 'context': context,
        },
        AiGeneration.fromJson,
      );

  @override
  Future<DayPlan> planDay(List<Task> tasks) => _post(
        '/ai/plan-day',
        {'tasks': _summaries(tasks)},
        DayPlan.fromJson,
      );

  @override
  Future<ParsedTask> parseTask(String input) => _post(
        '/ai/parse-task',
        {'input': input},
        ParsedTask.fromJson,
      );

  @override
  Future<TaskRefinement> refine({
    required Task task,
    required String instruction,
  }) =>
      _post(
        '/ai/refine',
        {
          'task': {
            'title': task.title,
            'description': task.description,
            'priority': task.priority.name,
            'dueDate': task.dueDate?.toIso8601String(),
            'subtasks': task.subtasks,
            'tags': task.tags,
          },
          'instruction': instruction,
        },
        TaskRefinement.fromJson,
      );

  @override
  Future<PriorityProposals> prioritize(List<Task> tasks) => _post(
        '/ai/prioritize',
        {'tasks': _summaries(tasks)},
        PriorityProposals.fromJson,
      );

  @override
  Future<WeeklyInsights> insights(List<Task> tasks) => _post(
        '/ai/insights',
        {'tasks': _summaries(tasks)},
        WeeklyInsights.fromJson,
      );

  @override
  Future<TagSuggestions> suggestTags({
    required String title,
    String? description,
  }) =>
      _post(
        '/ai/suggest-tags',
        {
          'title': title,
          if (description != null && description.isNotEmpty)
            'description': description,
        },
        TagSuggestions.fromJson,
      );
}
