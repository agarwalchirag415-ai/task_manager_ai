import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();
  Stream<List<Task>> watchTasks();
  Future<Task> addTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(String id);
  Future<Task?> getTask(String id);
}
