import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:task_manager_ai/app.dart';
import 'package:task_manager_ai/core/theme/theme_controller.dart';
import 'package:task_manager_ai/features/tasks/domain/entities/task.dart';
import 'package:task_manager_ai/features/tasks/presentation/providers/task_providers.dart';

void main() {
  testWidgets('Home screen renders empty state and FAB', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          tasksStreamProvider
              .overrideWith((ref) => Stream<List<Task>>.value([])),
        ],
        child: const TaskManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tasks'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNWidgets(2));
    expect(find.textContaining('Nothing on your plate'), findsOneWidget);
  });
}
