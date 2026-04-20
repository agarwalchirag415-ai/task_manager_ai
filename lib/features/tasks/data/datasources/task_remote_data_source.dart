import 'package:dio/dio.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/task.dart';
import '../models/task_dto.dart';

abstract class TaskRemoteDataSource {
  Future<List<Task>> fetchAll();
  Future<Task> create(Task task);
  Future<Task> update(Task task);
  Future<void> delete(String id);
}

class DioTaskRemoteDataSource implements TaskRemoteDataSource {
  final Dio _dio;
  static const _path = '/tasks';

  DioTaskRemoteDataSource(this._dio);

  @override
  Future<List<Task>> fetchAll() async {
    try {
      final res = await _dio.get(_path);
      final data = (res.data as Map<String, dynamic>)['data'] as List;
      return data
          .cast<Map<String, dynamic>>()
          .map(TaskDto.fromJson)
          .toList(growable: false);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<Task> create(Task task) async {
    try {
      final res = await _dio.post(_path, data: TaskDto.toCreateBody(task));
      final data = (res.data as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      return TaskDto.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<Task> update(Task task) async {
    try {
      final res =
          await _dio.put('$_path/${task.id}', data: TaskDto.toUpdateBody(task));
      final data = (res.data as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      return TaskDto.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _dio.delete('$_path/$id');
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 404) return;
      throw ApiException.fromDio(e);
    }
  }
}
