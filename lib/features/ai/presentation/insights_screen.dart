import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_sizes.dart';
import '../../tasks/presentation/providers/task_providers.dart';
import 'ai_providers.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final tasks = ref.read(tasksStreamProvider).valueOrNull ?? const [];
    await ref.read(insightsControllerProvider.notifier).run(tasks);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(insightsControllerProvider);
    final insights = state.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          IconButton(
            tooltip: 'Regenerate',
            onPressed: state.isLoading ? null : _run,
            icon: state.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: state.isLoading && insights == null
            ? const Center(child: CircularProgressIndicator())
            : state.hasError
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.xl),
                      child: Text('Error: ${state.error}'),
                    ),
                  )
                : insights == null
                    ? const SizedBox.shrink()
                    : ListView(
                        padding: const EdgeInsets.all(AppSizes.lg),
                        children: [
                          _StatsCard(
                            total: insights.total,
                            completed: insights.completed,
                            pending: insights.pending,
                            rate: insights.completionRate,
                          ),
                          const SizedBox(height: AppSizes.lg),
                          _Section(
                            title: 'Summary',
                            icon: Icons.auto_awesome,
                            child: Text(insights.summary),
                          ),
                          if (insights.wins.isNotEmpty)
                            _Section(
                              title: 'Wins',
                              icon: Icons.emoji_events_outlined,
                              child: _Bullets(items: insights.wins),
                            ),
                          if (insights.misses.isNotEmpty)
                            _Section(
                              title: 'What slipped',
                              icon: Icons.error_outline,
                              child: _Bullets(items: insights.misses),
                            ),
                          if (insights.suggestions.isNotEmpty)
                            _Section(
                              title: 'Suggestions',
                              icon: Icons.lightbulb_outline,
                              child: _Bullets(items: insights.suggestions),
                            ),
                          if (insights.source == 'mock')
                            Padding(
                              padding:
                                  const EdgeInsets.only(top: AppSizes.md),
                              child: Text(
                                'Mock response — set OPENAI_API_KEY for AI-driven insights.',
                                style:
                                    theme.textTheme.labelSmall?.copyWith(
                                  color:
                                      theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final int total;
  final int completed;
  final int pending;
  final double rate;

  const _StatsCard({
    required this.total,
    required this.completed,
    required this.pending,
    required this.rate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (rate * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Completion', style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSizes.sm),
            Row(
              children: [
                Text(
                  '$pct%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSizes.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StatRow(label: 'Completed', value: completed),
                      _StatRow(label: 'Pending', value: pending),
                      _StatRow(label: 'Total', value: total),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: rate.isFinite ? rate : 0,
                minHeight: 8,
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final int value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            '$value',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          child,
        ],
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  const _Bullets({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Icon(Icons.circle, size: 4),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s)),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
