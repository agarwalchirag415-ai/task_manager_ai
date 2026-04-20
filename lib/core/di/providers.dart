import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../network/api_client.dart';
import '../../features/tasks/data/datasources/task_local_data_source.dart';
import '../../features/tasks/data/datasources/task_remote_data_source.dart';
import '../../features/tasks/data/models/task_model.dart';
import '../../features/tasks/data/repositories/task_repository_impl.dart';
import '../../features/tasks/domain/repositories/task_repository.dart';
import '../../features/tasks/domain/usecases/task_usecases.dart';

final taskBoxProvider = Provider<Box<TaskModel>>((ref) {
  throw UnimplementedError('Override in main() after Hive.openBox');
});

final dioProvider = Provider<Dio>((ref) => ApiClient.create().dio);

final taskLocalDataSourceProvider = Provider<TaskLocalDataSource>((ref) {
  return HiveTaskLocalDataSource(ref.watch(taskBoxProvider));
});

final taskRemoteDataSourceProvider = Provider<TaskRemoteDataSource>((ref) {
  return DioTaskRemoteDataSource(ref.watch(dioProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(
    local: ref.watch(taskLocalDataSourceProvider),
    remote: ref.watch(taskRemoteDataSourceProvider),
  );
});

final taskRepositoryImplProvider = Provider<TaskRepositoryImpl>((ref) {
  return ref.watch(taskRepositoryProvider) as TaskRepositoryImpl;
});

final watchTasksUseCaseProvider = Provider<WatchTasks>(
  (ref) => WatchTasks(ref.watch(taskRepositoryProvider)),
);
final addTaskUseCaseProvider = Provider<AddTask>(
  (ref) => AddTask(ref.watch(taskRepositoryProvider)),
);
final updateTaskUseCaseProvider = Provider<UpdateTask>(
  (ref) => UpdateTask(ref.watch(taskRepositoryProvider)),
);
final deleteTaskUseCaseProvider = Provider<DeleteTask>(
  (ref) => DeleteTask(ref.watch(taskRepositoryProvider)),
);
final getTaskByIdUseCaseProvider = Provider<GetTaskById>(
  (ref) => GetTaskById(ref.watch(taskRepositoryProvider)),
);

final uuidProvider = Provider<Uuid>((ref) => const Uuid());
