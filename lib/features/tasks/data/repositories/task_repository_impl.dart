import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_data_source.dart';
import '../datasources/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource _local;
  final TaskRemoteDataSource _remote;

  TaskRepositoryImpl({
    required TaskLocalDataSource local,
    required TaskRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<List<Task>> getTasks() async =>
      _local.getAll().map((m) => m.toEntity()).toList();

  @override
  Stream<List<Task>> watchTasks() =>
      _local.watchAll().map((list) => list.map((m) => m.toEntity()).toList());

  @override
  Future<Task?> getTask(String id) async => _local.getById(id)?.toEntity();

  @override
  Future<Task> addTask(Task task) async {
    await _local.put(TaskModel.fromEntity(task));
    unawaited(_safe(() => _remote.create(task)));
    return task;
  }

  @override
  Future<Task> updateTask(Task task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    await _local.put(TaskModel.fromEntity(updated));
    unawaited(_safe(() => _remote.update(updated)));
    return updated;
  }

  @override
  Future<void> deleteTask(String id) async {
    await _local.delete(id);
    unawaited(_safe(() => _remote.delete(id)));
  }

  Future<void> refresh() async {
    final remote = await _remote.fetchAll();
    final localIds = _local.getAll().map((m) => m.id).toSet();
    final remoteIds = remote.map((t) => t.id).toSet();

    for (final task in remote) {
      final existing = _local.getById(task.id);
      if (existing == null ||
          existing.updatedAt.isBefore(task.updatedAt)) {
        await _local.put(TaskModel.fromEntity(task));
      }
    }

    for (final id in localIds.difference(remoteIds)) {
      final local = _local.getById(id);
      if (local == null) continue;
      await _safe(() => _remote.create(local.toEntity()));
    }
  }

  Future<void> _safe(Future<void> Function() op) async {
    try {
      await op();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('[sync] remote op failed: $e\n$st');
      }
    }
  }
}
