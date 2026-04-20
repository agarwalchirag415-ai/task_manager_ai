import { HttpError } from '../utils/http-error.js';
import { getTaskRepository } from '../repositories/task.repository.js';

export class TaskService {
  constructor(repo = getTaskRepository()) {
    this.repo = repo;
  }

  listTasks() {
    return this.repo.list();
  }

  async getTask(id) {
    const task = await this.repo.getById(id);
    if (!task) throw HttpError.notFound(`Task ${id} not found`);
    return task;
  }

  createTask(payload) {
    return this.repo.create(payload);
  }

  async updateTask(id, patch) {
    const task = await this.repo.update(id, patch);
    if (!task) throw HttpError.notFound(`Task ${id} not found`);
    return task;
  }

  async deleteTask(id) {
    const ok = await this.repo.remove(id);
    if (!ok) throw HttpError.notFound(`Task ${id} not found`);
  }
}

export const taskService = new TaskService();
