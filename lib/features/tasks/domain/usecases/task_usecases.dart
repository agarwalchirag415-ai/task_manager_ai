import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetTasks {
  final TaskRepository _repo;
  GetTasks(this._repo);
  Future<List<Task>> call() => _repo.getTasks();
}

class WatchTasks {
  final TaskRepository _repo;
  WatchTasks(this._repo);
  Stream<List<Task>> call() => _repo.watchTasks();
}

class GetTaskById {
  final TaskRepository _repo;
  GetTaskById(this._repo);
  Future<Task?> call(String id) => _repo.getTask(id);
}

class AddTask {
  final TaskRepository _repo;
  AddTask(this._repo);
  Future<Task> call(Task task) => _repo.addTask(task);
}

class UpdateTask {
  final TaskRepository _repo;
  UpdateTask(this._repo);
  Future<Task> call(Task task) => _repo.updateTask(task);
}

class DeleteTask {
  final TaskRepository _repo;
  DeleteTask(this._repo);
  Future<void> call(String id) => _repo.deleteTask(id);
}
