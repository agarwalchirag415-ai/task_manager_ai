import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai/presentation/insights_screen.dart';
import '../../features/ai/presentation/prioritize_screen.dart';
import '../../features/tasks/presentation/screens/home_screen.dart';
import '../../features/tasks/presentation/screens/task_form_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'task/new',
            name: 'task_new',
            builder: (context, state) => const TaskFormScreen(),
          ),
          GoRoute(
            path: 'task/:id',
            name: 'task_edit',
            builder: (context, state) => TaskFormScreen(
              taskId: state.pathParameters['id'],
            ),
          ),
          GoRoute(
            path: 'ai/prioritize',
            name: 'ai_prioritize',
            builder: (context, state) => const PrioritizeScreen(),
          ),
          GoRoute(
            path: 'ai/insights',
            name: 'ai_insights',
            builder: (context, state) => const InsightsScreen(),
          ),
        ],
      ),
    ],
  );
});
