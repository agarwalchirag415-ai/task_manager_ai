import 'package:hive/hive.dart';

import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  List<TaskModel> getAll();
  TaskModel? getById(String id);
  Future<void> put(TaskModel task);
  Future<void> delete(String id);
  Stream<List<TaskModel>> watchAll();
}

class HiveTaskLocalDataSource implements TaskLocalDataSource {
  static const String boxName = 'tasks';
  final Box<TaskModel> _box;

  HiveTaskLocalDataSource(this._box);

  @override
  List<TaskModel> getAll() => _box.values.toList();

  @override
  TaskModel? getById(String id) => _box.get(id);

  @override
  Future<void> put(TaskModel task) => _box.put(task.id, task);

  @override
  Future<void> delete(String id) => _box.delete(id);

  @override
  Stream<List<TaskModel>> watchAll() async* {
    yield _box.values.toList();
    yield* _box.watch().map((_) => _box.values.toList());
  }
}
