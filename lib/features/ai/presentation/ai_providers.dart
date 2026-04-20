import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../tasks/domain/entities/task.dart';
import '../data/ai_remote_data_source.dart';
import '../domain/ai_models.dart';

final aiRemoteDataSourceProvider = Provider<AiRemoteDataSource>((ref) {
  return DioAiRemoteDataSource(ref.watch(dioProvider));
});

// -------- Generate description + subtasks --------------------------------

class AiGenerationController extends AsyncNotifier<AiGeneration?> {
  @override
  Future<AiGeneration?> build() async => null;

  Future<AiGeneration?> generate({
    required String title,
    String? context,
  }) async {
    if (title.trim().isEmpty) return null;
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref
          .read(aiRemoteDataSourceProvider)
          .generate(title: title.trim(), context: context),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final aiGenerationControllerProvider =
    AsyncNotifierProvider<AiGenerationController, AiGeneration?>(
  AiGenerationController.new,
);

// -------- Plan my day ----------------------------------------------------

class PlanDayController extends AsyncNotifier<DayPlan?> {
  @override
  Future<DayPlan?> build() async => null;

  Future<DayPlan?> run(List<Task> tasks) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref.read(aiRemoteDataSourceProvider).planDay(tasks),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final planDayControllerProvider =
    AsyncNotifierProvider<PlanDayController, DayPlan?>(PlanDayController.new);

// -------- Parse natural-language task ------------------------------------

class ParseTaskController extends AsyncNotifier<ParsedTask?> {
  @override
  Future<ParsedTask?> build() async => null;

  Future<ParsedTask?> run(String input) async {
    if (input.trim().isEmpty) return null;
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref.read(aiRemoteDataSourceProvider).parseTask(input.trim()),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final parseTaskControllerProvider =
    AsyncNotifierProvider<ParseTaskController, ParsedTask?>(
  ParseTaskController.new,
);

// -------- Refine a task --------------------------------------------------

class RefineController extends AsyncNotifier<TaskRefinement?> {
  @override
  Future<TaskRefinement?> build() async => null;

  Future<TaskRefinement?> run({
    required Task task,
    required String instruction,
  }) async {
    if (instruction.trim().isEmpty) return null;
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref
          .read(aiRemoteDataSourceProvider)
          .refine(task: task, instruction: instruction.trim()),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final refineControllerProvider =
    AsyncNotifierProvider<RefineController, TaskRefinement?>(
  RefineController.new,
);

// -------- Auto-prioritize ------------------------------------------------

class PrioritizeController extends AsyncNotifier<PriorityProposals?> {
  @override
  Future<PriorityProposals?> build() async => null;

  Future<PriorityProposals?> run(List<Task> tasks) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref.read(aiRemoteDataSourceProvider).prioritize(tasks),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final prioritizeControllerProvider =
    AsyncNotifierProvider<PrioritizeController, PriorityProposals?>(
  PrioritizeController.new,
);

// -------- Weekly insights ------------------------------------------------

class InsightsController extends AsyncNotifier<WeeklyInsights?> {
  @override
  Future<WeeklyInsights?> build() async => null;

  Future<WeeklyInsights?> run(List<Task> tasks) async {
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref.read(aiRemoteDataSourceProvider).insights(tasks),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final insightsControllerProvider =
    AsyncNotifierProvider<InsightsController, WeeklyInsights?>(
  InsightsController.new,
);

// -------- Suggest tags ---------------------------------------------------

class TagSuggestionsController extends AsyncNotifier<TagSuggestions?> {
  @override
  Future<TagSuggestions?> build() async => null;

  Future<TagSuggestions?> run({
    required String title,
    String? description,
  }) async {
    if (title.trim().isEmpty) return null;
    state = const AsyncValue.loading();
    final result = await AsyncValue.guard(
      () => ref
          .read(aiRemoteDataSourceProvider)
          .suggestTags(title: title.trim(), description: description),
    );
    state = result;
    return result.valueOrNull;
  }

  void clear() => state = const AsyncValue.data(null);
}

final tagSuggestionsControllerProvider =
    AsyncNotifierProvider<TagSuggestionsController, TagSuggestions?>(
  TagSuggestionsController.new,
);
