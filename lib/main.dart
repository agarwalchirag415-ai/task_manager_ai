import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/providers.dart';
import 'core/theme/theme_controller.dart';
import 'features/tasks/data/datasources/task_local_data_source.dart';
import 'features/tasks/data/models/task_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(TaskModelAdapter());
  final taskBox =
      await Hive.openBox<TaskModel>(HiveTaskLocalDataSource.boxName);

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        taskBoxProvider.overrideWithValue(taskBox),
        sharedPrefsProvider.overrideWithValue(prefs),
      ],
      child: const TaskManagerApp(),
    ),
  );
}
