import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../ai/presentation/plan_day_sheet.dart';
import '../../../ai/presentation/quick_create_sheet.dart';
import '../../../settings/presentation/theme_sheet.dart';
import '../../domain/entities/task.dart';
import '../providers/sync_controller.dart';
import '../providers/task_filter.dart';
import '../providers/task_list_controller.dart';
import '../providers/task_providers.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bar.dart';

enum _AiAction { planDay, quickCreate, prioritize, insights }

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<void>>(taskListControllerProvider, (prev, next) {
      next.whenOrNull(error: (err, _) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Error: $err')));
      });
    });

    ref.listen<AsyncValue<void>>(syncControllerProvider, (prev, next) {
      next.whenOrNull(error: (err, _) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Sync failed: $err')));
      });
    });

    final themeMode = ref.watch(themeControllerProvider);
    final tasksAsync = ref.watch(filteredTasksProvider);
    final query = ref.watch(searchQueryProvider);
    final filter = ref.watch(taskFilterProvider);
    final syncing = ref.watch(syncControllerProvider).isLoading;
    final counts = ref.watch(taskCountsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSizes.lg,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.tasks,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              counts.all == 0
                  ? 'Nothing yet'
                  : '${counts.active} active · ${counts.completed} done',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          _AiMenu(
            onSelected: (action) {
              switch (action) {
                case _AiAction.planDay:
                  PlanDaySheet.show(context);
                  break;
                case _AiAction.quickCreate:
                  QuickCreateSheet.show(context);
                  break;
                case _AiAction.prioritize:
                  context.push('/ai/prioritize');
                  break;
                case _AiAction.insights:
                  context.push('/ai/insights');
                  break;
              }
            },
          ),
          IconButton(
            tooltip: 'Sync',
            onPressed: syncing
                ? null
                : () => ref.read(syncControllerProvider.notifier).refresh(),
            icon: syncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync),
          ),
          IconButton(
            tooltip: 'Appearance',
            onPressed: () => ThemeSheet.show(context),
            icon: Icon(_iconForMode(themeMode)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          const TaskSearchField(),
          const TaskFilterBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(syncControllerProvider.notifier).refresh(),
              child: tasksAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.xl),
                        child: Text('Error: $e'),
                      ),
                    ),
                  ],
                ),
                data: (tasks) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: tasks.isEmpty
                      ? ListView(
                          key: const ValueKey('empty'),
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: _EmptyState(
                                filter: filter,
                                searching: query.isNotEmpty,
                              ),
                            ),
                          ],
                        )
                      : _TaskList(
                          key: const ValueKey('list'),
                          tasks: tasks,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            heroTag: 'fab_ai',
            onPressed: () => QuickCreateSheet.show(context),
            tooltip: 'Quick create with AI',
            child: const Icon(Icons.auto_awesome),
          ),
          const SizedBox(height: AppSizes.sm),
          FloatingActionButton.extended(
            heroTag: 'fab_new',
            onPressed: () => context.push('/task/new'),
            icon: const Icon(Icons.add),
            label: const Text(AppStrings.addTask),
          ),
        ],
      ),
    );
  }

  IconData _iconForMode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => Icons.light_mode_outlined,
        ThemeMode.dark => Icons.dark_mode_outlined,
        ThemeMode.system => Icons.brightness_auto_outlined,
      };
}

class _AiMenu extends StatelessWidget {
  final ValueChanged<_AiAction> onSelected;
  const _AiMenu({required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<_AiAction>(
      tooltip: 'AI tools',
      icon: Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
      onSelected: onSelected,
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: _AiAction.planDay,
          child: ListTile(
            leading: Icon(Icons.wb_sunny_outlined),
            title: Text('Plan my day'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: _AiAction.quickCreate,
          child: ListTile(
            leading: Icon(Icons.edit_note_outlined),
            title: Text('Quick create'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: _AiAction.prioritize,
          child: ListTile(
            leading: Icon(Icons.flag_outlined),
            title: Text('Auto-prioritize'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
        PopupMenuItem(
          value: _AiAction.insights,
          child: ListTile(
            leading: Icon(Icons.insights_outlined),
            title: Text('Insights'),
            contentPadding: EdgeInsets.zero,
            dense: true,
          ),
        ),
      ],
    );
  }
}

class _TaskList extends ConsumerWidget {
  final List<Task> tasks;
  const _TaskList({super.key, required this.tasks});

  Future<void> _deleteWithUndo(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(taskListControllerProvider.notifier);
    await controller.delete(task.id);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted "${task.title}"'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => controller.create(
            title: task.title,
            description: task.description,
            priority: task.priority,
            dueDate: task.dueDate,
            subtasks: task.subtasks,
            tags: task.tags,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(taskListControllerProvider.notifier);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.lg,
        AppSizes.md,
        AppSizes.lg,
        AppSizes.xxl * 3,
      ),
      itemBuilder: (context, i) {
        final task = tasks[i];
        return Dismissible(
          key: ValueKey(task.id),
          direction: DismissDirection.endToStart,
          background: _DismissBackground(),
          onDismissed: (_) => _deleteWithUndo(context, ref, task),
          child: TaskCard(
            task: task,
            onTap: () => context.push('/task/${task.id}'),
            onToggleComplete: (_) => controller.toggleComplete(task),
          ),
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.md),
      itemCount: tasks.length,
    );
  }
}

class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
      decoration: BoxDecoration(
        color: c.errorContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(Icons.delete_outline, color: c.onErrorContainer),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final TaskFilter filter;
  final bool searching;

  const _EmptyState({required this.filter, required this.searching});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final (icon, title, subtitle) = searching
        ? (
            Icons.search_off_rounded,
            'No matches',
            'Try a different search term.',
          )
        : switch (filter) {
            TaskFilter.all => (
                Icons.checklist_rounded,
                'Nothing on your plate',
                'Tap + to create your first task.',
              ),
            TaskFilter.active => (
                Icons.beach_access_rounded,
                'All caught up',
                'No active tasks right now.',
              ),
            TaskFilter.completed => (
                Icons.emoji_events_outlined,
                'Nothing finished yet',
                'Completed tasks will appear here.',
              ),
          };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: colorScheme.primary),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
